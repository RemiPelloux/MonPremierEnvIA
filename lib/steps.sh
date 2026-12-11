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

step_homebrew() {
  if [ -n "$(brew_bin)" ]; then ui_ok "Homebrew déjà là"; load_paths; return 0; fi
  ui_note "Homebrew installe les outils pour développeurs." \
    "Ton mot de passe Mac va être demandé : en le tapant, rien ne s'affiche, c'est normal." \
    "Si une fenêtre propose d'installer les outils Xcode, accepte."
  ui_interactive /bin/bash -c '/bin/bash -c "$(curl -fsSL "$0")"' "$BREW_INSTALLER" || return 1
  load_paths
  local b; b="$(brew_bin)"
  [ -n "$b" ] || { [ "${DRY_RUN:-0}" = 1 ] && return 0; ui_err "Homebrew introuvable après l'installation."; return 1; }
  append_once "$HOME/.zprofile" "eval \"\$($b shellenv)\""
  ui_ok "Homebrew installé"
}

brew_has() { brew list "$@" >/dev/null 2>&1; }

step_gum() {
  brew_has --formula gum && { ui_ok "gum déjà là"; return 0; }
  ui_task "Installation de gum (l'affichage de cet installeur)" brew install gum
}

step_cli_tools() {
  local f failed=0
  for f in $BREW_FORMULAS; do
    if brew_has --formula "$f"; then ui_ok "$f déjà là"; continue; fi
    ui_task "Installation de $f" brew install "$f" || failed=1
  done
  return "$failed"
}

step_orca() {
  if [ -d "$ORCA_APP" ] || brew_has --cask "$ORCA_CASK"; then ui_ok "Orca déjà là"; return 0; fi
  ui_task "Installation d'Orca" brew install --cask "$ORCA_CASK"
}

step_claude() {
  append_once "$HOME/.zshrc" "export PATH=\"\$HOME/.local/bin:\$PATH\""
  if command -v claude >/dev/null 2>&1; then
    ui_ok "Claude Code déjà là ($(claude --version 2>/dev/null | head -n 1))"
    return 0
  fi
  ui_task "Installation de Claude Code" bash -c "curl -fsSL https://claude.ai/install.sh | bash"
}

step_git_identity() {
  ui_task "Branche par défaut : main" git config --global init.defaultBranch main
  local name email
  name="$(git config --global user.name 2>/dev/null)"
  email="$(git config --global user.email 2>/dev/null)"
  if [ -n "$name" ] && [ -n "$email" ]; then ui_ok "Identité git : $name <$email>"; return 0; fi
  ui_info "git signe chaque modification avec ton nom et ton e-mail (ceux de GitHub, idéalement)."
  name="$(ui_input "Ton prénom et nom" "${name:-Marine}")"
  email="$(ui_input "Ton e-mail GitHub" "$email")"
  ui_task "Enregistrement du nom" git config --global user.name "$name"
  [ -n "$email" ] && ui_task "Enregistrement de l'e-mail" git config --global user.email "$email"
  return 0
}

step_github() {
  if gh auth status >/dev/null 2>&1; then ui_ok "GitHub déjà connecté"; return 0; fi
  ui_info "Pas encore de compte GitHub ? Crée-le sur https://github.com/signup puis reviens ici."
  if ! ui_confirm "Connecter ton compte GitHub maintenant ?"; then
    ui_warn "Plus tard : tape « gh auth login » dans un terminal."; return 0
  fi
  ui_note "Choisis « GitHub.com », « HTTPS », puis « Login with a web browser »." \
    "Copie le code à 8 caractères affiché, appuie sur Entrée, et colle-le dans le navigateur."
  ui_interactive gh auth login --hostname github.com --git-protocol https --web || return 1
  ui_task "Brancher git sur ton compte GitHub" gh auth setup-git
}
