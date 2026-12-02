# Contributing

Issues and pull requests are welcome. Before opening a pull request:

```bash
bash tools/get-flux.sh                                   # flux engine, pinned commit, into vendor/flux
python3 -m pip install -r requirements.txt ruff
ruff check --select F,EXE .
python3 tools/sync-webapp-design.py --check              # webapp-design.json follows webapp.json
FLUX_HOME=$PWD/vendor/flux python3 -m unittest discover -s tests
python3 -m unittest discover -s mod/programme/tests
bash examples/demo.sh
```

These are the steps CI runs. If you change the design node in `workflows/webapp.json`, run
`python3 tools/sync-webapp-design.py` to regenerate `workflows/webapp-design.json`.

Conventions:

- Commit messages in English, imperative mood, one intent per commit.
- Agent instructions (`skills/`), checks and user-facing messages are in French; keep a file in one language.
- Never commit tokens, `.env` files or personal paths; machine settings go in `.env` (see `.env.example`).
