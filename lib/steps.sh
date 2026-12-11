# shellcheck shell=bash
# Étapes d'installation. Chacune peut être relancée : elle saute ce qui est déjà fait.

brew_bin() {
  if [ -x /opt/homebrew/bin/brew ]; then echo /opt/homebrew/bin/brew
  elif [ -x /usr/local/bin/brew ]; then echo /usr/local/bin/brew
  else command -v brew 2>/dev/null; fi
}

load_paths() { # rend brew et ~/.local/bin visibles dans cette session
  local b; b="$(brew_bin)"
  [ -n "$b" ] && eval "$("$b" shellenv)"
  case ":$PATH:" in *":$LOCAL_BIN:"*) ;; *) PATH="$LOCAL_BIN:$PATH" ;; esac
  export PATH
}

append_once() { # fichier, ligne : ajoute la ligne si elle n'y est pas déjà
  [ "${DRY_RUN:-0}" = 1 ] && { ui_info "[simulation] ajout dans $1 : $2"; return; }
  touch "$1"
  grep -qxF "$2" "$1" || printf '\n%s\n' "$2" >>"$1"
}

# Les nouveaux terminaux (zsh) doivent trouver brew et ~/.local/bin, pas seulement ce script.
wire_shell() {
  local b; b="$(brew_bin)"
  # .zprofile pour les terminaux de connexion, .zshrc pour ceux qu'ouvrent les applis comme Orca.
  [ -n "$b" ] && append_once "$HOME/.zprofile" "eval \"\$($b shellenv)\""
  [ -n "$b" ] && append_once "$HOME/.zshrc" "eval \"\$($b shellenv)\""
  append_once "$HOME/.zshrc" "export PATH=\"\$HOME/.local/bin:\$PATH\""
}

step_homebrew() {
  if [ -n "$(brew_bin)" ]; then ui_ok "Homebrew déjà là"; load_paths; wire_shell; return 0; fi
  ui_note "Homebrew installe les outils pour développeurs." \
    "Ton mot de passe Mac va être demandé : en le tapant, rien ne s'affiche, c'est normal." \
    "Appuie sur Entrée quand Homebrew le demande, puis patiente."
  ui_interactive /bin/bash -c '/bin/bash -c "$(curl -fsSL "$0")"' "$BREW_INSTALLER"
  load_paths
  [ "${DRY_RUN:-0}" = 1 ] && return 0
  # L'installeur peut échouer à la toute fin (brew update) alors que brew est bien là.
  [ -n "$(brew_bin)" ] || { ui_err "Homebrew n'a pas pu s'installer."; return 1; }
  wire_shell
  ui_ok "Homebrew installé"
}

brew_has() { brew list "$@" >/dev/null 2>&1; }

step_gum() {
  brew_has --formula gum && { ui_ok "gum déjà là"; return 0; }
  ui_task "Installation de gum (l'affichage de cet installeur)" brew install gum
}

node_ok() { # le CLI des skills demande Node $MIN_NODE ou plus
  command -v node >/dev/null 2>&1 && version_ge "$(node -p 'process.versions.node' 2>/dev/null)" "$MIN_NODE"
}

ensure_node() {
  node_ok && return 0
  ui_task "Mise à jour de Node.js" brew upgrade node
  node_ok && return 0
  ui_task "Node.js de Homebrew en priorité" brew link --overwrite node
  node_ok && return 0
  ui_err "Node.js $MIN_NODE ou plus est nécessaire (trouvé : $(node -v 2>/dev/null || echo aucun))."
  return 1
}

step_cli_tools() {
  local f failed=0
  for f in $BREW_FORMULAS; do
    if brew_has --formula "$f"; then ui_ok "$f déjà là"; continue; fi
    ui_task "Installation de $f" brew install "$f" || failed=1
  done
  [ "${DRY_RUN:-0}" = 1 ] || ensure_node || failed=1
  return "$failed"
}

step_orca() {
  if [ -d "$ORCA_APP" ] || brew_has --cask "$ORCA_CASK"; then ui_ok "Orca déjà là"; return 0; fi
  ui_task "Installation d'Orca" brew install --cask "$ORCA_CASK"
}

step_claude() {
  if command -v claude >/dev/null 2>&1; then
    ui_ok "Claude Code déjà là ($(claude --version 2>/dev/null | head -n 1))"
    return 0
  fi
  ui_task "Installation de Claude Code" bash -c "set -o pipefail; curl -fsSL $CLAUDE_INSTALLER | bash" || return 1
  [ "${DRY_RUN:-0}" = 1 ] && return 0
  command -v claude >/dev/null 2>&1 || { ui_err "Claude Code introuvable après l'installation."; return 1; }
}

ask_until() { # libellé, valeur par défaut, motif shell attendu → réponse valide
  local answer
  while :; do
    answer="$(ui_input "$1" "$2")"
    # shellcheck disable=SC2254 # $3 est un motif voulu (ex. ?*@?*.?*)
    case "$answer" in $3) printf '%s' "$answer"; return 0 ;; esac
    [ "${ASSUME_YES:-0}" = 1 ] && return 1
    ui_warn "Réponse attendue : $4" >&2
  done
}

step_git_identity() {
  if [ -z "$(git config --global init.defaultBranch 2>/dev/null)" ]; then
    ui_task "Branche par défaut : main" git config --global init.defaultBranch main
  fi
  local name email
  name="$(git config --global user.name 2>/dev/null)"
  email="$(git config --global user.email 2>/dev/null)"
  if [ -n "$name" ] && [ -n "$email" ]; then ui_ok "Identité git : $name <$email>"; return 0; fi
  ui_info "git signe chaque modification avec ton nom et ton e-mail (ceux de ton compte GitHub)."
  name="$(ask_until "Ton prénom et nom" "$name" "?*" "un nom")" || { ui_warn "Identité git à compléter."; return 1; }
  email="$(ask_until "Ton e-mail GitHub" "$email" "?*@?*.?*" "une adresse e-mail")" || { ui_warn "E-mail git à compléter."; return 1; }
  ui_task "Enregistrement du nom" git config --global user.name "$name" &&
    ui_task "Enregistrement de l'e-mail" git config --global user.email "$email"
}

step_github() {
  if gh auth status >/dev/null 2>&1; then ui_ok "GitHub déjà connecté"; return 0; fi
  ui_info "Pas encore de compte GitHub ? Crée-le sur https://github.com/signup puis reviens ici."
  if ! ui_confirm "Connecter ton compte GitHub maintenant ?"; then
    ui_warn "Plus tard : relance « mon-env-ia »."; return 0
  fi
  ui_note "1. À la question « Authenticate Git with your GitHub credentials? », appuie sur Entrée." \
    "2. Copie le code à 8 caractères affiché (ex. 1A2B-3C4D), puis appuie sur Entrée." \
    "3. Le navigateur s'ouvre : colle le code et valide."
  ui_interactive gh auth login --hostname github.com --git-protocol https --web || return 1
  ui_task "Brancher git sur ton compte GitHub" gh auth setup-git
}
