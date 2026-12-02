# Web App Pipeline

[![tests](https://github.com/anthohunt/webapp-pipeline/actions/workflows/tests.yml/badge.svg)](https://github.com/anthohunt/webapp-pipeline/actions/workflows/tests.yml)
[![Licence : Apache 2.0](https://img.shields.io/badge/code-Apache%202.0-blue.svg)](LICENSE)
[![Docs : CC BY 4.0](https://img.shields.io/badge/docs-CC%20BY%204.0-lightgrey.svg)](LICENSE-docs)

[English](README.md) · **Français**

Une pipeline d'agents en trois étapes qui mène l'idée d'un client jusqu'à une application web en ligne : la concevoir
avec le client, la construire jalon par jalon avec un **vérificateur indépendant**, puis la faire relire par le
client. Chaque étape se termine par un contrôle automatique ; tant qu'il est rouge, l'étape suivante ne démarre pas.

Elle est écrite pour des agents [Claude Code](https://docs.anthropic.com/en/docs/claude-code) et jouée par
[flux](https://github.com/anthohunt/flux), un petit moteur de pipelines d'agents du même auteur.

![Les quatre agents de la construction et une maquette cliquable produite à l'étape 1](docs/img/pipeline.webp)

*Image tirée de la [fiche du projet](https://ingevision.cloud/?p=pipeline), qui montre aussi une vidéo de 20 secondes
d'une exécution.*

Vocabulaire : une **run** est une exécution de la pipeline pour un projet (un dossier de travail) ; un **jalon** est
un groupe d'écrans de la maquette, construit et vérifié d'un seul tenant.

## Pourquoi

Les agents qui écrivent du code ont tendance à déclarer leur propre travail terminé. Cette pipeline sépare les rôles :

- le client valide une **maquette cliquable** avant qu'une ligne de code soit écrite ;
- l'agent qui construit un jalon ne le juge jamais : un **agent neuf** rejoue chaque histoire utilisateur sur l'app
  déployée et rend PASS ou FAIL ;
- les retours du client sont gardés **mot pour mot** et changés en points vérifiables ; seuls ces points sont
  reconstruits.

## Fonctionnement

```mermaid
flowchart LR
    C([Idée du client]) --> D
    subgraph S1[1 · Concevoir, en conversation]
      D[idée, questions,<br/>parcours, histoires,<br/>maquette cliquable] --> V1{{webapp-concevoir}}
    end
    subgraph S2[2 · Construire, autonome sur un serveur]
      B[agent bâtisseur<br/>un jalon] --> X[vérificateur indépendant<br/>rejoue les histoires]
      X -- FAIL --> B
      X -- PASS --> T[tests, commit,<br/>mise en production] --> V2{{webapp-construire}}
    end
    subgraph S3[3 · Revue, avec le client]
      R[le client teste l'app] --> V3{{webapp-revue}}
    end
    V1 -- vert --> B
    V2 -- vert --> R
    R -- retours, mot pour mot --> B
    V3 -- "« c'est bon »" --> L([App acceptée, run close])
```

| # | Étape | Mode | Consignes des agents (`skills/`) | Contrôle de fin d'étape (`validators/`) |
|---|---|---|---|---|
| 1 | **Concevoir** | en conversation, avec le client | `pipeline-step1` (idée, maquette), `pipeline-step2` (histoires, feuille de route, kit du projet), `pipeline-step3` (pré-vol) | `webapp_concevoir.py` |
| 2 | **Construire** (+ vidéo, optionnelle) | autonome, sur un serveur, relancée jusqu'à ce que son contrôle passe | `pipeline-step4` (chef), `4.1` bâtisseur, `4.2` vérificateur indépendant, `4.3` mode retours, `4.4` tests et mise en ligne, `4.5` vidéo | `webapp_construire.py` |
| 3 | **Revue** | en conversation ; le client décide | `pipeline-revue` | `webapp_revue.py` |

`webapp-start` ouvre ou reprend une run. Les noms des consignes viennent d'une version plus longue de la pipeline ;
le tableau ci-dessus donne leur place dans les trois étapes.

## Construit avec

La [fiche du projet](https://ingevision.cloud/?p=pipeline) présente ces applications comme construites avec la
pipeline :

| [Constellation](https://constellation.ingevision.cloud/) | [Plein & Trajet](https://plein-et-trajet.vercel.app/) | [Chorus Comedy Life](https://github.com/anthohunt/chorus-comedy-life) |
|---|---|---|
| ![Constellation](docs/img/built-constellation.webp) | ![Plein & Trajet](docs/img/built-plein-et-trajet.webp) | ![Chorus Comedy Life](docs/img/built-chorus.webp) |
| choisir un sujet de veille, recevoir sa newsletter, la juger, améliorer les suivantes | prix des carburants et coût d'un trajet | régie son d'une comédie musicale |

## Essayer sans compte

Les contrôles, le lanceur et l'outil d'état tournent sans Claude Code. Avec Python 3.10+ et `git` :

```bash
git clone https://github.com/anthohunt/webapp-pipeline && cd webapp-pipeline
bash tools/get-flux.sh && python3 -m pip install -r requirements.txt   # moteur flux, version figée
bash examples/demo.sh
```

La démonstration crée une run pour un projet inventé, écrit le brief de l'étape de conception, montre le contrôle de
l'étape 1 rouge sur la run vide, puis les contrôles des étapes verts sur une run finie d'exemple, et demande au
lanceur ce qu'il ferait. Elle travaille dans un dossier temporaire, supprimé à la fin. Extrait de la sortie :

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

## L'utiliser pour de vrai

Prérequis : Linux ou macOS côté serveur, `tmux`, Claude Code connecté à un compte, un compte Supabase et un compte
Vercel (les applications construites utilisent React + Vite, Supabase et Vercel).

```bash
cp .env.example .env          # chemins, compte des agents, fichier de jetons hors dépôt, publication de la maquette
set -a; . ./.env; set +a
```

1. **Nouvelle run** : dans Claude Code, avec le mod, `/webapp <projet>` ; sans lui, le skill `/webapp-start`
   (créé par `python3 $FLUX_HOME/runtime/new-run.py webapp '<projet>'`).
2. **Concevoir** avec le client dans la même session. `tools/publier-design.sh` publie la maquette en HTTP pour que
   le client l'ouvre sans compte (`DESIGN_PUBLISH_DIR`, `PUBLIC_BASE_URL`).
3. **Construire** : `python3 tools/webapp-lancer.py <workspace>` lance l'étape 2 en détaché et la relance jusqu'à ce
   que son contrôle passe ; `python3 tools/webapp-etat.py <workspace>` donne où elle en est, en une ligne JSON.
4. **Revue** : le skill `pipeline-revue` (ou le volet du mod). Les retours relancent la construction sur ces seuls
   points.

Tout ce qui dépend de la machine est une variable d'environnement listée dans [`.env.example`](.env.example). Les
jetons d'API ne vont jamais dans un dépôt ; chaque application construite reçoit ses propres clés dans son
`.env.local`, ignoré par git.

**Vidéo de démonstration (optionnelle).** `tools/webapp-tourner.py` écrit le texte de chaque séquence, génère la
voix, filme l'app en ligne et publie une table de montage. Il exige un outil de tournage externe **non fourni** ;
laissez `WEBAPP_VIDEO=0` (par défaut) et les contrôles ne demandent aucune vidéo. Ses dépendances Python sont dans
`requirements-video.txt`.

## Contenu du dépôt

| Dossier | Contenu |
|---|---|
| `workflows/` | les graphes : `webapp.json` (3 nœuds) et `webapp-design.json` (le seul nœud de conception, généré par `tools/sync-webapp-design.py`) |
| `skills/` | les consignes des agents, un `SKILL.md` par dossier (correspondance dans le tableau ci-dessus) |
| `validators/` | les contrôles de fin d'étape et les contrôles plus petits qu'ils appellent |
| `tools/` | lanceur et état de l'étape 2, publication de la maquette, téléchargement de flux, tournage optionnel |
| `mod/` | un mod de Claude Code : volet de suivi, bande d'état au-dessus de l'invite, décisions du client gardées mot pour mot ([mod/README.md](mod/README.md)) |
| `docs/` | la conception des trois étapes et le contrat des fichiers entre graphe, outils et mod |
| `examples/` | `demo.sh`, la démonstration sans compte |
| `tests/` | tests du lanceur, de l'outil d'état et des contrôles |
| `legacy/` | étapes antérieures gardées pour mémoire, inutilisées par les graphes ([legacy/README.md](legacy/README.md)) |

## Tests

Lancés à chaque push par [GitHub Actions](.github/workflows/tests.yml) : analyse statique, contrôle des graphes, la
démonstration, et

```bash
FLUX_HOME=$PWD/vendor/flux python3 -m unittest discover -s tests   # 66 tests : lanceur, état, contrôles
python3 -m unittest discover -s mod/programme/tests                # 10 tests : le programme du mod
```

Sans flux, les tests qui en ont besoin sont sautés avec un message au lieu d'échouer. Les tests d'interface du mod
se lancent par `claude plugin test .` dans `mod/` ; ils demandent les types de l'API des mods générés par Claude Code
et ne sont donc pas dans la CI.

## Limites

- Les étapes de conception et de revue sont interactives : il faut une personne au clavier avec Claude Code.
- La construction consomme du temps d'agent à chaque jalon et à chaque rejeu du vérificateur ; aucun coût n'est
  publié ici.
- La conception s'appuie sur Claude Design dans Claude Code, qui n'est pas forcément ouvert sur tous les comptes.
- Les mods de Claude Code sont en accès anticipé : leur API peut changer.
- Les consignes, documents, commentaires et messages sont surtout en français ; cinq consignes (`pipeline-step1`,
  `step2`, `step3`, `step4.1`, `step4.4`) sont surtout en anglais.
- Le côté serveur vise Linux et macOS. Le mod tourne aussi sur un poste Windows, d'où il joint le serveur des runs
  par SSH.

## Licences

- **Code** (Python, JavaScript, TypeScript, shell, graphes JSON) : [Apache 2.0](LICENSE), voir [NOTICE](NOTICE).
- **Textes** (consignes, `docs/`, `legacy/`, README, textes des graphes) : [CC BY 4.0](LICENSE-docs).
- Dépendances tierces : [THIRD-PARTY.md](THIRD-PARTY.md).

## Voir aussi

- [flux](https://github.com/anthohunt/flux) : le moteur qui joue les graphes.
- [agent-pipeline](https://github.com/anthohunt/agent-pipeline) : la pipeline sœur, pour les agents IA, présentée sur la même fiche.

## Auteur

Anthony Hunt, ingénieur IA à Albi ·
[fiche du projet](https://ingevision.cloud/?p=pipeline) ·
[LinkedIn](https://www.linkedin.com/in/anthony-hunt-3948a9196) · [GitHub](https://github.com/anthohunt)
