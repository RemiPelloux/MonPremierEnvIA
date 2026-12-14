# Mon premier env IA

Marine a un MacBook et veut coder avec des agents IA. Il lui faut Orca, Claude Code, git, un compte
GitHub branché, les bons skills et des règles de code, le tout bien configuré dès le premier jour.
Ce dépôt fait tout ça en une commande, puis lui explique comment s'en servir.

**Le guide :** https://remipelloux.github.io/MonPremierEnvIA/

Le guide a deux parties :

- **Le parcours**, neuf étapes à suivre dans l'ordre, une par écran, avec des captures d'Orca et une
  liste « À faire » par étape. La progression reste dans le navigateur, et l'accueil propose de
  reprendre là où Marine s'est arrêtée.
- **Le wiki**, une page par sujet (Orca, Claude Code, git et GitHub, son installation), avec une
  recherche (<kbd>⌘K</kbd>).

Un chat en bas à droite répond à ses questions à partir du guide entier.

## Installer

Dans l'app Terminal du Mac :

```sh
curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash
```

Ensuite, ces commandes sont disponibles :

| Commande | Ce qu'elle fait |
|---|---|
| `mon-env-ia` | prend la dernière version du kit, puis répare ce qui manque |
| `mon-env-ia --check` | fait le bilan sans rien modifier |
| `mon-env-ia --dry-run` | montre ce qui serait fait |
| `nouveau-projet mon-site` | crée `~/orca/projects/mon-site`, le dépôt git, un dépôt GitHub privé, et l'ajoute dans Orca (`--public` ou `--local` en option) |

## Ce qui est installé

- **git** par les outils Xcode d'Apple (`xcode-select --install`).
- `gh`, `node`, `ripgrep`, `jq`, et `gum` pour l'affichage de l'installeur, téléchargés chez leurs
  éditeurs dans `~/.local/bin` par `lib/fetch-tool.sh` (Node dans `~/.local/lib/node`).
- **Orca** (son .dmg officiel, copié dans `/Applications`) et **Claude Code** (installeur officiel).
- **Identité git** et connexion **GitHub** (`gh auth login`).
- **Skills** de Claude, installés avec `npx skills add … -g -a claude-code` depuis leurs dépôts d'origine :
  `humanizer`, `design-taste-frontend` (anti AI slop), `impeccable`, `ui-ux-pro-max`,
  `frontend-design`, `web-design-guidelines`, `orca-cli`.
- **Pelloux guidelines** dans `~/.claude/pelloux-guidelines.md`, importées par un bloc ajouté à
  `~/.claude/CLAUDE.md` (Claude répond en français, explique ce qu'il fait, demande avant toute action
  risquée, et sait quel skill utiliser).

## Choix faits

- **Relançable.** Chaque étape vérifie d'abord si le travail est déjà fait. Une étape qui échoue n'arrête
  pas les suivantes. Le bilan final dit quoi reprendre, et le code de
  sortie n'est pas nul s'il reste une étape en échec.
- **Le bilan regarde un vrai nouveau terminal** (`zsh -lic`) : un outil installé mais absent du `PATH`
  de Marine compte comme manquant. `~/.local/bin` est ajouté au `PATH` dans `.zshrc`.
- **Journal** dans `~/.mon-env-ia.log`, complété à chaque lancement (jamais vidé par `--check`).
- **Bash 3.2.** C'est celui de macOS : pas de tableaux associatifs ni de syntaxe récente. La CI tourne sur
  un runner macOS pour le vérifier.
- **`gum` pour le TUI**, avec repli en couleurs ANSI tant qu'il n'est pas installé.
- **Pas de Homebrew.** En décembre 2026, son installeur refuse les Mac Intel, et il n'a plus de versions
  prêtes pour macOS 13 et 14 : tout se compilerait pendant des heures. Les éditeurs publient des binaires
  pour macOS 13 et plus. Un Homebrew déjà présent reste utilisable, ses outils comptent comme installés.
- **Tout s'adapte au Mac** (`lib/mac.sh`). L'installeur lit le modèle, la puce et la version de macOS,
  et choisit chaque version d'après eux. La puce se lit dans le matériel (`hw.optional.arm64`) : un
  Terminal lancé sous Rosetta répond `x86_64` à `uname -m`, ce qui installerait les versions Intel.
