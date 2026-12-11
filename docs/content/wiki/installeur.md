# Ce qui est installé

L'installeur a mis en place tout ton environnement. Voici ce qu'il contient et comment t'en servir.

## Les outils

| Outil | À quoi il sert |
|---|---|
| Homebrew | installe et met à jour les autres outils |
| git | garde l'historique des projets |
| GitHub CLI (`gh`) | parle à GitHub depuis le terminal, Claude s'en sert pour toi |
| Node.js | fait tourner beaucoup de sites et d'outils |
| ripgrep, jq | aident Claude à chercher dans le code et à lire des données |
| Orca | ton espace de travail |
| Claude Code | l'agent qui code avec toi |

Plus : les [skills](skills.md), les [Pelloux guidelines](pelloux.md) et tes consignes dans
[CLAUDE.md](claude-md.md).

## Tes commandes

À taper dans un terminal d'Orca (le **+** des onglets, puis **New Terminal**) :

| Commande | Effet |
|---|---|
| `mon-env-ia --check` | fait le bilan sans rien changer |
| `mon-env-ia` | prend la dernière version du kit, puis répare ce qui manque |
| `nouveau-projet mon-site` | crée un projet, son dépôt GitHub privé, et l'ajoute dans Orca |
| `nouveau-projet mon-site --local` | pareil, sans GitHub |

## Mettre à jour

- **Claude Code** se met à jour tout seul.
- **Orca et les autres outils** : `brew upgrade` dans un terminal.
- **Le kit** : relance `mon-env-ia`.

## Où sont les choses

| Chemin | Contenu |
|---|---|
| `~/orca/projects` | tes projets |
| `~/orca/workspaces` | les copies de travail des tâches |
| `~/.claude/CLAUDE.md` | tes consignes pour Claude |
| `~/.mon-env-ia` | le kit d'installation |
| `~/.mon-env-ia.log` | le journal de l'installation |
