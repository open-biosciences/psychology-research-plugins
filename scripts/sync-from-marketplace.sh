#!/usr/bin/env bash
# Sync psychology-research plugin content from the upstream marketplace repo.
# Upstream (source of truth): open-biosciences-plugins.
# This repo is a downstream mirror; do not edit psychology-research/ directly.

set -euo pipefail

UPSTREAM="${UPSTREAM:-/home/donbr/hci/open-biosciences-plugins}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${UPSTREAM}/psychology-research/"
DST="${REPO_ROOT}/psychology-research/"

if [[ ! -d "$SRC" ]]; then
    echo "Error: upstream source not found: $SRC" >&2
    echo "Set UPSTREAM=<path> to override." >&2
    exit 1
fi

if [[ -d "${REPO_ROOT}/.git" ]]; then
    if [[ -n "$(git -C "$REPO_ROOT" status --porcelain psychology-research/ 2>/dev/null)" ]]; then
        echo "Error: uncommitted changes in psychology-research/. Commit or stash first." >&2
        exit 1
    fi
fi

mkdir -p "$DST"
rsync -a --delete --exclude='.git' "$SRC" "$DST"

# Expand {{include:}} markers so the downstream tree is the published (post-expansion) form.
# Without this step, skill files would ship with unexpanded markers — the failure mode the
# upstream CI marker-check is designed to prevent. Runs from the synced DST so the relative
# paths in skill markers (../../references/<file>) resolve correctly.
if command -v python3 >/dev/null 2>&1; then
    (cd "$DST" && python3 -m scripts.sync_expand expand .)
    echo "Expanded {{include:}} markers in $DST"
else
    echo "Warning: python3 not found; skill files may contain unexpanded markers." >&2
fi

UPSTREAM_SHA="unknown"
if [[ -d "${UPSTREAM}/.git" ]]; then
    UPSTREAM_SHA="$(git -C "$UPSTREAM" rev-parse --short HEAD 2>/dev/null || echo unknown)"
fi
echo "Synced psychology-research/ from ${UPSTREAM} @ ${UPSTREAM_SHA}"
