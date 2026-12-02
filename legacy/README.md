# Legacy

Earlier pieces of the pipeline, kept for reference. **None of them is used by the current graphs**
(`workflows/webapp.json`, `workflows/webapp-design.json`), the tools or the tests.

| Path | What it was |
|---|---|
| `pipeline-step5/` | "hardening" stage: performance, stability, accessibility and security audits on production |
| `pipeline-step6/` | "delivery" stage: final spec and walkthrough (`generate-walkthrough.js`) |
| `validators/` | end-of-stage checks of the former seven-node graph (`webapp_build`, `webapp_cadrage`, `webapp_durcissement`, `webapp_livraison`) |
| `pipeline-status/` | status skill of the former seven-node graph (lists files the current stages no longer produce) |
| `pipeline-step4-reports/` | former HTML milestone report and its local server |

Paths such as `~/.claude/skills/...` inside these files refer to the old installation layout and are not
valid in this repository.
