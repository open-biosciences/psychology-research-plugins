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

UPSTREAM_SHA="unknown"
if [[ -d "${UPSTREAM}/.git" ]]; then
    UPSTREAM_SHA="$(git -C "$UPSTREAM" rev-parse --short HEAD 2>/dev/null || echo unknown)"
fi
echo "Synced psychology-research/ from ${UPSTREAM} @ ${UPSTREAM_SHA}"
