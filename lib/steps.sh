# shellcheck shell=bash
# Étapes d'installation. Chacune peut être relancée : elle saute ce qui est déjà fait.

# Homebrew n'est plus utilisé : il ne s'installe plus sur les Mac Intel et n'a plus de versions prêtes
# pour macOS 13 et 14. S'il est déjà là, ses outils restent visibles.
load_paths() { # rend ~/.local/bin (et Homebrew s'il est déjà là) visibles dans cette session
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$b" ]; then eval "$("$b" shellenv)"; break; fi
  done
  case ":$PATH:" in *":$LOCAL_BIN:"*) ;; *) PATH="$LOCAL_BIN:$PATH" ;; esac
  export PATH
}

append_once() { # fichier, ligne : ajoute la ligne si elle n'y est pas déjà
  [ "${DRY_RUN:-0}" = 1 ] && { ui_info "[simulation] ajout dans $1 : $2"; return; }
  touch "$1"
  grep -qxF "$2" "$1" || printf '\n%s\n' "$2" >>"$1"
}

# Les nouveaux terminaux (zsh, Orca) doivent trouver ~/.local/bin, pas seulement ce script.
wire_shell() {
  append_once "$HOME/.zshrc" "export PATH=\"\$HOME/.local/bin:\$PATH\""
}

fetch() { # libellé, outil : télécharge chez l'éditeur (lib/fetch-tool.sh)
  ui_task "$1" /bin/bash "$KIT_DIR/lib/fetch-tool.sh" "$2"
  local status=$?
  hash -r
  return "$status"
}

step_gum() {
  wire_shell
  command -v gum >/dev/null 2>&1 && { ui_ok "gum déjà là"; return 0; }
  fetch "Installation de gum (l'affichage de cet installeur)" gum
}

# git vient des « outils de ligne de commande » d'Apple, installés par une fenêtre du système.
step_xcode() {
  if git_usable; then ui_ok "Outils Xcode déjà là ($(git --version 2>/dev/null))"; return 0; fi
  ui_note "Apple fournit git avec ses outils pour développeurs." \
    "Une fenêtre va s'ouvrir : clique sur « Installer », puis sur « Accepter »." \
    "Compte 5 à 15 minutes. L'installeur attend la fin tout seul."
  ui_interactive xcode-select --install >/dev/null 2>&1
  [ "${DRY_RUN:-0}" = 1 ] && return 0
  ui_task "Installation des outils Xcode (dans la fenêtre d'Apple)" \
    /bin/bash -c 'i=0; until xcode-select -p >/dev/null 2>&1; do i=$((i + 1)); [ $i -gt 360 ] && exit 1; sleep 5; done'
  git_usable && return 0
  ui_err "Les outils Xcode ne sont pas encore là."
  ui_info "Si la fenêtre a été fermée, tape « xcode-select --install », puis relance « mon-env-ia »."
  return 1
}

node_ok() { # le CLI des skills demande Node $MIN_NODE ou plus
  command -v node >/dev/null 2>&1 && version_ge "$(node -p 'process.versions.node' 2>/dev/null)" "$MIN_NODE"
}

step_cli_tools() {
  local line tool cmd label failed=0 IFS=$'\n'
  for line in $TOOLS; do
    IFS=$' \t\n' # la liste est déjà découpée ; on rend IFS normal aux commandes appelées
    tool="${line%%|*}"; cmd="$(echo "$line" | cut -d'|' -f2)"; label="${line##*|}"
    if [ "$tool" = node ] && command -v node >/dev/null 2>&1 && ! node_ok; then
      fetch "Node.js trop ancien ($(node -v)) : nouvelle version" node || failed=1
    elif command -v "$cmd" >/dev/null 2>&1; then
      ui_ok "${label} déjà là"
    else
      fetch "Installation de ${label}" "$tool" || failed=1
    fi
  done
  [ "${DRY_RUN:-0}" = 1 ] || node_ok || { ui_err "Node.js ${MIN_NODE} ou plus est nécessaire."; failed=1; }
  return "$failed"
}

orca_version() { plutil -extract CFBundleShortVersionString raw "$1/Contents/Info.plist" 2>/dev/null || echo "version inconnue"; }

orca_app() { # chemin d'Orca.app s'il est installé
  local a
  for a in /Applications/Orca.app "$HOME/Applications/Orca.app"; do
    [ -d "$a" ] && { echo "$a"; return 0; }
  done
  return 1
}

orca_min() { # macOS minimum déclaré par une Orca.app (vide si illisible)
  plutil -extract LSMinimumSystemVersion raw "$1/Contents/Info.plist" 2>/dev/null
}

# La version d'Orca se choisit en direct chez Orca, d'après le macOS de ce Mac (lib/fetch-tool.sh) :
# « étiquette version minimum minimum-de-la-dernière », par exemple « v1.4.251 1.4.251 12.0 13.4 ».
ORCA_PICK=""
orca_pick() {
  [ -n "$ORCA_PICK" ] || ORCA_PICK="$(/bin/bash "$KIT_DIR/lib/fetch-tool.sh" --pick orca 2>/dev/null)"
  [ -n "$ORCA_PICK" ]
}
orca_held_back() { orca_pick && [ "${ORCA_PICK%% *}" != latest ]; } # la dernière Orca ne s'ouvre pas ici

step_orca() {
  local app min tag ver need latest_min label=Orca
  ui_info "Je cherche la version d'Orca faite pour macOS $(mac_os)."
  if ! orca_pick; then
    ui_err "Aucune version d'Orca ne s'ouvre sur macOS $(mac_os)."
    ui_info "Mets macOS à jour : Réglages Système → Général → Mise à jour de logiciels."
    return 1
  fi
  read -r tag ver need latest_min <<<"$ORCA_PICK"
  [ "$ver" = "?" ] || label="Orca ${ver}"
  if app="$(orca_app)"; then
    min="$(orca_min "$app")"
    if [ -z "$min" ] || version_ge "$(mac_os)" "$min"; then ui_ok "Orca déjà là ($(orca_version "$app"))"; return 0; fi
    # Une Orca téléchargée à la main peut demander un macOS plus récent : elle ne s'ouvre pas.
    ui_warn "L'Orca installée demande macOS ${min} : elle ne peut pas s'ouvrir sur macOS $(mac_os)."
    ui_info "Je la remplace par ${label}, faite pour ton macOS."
  elif [ "$tag" != latest ]; then
    ui_note "La dernière Orca demande macOS ${latest_min} ; ce Mac a macOS $(mac_os)." \
      "J'installe ${label}, la plus récente qui s'ouvre sur ton Mac (macOS ${need} minimum)." \
      "Elle se mettra à jour toute seule quand macOS le sera."
  fi
  export ORCA_TAG="$tag"
  fetch "Installation de ${label}" orca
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
