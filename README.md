# Web App Pipeline

[![tests](https://github.com/anthohunt/webapp-pipeline/actions/workflows/tests.yml/badge.svg)](https://github.com/anthohunt/webapp-pipeline/actions/workflows/tests.yml)
[![License: Apache 2.0](https://img.shields.io/badge/code-Apache%202.0-blue.svg)](LICENSE)
[![Docs: CC BY 4.0](https://img.shields.io/badge/docs-CC%20BY%204.0-lightgrey.svg)](LICENSE-docs)

**English** · [Français](README.fr.md)

A three-stage agent pipeline that takes a client's idea to a live web application: design it with the client,
build it milestone by milestone with an **independent verifier**, then let the client review it. Each stage ends on
an automatic check; while the check is red, the next stage does not start.

It is written for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) agents and runs on
[flux](https://github.com/anthohunt/flux), a small agent pipeline engine by the same author.

![The four build agents and a clickable mockup produced in stage 1](docs/img/pipeline.webp)

*Image from the [project page](https://ingevision.cloud/?lang=en&p=pipeline), which also has a 20-second video
of a run (French voice-over).*

## Why

Code-generating agents tend to mark their own work as done. This pipeline separates the roles:

- the client validates a **clickable mockup** before any code is written;
- the agent that builds a milestone never judges it: a **fresh agent** replays each user story on the deployed app
  and returns PASS or FAIL;
- the client's feedback is kept **word for word** and turned into checkable points, and only those points are rebuilt.

## How it works

```mermaid
flowchart LR
    C([Client idea]) --> D
    subgraph S1[1 · Design, in conversation]
      D[pitch, questions,<br/>user journeys, stories,<br/>clickable mockup] --> V1{{webapp-concevoir}}
    end
    subgraph S2[2 · Build, autonomous on a server]
      B[builder agent<br/>one milestone] --> X[independent verifier<br/>replays the stories]
      X -- FAIL --> B
      X -- PASS --> T[tests, commit,<br/>production release] --> V2{{webapp-construire}}
    end
    subgraph S3[3 · Review, with the client]
      R[client tests the app] --> V3{{webapp-revue}}
    end
    V1 -- green --> B
    V2 -- green --> R
    R -- feedback, word for word --> B
    V3 -- "good" --> L([App accepted, run closed])
```

| # | Stage | Mode | Agent instructions (`skills/`) | End-of-stage check (`validators/`) |
|---|---|---|---|---|
| 1 | **Design** | in conversation, with the client | `pipeline-step1` (concept, mockup), `pipeline-step2` (stories, roadmap, project kit), `pipeline-step3` (pre-flight) | `webapp_concevoir.py` |
| 2 | **Build** (+ optional video) | autonomous, on a server, restarted until its check passes | `pipeline-step4` (lead), `4.1` builder, `4.2` independent verifier, `4.3` feedback mode, `4.4` tests and release, `4.5` video | `webapp_construire.py` |
| 3 | **Review** | in conversation; the client decides | `pipeline-revue` | `webapp_revue.py` |

`webapp-start` opens or resumes a run. The skill names come from an earlier, longer version of the pipeline; the
table above is the mapping to the three stages.

## Built with it

The [project page](https://ingevision.cloud/?lang=en&p=pipeline) lists these apps as built with the pipeline:

| [Constellation](https://constellation.ingevision.cloud/) | [Plein & Trajet](https://plein-et-trajet.vercel.app/) | [Chorus Comedy Life](https://github.com/anthohunt/chorus-comedy-life) |
|---|---|---|
| ![Constellation](docs/img/built-constellation.webp) | ![Plein & Trajet](docs/img/built-plein-et-trajet.webp) | ![Chorus Comedy Life](docs/img/built-chorus.webp) |
| choose a topic to monitor, receive a newsletter, rate it, improve the next ones | fuel prices and trip cost | sound desk for a musical |

## Try it without an account

The checks, the launcher and the status tool run without Claude Code. With Python 3.10+ and `git`:

```bash
git clone https://github.com/anthohunt/webapp-pipeline && cd webapp-pipeline
bash tools/get-flux.sh && python3 -m pip install -r requirements.txt   # flux engine, pinned commit
bash examples/demo.sh
```

The demo creates a run for an invented project, writes the brief of the design stage, shows the stage 1 check red
on the empty run, then the stage checks green on a finished sample run, and asks the launcher what it would do.
It works in a temporary folder and removes it on exit. Abridged output (messages are in French):

```text
== 3. Contrôle de fin d'étape 1 sur la run vide (rouge attendu)
rouge, 28 défaut(s) ; les trois premiers :
  1. [cadrage] C2: `docs/pipeline/concept.md` absent/vide — cadrage incomplet
  2. [cadrage] C2: `docs/pipeline/seed-prompt.md` absent/vide — cadrage incomplet
  3. [cadrage] C2: `docs/pipeline/config.json` absent/vide — cadrage incomplet

== 4. Livrables d'une run finie (exemple inventé), contrôles des étapes
webapp-parcours : vert
webapp-construire : vert
webapp-revue : vert

== 6. Lanceur de l'étape 2, à blanc, sur la run vide
{"ok": false, "refus": "l'étape 1 n'a pas livré : concevoir:docs/pipeline/concept.md, …"}
```

## Run it for real

Requirements: Linux or macOS for the server side, `tmux`, Claude Code signed in, and one Supabase and one Vercel
account (the apps it builds use React + Vite, Supabase and Vercel).

```bash
cp .env.example .env          # paths, agent account, token file outside the repository, mockup publishing
set -a; . ./.env; set +a
```

1. **New run**: in Claude Code, with the mod, `/webapp <project>`; without it, the `/webapp-start` skill
   (created by `python3 $FLUX_HOME/runtime/new-run.py webapp '<project>'`).
2. **Design** with the client in the same session. `tools/publier-design.sh` publishes the mockup over HTTP so the
   client can open it without an account (`DESIGN_PUBLISH_DIR`, `PUBLIC_BASE_URL`).
3. **Build**: `python3 tools/webapp-lancer.py <workspace>` starts stage 2 detached and restarts it until its check
   passes; `python3 tools/webapp-etat.py <workspace>` prints where it stands as one JSON line.
4. **Review**: the `pipeline-revue` skill (or the mod's pane). Feedback restarts the build on those points only.

Every machine-dependent setting is an environment variable listed in [`.env.example`](.env.example). API tokens
never go in a repository; each built app gets its own keys in its `.env.local`, ignored by git.

**Demo video (optional).** `tools/webapp-tourner.py` writes a script per sequence, generates the voice, films the
live app and publishes an editing table. It needs an external filming tool that is **not included**; leave
`WEBAPP_VIDEO=0` (the default) and the checks ask for no video. Its Python dependencies are in
`requirements-video.txt`.

## Repository layout

| Folder | Content |
|---|---|
| `workflows/` | the graphs: `webapp.json` (3 nodes) and `webapp-design.json` (the design node alone, generated by `tools/sync-webapp-design.py`) |
| `skills/` | the agents' instructions, one `SKILL.md` per folder (mapping in the table above) |
| `validators/` | the end-of-stage checks and the smaller checks they call |
| `tools/` | stage 2 launcher and status, mockup publishing, flux download, optional filming |
| `mod/` | a Claude Code mod: tracking pane, status band above the prompt, client decisions kept word for word ([mod/README.md](mod/README.md)) |
| `docs/` | design of the three stages and the file contract between graph, tools and mod |
| `examples/` | `demo.sh`, the account-free demonstration |
| `tests/` | tests of the launcher, the status tool and the checks |
| `legacy/` | earlier stages kept for reference, not used by the graphs ([legacy/README.md](legacy/README.md)) |

## Tests

Run on every push by [GitHub Actions](.github/workflows/tests.yml): lint, graph checks, the demo, and

```bash
FLUX_HOME=$PWD/vendor/flux python3 -m unittest discover -s tests   # 66 tests: launcher, status tool, checks
python3 -m unittest discover -s mod/programme/tests            # 10 tests: the mod's program
```

Without flux, the tests that need it are skipped with a message instead of failing. The mod's interface tests run
with `claude plugin test .` inside `mod/`; they need the mod API types generated by Claude Code, so they are not in CI.

## Limits

- Only the design and review stages are interactive; both need a person at the keyboard with Claude Code.
- The build stage spends agent time on every milestone and every verifier replay; no cost figure is published here.
- The design stage relies on Claude Design inside Claude Code, which may not be available on every account.
- Claude Code mods are in early access; the mod's API can change.
- The skills, docs, code comments and messages are mostly in French; five skills (`pipeline-step1`, `step2`,
  `step3`, `step4.1`, `step4.4`) are mostly in English.
- The server side targets Linux and macOS. The mod also runs on a Windows client, where it calls the runs server
  over SSH.

## License

- **Code** (Python, JavaScript, TypeScript, shell, JSON graphs): [Apache 2.0](LICENSE), see [NOTICE](NOTICE).
- **Text** (skills, `docs/`, `legacy/`, READMEs, graph text): [CC BY 4.0](LICENSE-docs).
- Third-party dependencies: [THIRD-PARTY.md](THIRD-PARTY.md).

## See also

- [flux](https://github.com/anthohunt/flux): the engine that plays the graphs.
- [agent-pipeline](https://github.com/anthohunt/agent-pipeline): the companion pipeline for AI agents, shown on the same project page.

## Author

Anthony Hunt, AI engineer in Albi, France ·
[project page](https://ingevision.cloud/?lang=en&p=pipeline) ·
[LinkedIn](https://www.linkedin.com/in/anthony-hunt-3948a9196) · [GitHub](https://github.com/anthohunt)
