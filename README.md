# Mon premier env IA

Marine a un MacBook et veut coder avec des agents IA. Il lui faut Orca, Claude Code, git, un compte
GitHub branché, les bons skills et des règles de code, le tout bien configuré dès le premier jour.
Ce dépôt fait tout ça en une commande, puis lui explique comment s'en servir.

**Le guide :** https://remipelloux.github.io/MonPremierEnvIA/

Le guide suit l'interface d'Orca, captures à l'appui : premier lancement, créer un projet, ouvrir Claude,
lier GitHub, une tâche par worktree, voir le site, relire et publier. Le Terminal ne sert qu'une fois,
pour l'installation. Chaque étape a sa liste « À faire », gardée dans le navigateur.

## Installer

Dans l'app Terminal du Mac :

```sh
curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash
```

Ensuite, ces commandes sont disponibles :

| Commande | Ce qu'elle fait |
|---|---|
| `mon-env-ia` | relance l'installation et répare ce qui manque |
| `mon-env-ia --check` | fait le bilan sans rien modifier |
| `mon-env-ia --dry-run` | montre ce qui serait fait |
| `nouveau-projet mon-site` | crée `~/orca/projects/mon-site`, le dépôt git, un dépôt GitHub privé, et l'ajoute dans Orca (`--public` ou `--local` en option) |

## Ce qui est installé

- **Homebrew**, puis `git`, `gh`, `node`, `ripgrep`, `jq`, et `gum` pour l'affichage de l'installeur.
- **Orca** (`brew install --cask stablyai/orca/orca`) et **Claude Code** (installeur officiel).
- **Identité git** et connexion **GitHub** (`gh auth login`).
- **Skills** de Claude, installés avec `npx skills add … -g -a claude-code` depuis leurs dépôts d'origine :
  `humanizer`, `design-taste-frontend` (anti AI slop), `impeccable`, `ui-ux-pro-max`,
  `frontend-design`, `web-design-guidelines`, `orca-cli`.
- **Pelloux guidelines** dans `~/.claude/pelloux-guidelines.md`, importées par un bloc ajouté à
  `~/.claude/CLAUDE.md` (Claude répond en français, explique ce qu'il fait, demande avant toute action
  risquée, et sait quel skill utiliser).

## Choix faits

- **Relançable.** Chaque étape vérifie d'abord si le travail est déjà fait. Une étape qui échoue n'arrête
  pas les suivantes, sauf Homebrew dont tout dépend. Le bilan final dit quoi reprendre, et le code de
  sortie n'est pas nul s'il reste une étape en échec.
- **Le bilan regarde un vrai nouveau terminal** (`zsh -lic`) : un outil installé mais absent du `PATH`
  de Marine compte comme manquant. `.zprofile` et `.zshrc` sont complétés même si Homebrew était déjà là.
- **Journal** dans `~/.mon-env-ia.log`, complété à chaque lancement (jamais vidé par `--check`).
- **Bash 3.2.** C'est celui de macOS : pas de tableaux associatifs ni de syntaxe récente. La CI tourne sur
  un runner macOS pour le vérifier.
- **`gum` pour le TUI**, avec repli en couleurs ANSI tant que Homebrew n'est pas là.
- **Pas de `git clone` au démarrage** : sur un Mac neuf, `git` déclenche l'installation des outils Xcode.
  `install.sh` télécharge l'archive du dépôt avec `curl` dans `~/.mon-env-ia`.
- **Le `CLAUDE.md` existant est respecté** : seul le bloc entre les marqueurs `mon-env-ia` est remplacé.
  L'ancien fichier est copié en `CLAUDE.md.bak-<date>` seulement s'il change, un lien symbolique reste un
  lien, et un bloc aux marqueurs abîmés est laissé tel quel avec un message.
- **Les skills viennent de leurs auteurs**, pas d'une copie ici, pour que `npx skills update -g` les
  tienne à jour.

## Structure

```
install.sh              télécharge le kit et lance setup.sh
setup.sh                enchaîne les étapes, options --check / --dry-run / --yes
lib/config.sh           versions, listes d'outils et de skills
lib/ui.sh               affichage (gum ou ANSI)
lib/checks.sh           vérifications de départ et bilan
lib/steps.sh            Homebrew, outils, Orca, Claude Code, git, GitHub
lib/claude.sh           skills, CLAUDE.md, commandes maison
config/                 CLAUDE.md de Marine et Pelloux guidelines
bin/nouveau-projet      créer un projet lié à GitHub et à Orca
docs/                   le guide (GitHub Pages, HTML/CSS/JS sans build)
docs/img/               captures d'Orca (WebP)
tests/smoke.sh          tests sans rien installer
```

## Tester

```sh
bash tests/smoke.sh                             # syntaxe, simulation, bloc CLAUDE.md, nouveau-projet
/bin/bash tests/smoke.sh                        # idem avec le bash 3.2 du Mac
ALLOW_NON_MAC=1 ./setup.sh --dry-run --yes      # simulation complète hors Mac
python3 -m http.server -d docs 8000             # le guide en local
```
