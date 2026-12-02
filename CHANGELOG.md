# Changelog

## Unreleased (branch `revue-0212`)

- CI on GitHub Actions: lint, graph checks, design graph in sync, Python tests, account-free demo.
- `tools/get-flux.sh` fetches the flux engine at a pinned commit; tests are skipped cleanly without it.
- Dependencies declared in `requirements.txt`, `requirements-video.txt` and `package.json`.
- The design skill no longer installs a pip package and a git hook on its own.
- Unused checks, report scripts and the `pipeline-status` skill moved to `legacy/`.
- `exemple/` renamed to `examples/`; the demo runs in a temporary folder.
- READMEs rewritten (image, diagram, demo output, skill-to-stage mapping, limits).

## 0.1.0 (2026-10-26)

First public version: the three-stage pipeline (design, build, review), its checks, the stage 2 launcher and status
tool, the Claude Code mod (version 0.1.0 in `mod/.claude-plugin/plugin.json`) and the account-free demo.
