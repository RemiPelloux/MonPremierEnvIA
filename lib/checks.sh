# shellcheck shell=bash
# Vérifications : avant l'installation (preflight) et bilan complet (doctor).

version_ge() { # vrai si $1 >= $2 (versions du type 14.2.1)
  local IFS=.
  # shellcheck disable=SC2206 # découpage voulu sur les points, que des chiffres
  local a=($1) b=($2) i x y
  for i in 0 1 2; do
    x=${a[$i]:-0}; y=${b[$i]:-0}
    [ "$x" -gt "$y" ] && return 0
    [ "$x" -lt "$y" ] && return 1
  done
  return 0
}

is_mac() { [ "$(uname -s)" = Darwin ]; }
free_gb() { df -Pk "$HOME" | awk 'NR==2 { print int($4 / 1024 / 1024) }'; }

# Sur un Mac sans outils Xcode, /usr/bin/git n'est qu'un leurre qui ouvre une fenêtre d'installation.
git_usable() {
  is_mac || return 0
  xcode-select -p >/dev/null 2>&1 && return 0
  [ -x /opt/homebrew/bin/git ] || [ -x /usr/local/bin/git ] # git d'un Homebrew déjà installé
}

preflight() {
  local failed=0
  if [ "$(id -u)" = 0 ]; then
    ui_err "Lance l'installeur sans sudo : il demandera le mot de passe quand il en aura besoin."
    return 1
  fi
  if is_mac; then
    local v name; v="$(mac_os)"; name="$(mac_os_name "$v")"
    ui_ok "$(mac_summary)"
    if ! version_ge "$v" "$MIN_MACOS"; then
      ui_err "macOS ${v} : Claude Code demande au moins macOS ${MIN_MACOS}. Mets le Mac à jour d'abord."; failed=1
    else ui_ok "macOS ${v}${name:+ $name}"; fi
    mac_rosetta && ui_info "Le Terminal tourne sous Rosetta : j'installe quand même les versions pour puce Apple."
    ui_info "Chaque outil sera pris dans sa version pour ce Mac : $(mac_arch_label), macOS ${v}."
    if ! git_usable && ! id -Gn | grep -qw admin; then
      ui_err "Ton compte Mac n'est pas administrateur : les outils Xcode d'Apple en ont besoin."
      ui_info "Réglages Système → Utilisateurs et groupes : demande à un admin de cocher « administrateur »."
      failed=1
    fi
  elif [ "${ALLOW_NON_MAC:-0}" = 1 ]; then
    ui_warn "Pas un Mac : mode test uniquement."
  else
    ui_err "Ce kit est fait pour macOS."; return 1
  fi
  local gb; gb="$(free_gb)"
  if [ "$gb" -ge "$MIN_FREE_GB" ]; then ui_ok "$gb Go libres sur le disque"
  else
    # df ne compte pas l'espace « purgeable » d'APFS : on prévient sans bloquer.
    ui_warn "Seulement $gb Go libres d'après le système ($MIN_FREE_GB conseillés)."
    ui_confirm "Continuer quand même ?" || failed=1
  fi
  if curl -fsS --max-time 8 -o /dev/null https://github.com; then ui_ok "Connexion internet"
  else ui_err "Pas d'accès à github.com : vérifie le Wi-Fi."; failed=1; fi
  return "$failed"
}

# --- Bilan ---------------------------------------------------------------

DOCTOR_MISSING=0

doctor_line() { # ok(0/1), libellé, détail
  if [ "$1" = 0 ]; then ui_ok "$2 ${C_DIM}$3${C_RESET}"
  else ui_err "$2 ${C_DIM}$3${C_RESET}"; DOCTOR_MISSING=$((DOCTOR_MISSING + 1)); fi
}

check_cmd() { # commande, libellé
  if command -v "$1" >/dev/null 2>&1; then
    doctor_line 0 "$2" "$("$1" --version 2>/dev/null | head -n 1)"
  else
    doctor_line 1 "$2" "absent"
  fi
}

check_tools() {
  if is_mac; then
    xcode-select -p >/dev/null 2>&1; doctor_line $? "Outils Xcode (ligne de commande)" ""
    local app min; app="$(orca_app)"
    if [ -z "$app" ]; then doctor_line 1 "Orca" "absente"
    else
      min="$(orca_min "$app")"
      if [ -z "$min" ] || version_ge "$(mac_os)" "$min"; then doctor_line 0 "Orca" "$(orca_version "$app"), $app"
      else doctor_line 1 "Orca" "demande macOS ${min} : relance « mon-env-ia »"; fi
    fi
  fi
  check_cmd gum "gum (affichage)"
  if git_usable; then check_cmd git "git"; else doctor_line 1 "git" "outils Xcode manquants"; fi
  check_cmd gh "GitHub CLI"
  check_cmd node "Node.js"
  check_cmd rg "ripgrep"
  check_cmd jq "jq"
  check_cmd claude "Claude Code"
}

check_claude_setup() {
  local line name IFS=$'\n'
  for line in $SKILLS; do
    IFS=$' \t\n' # la liste est déjà découpée ; on rend IFS normal aux commandes appelées
    name="$(echo "$line" | cut -d'|' -f2)"
    [ -f "$CLAUDE_DIR/skills/$name/SKILL.md" ]; doctor_line $? "Skill $name" ""
  done
  [ -f "$CLAUDE_DIR/pelloux-guidelines.md" ]; doctor_line $? "Pelloux guidelines" "$CLAUDE_DIR/pelloux-guidelines.md"
  grep -qF "$MARK_START" "$CLAUDE_DIR/CLAUDE.md" 2>/dev/null; doctor_line $? "Consignes Claude" "$CLAUDE_DIR/CLAUDE.md"
  [ -x "$LOCAL_BIN/nouveau-projet" ]; doctor_line $? "Commande nouveau-projet" ""
}

# Ce que verra un nouveau terminal (Orca, Terminal) : pas le PATH de ce script.
check_new_shell() {
  is_mac && command -v zsh >/dev/null 2>&1 || return 0
  local missing
  missing="$(zsh -lic 'for c in git gh node claude; do command -v $c >/dev/null || printf "%s " $c; done' </dev/null 2>/dev/null)"
  [ -z "$missing" ]; doctor_line $? "Commandes visibles dans un nouveau terminal" "${missing:+manquantes : $missing}"
}

check_accounts() {
  local name="" email=""
  if git_usable; then
    name="$(git config --global user.name 2>/dev/null)"
    email="$(git config --global user.email 2>/dev/null)"
  fi
  [ -n "$name" ] && [ -n "$email" ]; doctor_line $? "Identité git" "$name${email:+ <$email>}"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    doctor_line 0 "Compte GitHub connecté" ""
  else
    doctor_line 1 "Compte GitHub connecté" "lance : gh auth login"
  fi
}

doctor() {
  DOCTOR_MISSING=0
  ui_heading "Outils"; check_tools; check_new_shell
  ui_heading "Claude"; check_claude_setup
  ui_heading "Comptes"; check_accounts
  return "$DOCTOR_MISSING"
}
