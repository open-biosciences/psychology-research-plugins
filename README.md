# psychology-research-plugins

Standalone marketplace for the [`psychology-research`](./psychology-research)
plugin for Claude Code and Claude Cowork.

This repo is a **downstream mirror**. Authoritative content lives in
[`open-biosciences-plugins`](https://github.com/open-biosciences/open-biosciences-plugins);
this repo exists so the plugin can be installed independently of the broader
biosciences marketplace.

## Install

```bash
claude plugin marketplace add <path-or-git-url-to-this-repo>
claude plugin install psychology-research@psychology-research-plugins
```

## Sync from upstream

Refresh the plugin tree from the marketplace source of truth:

```bash
./scripts/sync-from-marketplace.sh
```

Override the upstream path with `UPSTREAM=/path/to/open-biosciences-plugins`.
The script refuses to run if `psychology-research/` has uncommitted changes.

## Editing

Content edits land in `open-biosciences-plugins` first, then propagate here
via the sync script. PRs that edit `psychology-research/` directly in this
repo will be redirected upstream.

## License

Apache-2.0 — see [LICENSE](./LICENSE).