- **macOS 13.0 minimum** (celui de Claude Code).
  - **Orca** est choisie en direct. Chaque version publie `latest-mac.yml` avec son macOS minimum, en
    version Darwin. `fetch-tool.sh --pick orca` prend la plus récente qui s'ouvre sur ce Mac, par
    dichotomie sur les versions publiées (7 lectures au plus).
  - Exemple en décembre 2026 : la 1.4.310 demande macOS 13.4, donc macOS 13.1 reçoit la 1.4.251
    (minimum 12.0). Sa mise à jour automatique s'arrête à la dernière version compatible.
  - Sous macOS 13.5, les terminaux d'Orca passent par le repli prévu par Orca. Seule la fonction
    Computer Use (macOS 14) manque.
  - Si Orca relève encore son minimum, l'installeur suit sans modification. Sans réseau vers GitHub, il
    retombe sur ce qu'on savait en décembre 2026 (`ORCA_MIN_MACOS`, `ORCA_LEGACY`).
  - **Outils en ligne de commande.** Sous macOS 14, `fetch-tool.sh` prend des versions de secours dont
    le binaire déclare `minos` 13.0 ou moins (jq 1.8 demande macOS 14). À partir de macOS 14, il prend
    la dernière version. Si elle ne démarre pas, il installe la version de secours.
  - Node 24 est installé à partir de macOS 13.5, Node 22 en dessous.
  - La CI installe ces versions sur un vrai Mac et vérifie les minimums avec `tests/minos.py` et
    `plutil`.
- **Pas de `git clone` au démarrage** : sur un Mac neuf, `git` déclenche l'installation des outils Xcode.
  `install.sh` télécharge l'archive du dépôt avec `curl` dans `~/.mon-env-ia`. `mon-env-ia` repasse par
  `install.sh` à chaque lancement : un correctif publié arrive sans retaper la commande `curl`.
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
lib/mac.sh              ce que l'installeur sait du Mac : puce, macOS, modèle
lib/steps.sh            outils Xcode, outils, Orca, Claude Code, git, GitHub
lib/fetch-tool.sh       télécharge un outil chez son éditeur (versions selon macOS et processeur)
lib/claude.sh           skills, CLAUDE.md, commandes maison
config/                 CLAUDE.md de Marine et Pelloux guidelines
bin/nouveau-projet      créer un projet lié à GitHub et à Orca
docs/                   le guide (GitHub Pages, HTML/CSS/JS sans build)
docs/content/           les pages en Markdown : parcours/ et wiki/
docs/js/                routeur, rendu Markdown, recherche, progression, chat
docs/vendor/            marked (Markdown vers HTML, licence MIT)
docs/img/               captures d'Orca (WebP)
tools/chat-key.mjs      écrit la config du chat à partir de .env
tests/smoke.sh          tests de l'installeur, sans rien installer
tests/docs.mjs          vérifie les pages, liens et images du wiki
```

## Écrire dans le wiki

Chaque page est un fichier Markdown dans `docs/content/wiki/` (ou `parcours/`), lisible aussi
directement sur GitHub. Pour en ajouter une, crée le fichier puis ajoute-la dans `docs/js/pages.js`.
Ce que le site sait mettre en forme :

- `![texte](../../img/capture.webp "légende")` : une capture qui s'agrandit au clic. Deux images à la
  suite se placent côte à côte. Ajoute ses dimensions dans `IMAGE_SIZES`.
- `> [!NOTE]`, `> [!TIP]`, `> [!WARNING]` : un encadré, comme sur GitHub.
- ` ```sh ` : une commande avec un bouton Copier ; ` ```prompt ` : une phrase à dire à Claude.
- `- [ ] …` : une case de la liste « À faire » (dans le parcours).
- Un lien vers un autre `.md` devient un lien interne du site.

`node tests/docs.mjs` vérifie que tout est relié.

## Le chat

Le chat appelle un modèle DeepSeek (`deepseek-flash`) par une API au format OpenAI, en lui donnant
tout le guide comme connaissance. Le site étant statique, la clé est dans le code de la page :
elle est brouillée pour échapper aux robots qui scannent GitHub, mais quelqu'un de motivé peut la
retrouver. Garde une limite de dépense sur cette clé.

Pour changer de clé ou de modèle : copie `.env.example` en `.env` (jamais commité), remplis-le, puis
`node tools/chat-key.mjs` et commite `docs/js/chat-config.js`.

## Tester

```sh
bash tests/smoke.sh                             # syntaxe, simulation, bloc CLAUDE.md, nouveau-projet
/bin/bash tests/smoke.sh                        # idem avec le bash 3.2 du Mac
ALLOW_NON_MAC=1 ./setup.sh --dry-run --yes      # simulation complète hors Mac
node tests/docs.mjs                             # le wiki : pages, liens, images
python3 -m http.server -d docs 8000             # le guide en local
```
