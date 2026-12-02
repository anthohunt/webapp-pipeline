# Revue 02/12 de webapp-pipeline : terminée

- Branche : https://github.com/anthohunt/webapp-pipeline/tree/revue-0212 (non fusionnée dans `main`)
- CI verte sur le dernier commit de correction (`8dfbff2`) : https://github.com/anthohunt/webapp-pipeline/actions/runs/46908551303
  (les runs suivants : https://github.com/anthohunt/webapp-pipeline/actions/workflows/tests.yml?query=branch%3Arevue-0212)
- Audit : [docs/audit-0212.md](audit-0212.md), 40 critiques (8 hautes, 20 moyennes, 12 basses).

## À savoir

Une autre session « Revue webapp-pipeline », lancée une minute avant celle-ci puis archivée, avait déjà poussé 14 commits
sur `revue-0212` (CI, `tools/get-flux.sh`, dépendances, legacy, démo, `--help`). Je suis reparti de son travail
(avance rapide, sans conflit). J'ai remplacé son `docs/audit-0212.md` par l'audit complet de cette session, qui
mentionne déjà ce que ces commits corrigent.

## Critiques de l'audit

| # | Critique | Statut |
|---|---|---|
| A1 | aucun visuel dans le README | fait : image de la fiche du projet (`/img/pipeline.webp`) en tête, captures des trois applis (`/img/`) ; **à valider par Anthony** : l'image de tête contient les illustrations de robots du site |
| A2 | aucun résultat chiffré, aucune app citée | fait en partie : section « Built with it » (applis citées par le site), nombre de tests ; non fait pour les durées et coûts des runs, absents du dépôt |
| A3 | pas de CI sur `main` | fait sur `revue-0212` (workflow `tests.yml` + badge) ; **à valider par Anthony** : fusion |
| A4 | `.claude/settings.json` (bypassPermissions, e-mail) sur une branche publique | **à valider par Anthony** : retirer ce fichier avant de fusionner (`git rm --cached .claude/settings.json`), puis supprimer la branche ; il sert aux réglages de cette session, je ne l'ai donc pas retiré |
| A5 | flux non épinglé, plantage sans moteur | fait (`tools/get-flux.sh`, commit figé, tests sautés sans flux) |
| A6 | dépendances non déclarées | fait (`requirements.txt`, `requirements-video.txt`, `package.json`) ; types du mod non fournis : expliqué dans le README |
| A7 | le README dit « tout en français », c'est faux | fait : la section Limits nomme les cinq consignes en anglais ; non fait : les traduire (gros travail sur le fond, à décider) |
| A8 | installation silencieuse de graphify | fait (autre session, `6406ea2`) |
| A9 | dépendance à Claude Design, renvoi à un commit absent | fait : renvoi retiré (autre session), accès requis dans la section Limits |
| A10 | accroche faible, liens d'auteur avant le titre | fait |
| A11 | pas de schéma d'architecture | fait (diagramme mermaid, vérifié au rendu) |
| A12 | sortie de la démo absente | fait (extrait réel) |
| A13 | pas de section Limites | fait |
| A14 | README français non copiable | fait (vraies URL, même structure que l'anglais) |
| A15 | nom et étapes différents du site | **à valider par Anthony** : choisir un nom unique (voir gestes ci-dessous) |
| A16 | pas de lien vers agent-pipeline ni vers la vidéo | fait (section « See also », renvoi vers la vidéo de la fiche) |
| A17 | code mort dans les dossiers actifs | fait (autre session, `2506fff`) |
| A18 | skill `pipeline-status` périmé | fait (déplacé dans `legacy/`) |
| A19 | noms des skills sans lien avec les 3 étapes | fait : tableau de correspondance ; non fait : renommage (casserait les graphes et flux) |
| A20 | noms FR/EN mélangés | fait en partie : `exemple/` → `examples/` ; non fait : identifiants du code (le code est en français, c'est assumé et écrit dans le README) |
| A21 | titres anglais sur documents français | fait |
| A22 | historique en bloc, langue alternée | non fait (pas de réécriture de `main`) ; désormais commits atomiques en anglais, règle écrite dans CONTRIBUTING.md |
| A23 | ni tag, ni release, ni changelog | fait : CHANGELOG.md ; **à valider par Anthony** : publier la release (voir gestes ci-dessous) |
| A24 | `main` en retard sur la branche de revue | **à valider par Anthony** : fusion |
| A25 | tests du mod absents du README | fait (section Tests) |
| A26 | moins soigné que les dépôts de référence | fait en partie : badges, démarrage en 3 commandes ; non fait : `marketplace.json` pour `/plugin install` (API des mods en accès anticipé) |
| A27 | `--break-system-packages` conseillé | fait (autre session, `4a380f7`) |
| A28 | `--help` défaillant | fait (autre session) + `sync-webapp-design.py --check`, passé en CI |
| A29 | la démo laisse des traces | fait (autre session, `94cc41f`) |
| A30 | `legacy/` encombrant | fait : `legacy/README.md` l'explique ; le déplacer sur une branche ou un tag reste à décider |
| A31 | références internes datées | fait |
| A32 | chemin périmé en commentaire | fait |
| A33 | anglicismes dans le README français | fait dans README.fr.md (maquette, histoires utilisateur, glossaire pour « run ») ; restent dans les consignes et dans mod/README (vocabulaire de l'outil) |
| A34 | tutoiement et vouvoiement mêlés | fait (mod/README) |
| A35 | jargon non défini | fait (README réécrit) |
| A36 | chemin Windows alors que le README dit Linux/macOS | fait (précisé dans Limits) |
| A37 | imports inutiles, pas de linter | fait (ruff en CI) |
| A38 | fichiers de communauté manquants | fait en partie : CONTRIBUTING.md ; non fait : modèles de ticket |
| A39 | topics génériques | **à valider par Anthony** (voir réglages) |
| A40 | vignettes « Coming soon » sur la fiche du site | **à valider par Anthony** (geste sur le site, hors dépôt) |

## Réglages GitHub proposés (non appliqués)

- **Description** : `Three-stage Claude Code agent pipeline: design a clickable mockup with the client, build with an independent verifier, client review. Runs on flux.`
- **Topics** : `claude-code`, `claude-code-plugin`, `ai-agents`, `multi-agent`, `agentic-workflow`, `llm`, `code-generation`, `supabase`, `vercel`, `react`
- **Site** : `https://ingevision.cloud/?lang=en&p=pipeline`
- **Release** : tag `v0.1.0` sur `8b8e0a3` (contenu du CHANGELOG, section 0.1.0), puis `v0.2.0` après la fusion de `revue-0212`.
- Décocher Wiki et Projects s'ils sont inutilisés.

## Gestes à valider

1. Retirer `.claude/settings.json` de la branche (`git rm --cached .claude/settings.json && git commit`), puis fusionner `revue-0212` dans `main` (en squash si l'historique doit rester court) et supprimer la branche.
2. Appliquer la description, les topics et le site ci-dessus (Settings → General, et l'engrenage « About »).
3. Publier les releases proposées.
4. Site : retirer les vignettes « Coming soon » (Larva & Fish, eDNA Student Hub) de la fiche pipeline, et harmoniser le nom
   (« Web App Pipeline » ici, « Pipeline de création logiciel / agent IA » sur le site).
5. Décider si les cinq consignes en anglais doivent être traduites en français.
