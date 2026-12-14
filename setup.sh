#!/bin/bash
# Installe et configure Orca + Claude Code sur un Mac. Relançable sans risque.
#   mon-env-ia            installe ou répare
#   mon-env-ia --check    fait seulement le bilan
#   mon-env-ia --dry-run  montre ce qui serait fait, sans rien toucher
set -uo pipefail

src="${BASH_SOURCE[0]}"
while [ -L "$src" ]; do # suit le lien ~/.local/bin/mon-env-ia
  dir="$(cd -P "$(dirname "$src")" && pwd)"; src="$(readlink "$src")"
  case "$src" in /*) ;; *) src="$dir/$src" ;; esac
done
KIT_DIR="$(cd -P "$(dirname "$src")" && pwd)"

. "$KIT_DIR/lib/config.sh"
. "$KIT_DIR/lib/mac.sh"
. "$KIT_DIR/lib/ui.sh"
. "$KIT_DIR/lib/checks.sh"
. "$KIT_DIR/lib/steps.sh"
. "$KIT_DIR/lib/claude.sh"

MODE=install
DRY_RUN=0
ASSUME_YES=0
for arg in "$@"; do
  case "$arg" in
    --check) MODE=check ;;
    --dry-run) DRY_RUN=1 ;;
    --yes) ASSUME_YES=1 ;;
    -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) ui_err "Option inconnue : $arg"; exit 2 ;;
  esac
done
export DRY_RUN ASSUME_YES

# « mon-env-ia » repart toujours de la dernière version du kit : un correctif publié
# arrive sans repasser par la commande curl. install.sh met MON_ENV_FRESH=1.
update_kit() {
  if [ "${MON_ENV_FRESH:-0}" = 1 ] || [ "$DRY_RUN" = 1 ]; then return 0; fi
  [ "$KIT_DIR" = "$(cd -P "$KIT_HOME" 2>/dev/null && pwd)" ] || return 0 # copie de travail : on n'y touche pas
  local script
  script="$(curl -fsSL --max-time 20 "$KIT_INSTALLER" 2>/dev/null)"
  case "$script" in
    '#!/bin/bash'*) ;; # une page de wifi d'hôtel n'est pas notre script
    *) script="" ;;
  esac
  if [ -z "$script" ]; then
    ui_warn "Kit pas mis à jour (pas de connexion ?) : je continue avec la version déjà là."
    return 0
  fi
  export MON_ENV_FRESH=1
  exec /bin/bash -c "$script" install.sh "$@"
}
update_kit "$@"

STEPS="step_gum|L'affichage de l'installeur
step_xcode|Outils Xcode d'Apple, avec git
step_cli_tools|Outils de base : GitHub CLI, Node.js
step_orca|Orca, ton éditeur pour agents IA
step_claude|Claude Code
step_git_identity|Ton identité git
step_github|Ton compte GitHub
step_skills|Les skills de Claude
step_claude_config|Pelloux guidelines et consignes de Claude
step_helpers|Commandes nouveau-projet et mon-env-ia"

run_steps() {
  local total i=0 line fn title failed="" IFS=$'\n'
  total="$(printf '%s\n' "$STEPS" | wc -l | tr -d ' ')"
  for line in $STEPS; do
    IFS=$' \t\n' # la liste est déjà découpée ; on rend IFS normal aux commandes appelées
    i=$((i + 1)); fn="${line%%|*}"; title="${line#*|}"
    ui_section "$i" "$total" "$title"
    "$fn" && continue
    failed="$failed\n  - $title"
  done
  FAILED_STEPS="$failed"
}

finish() {
  ui_heading "Bilan"
  ui_info "Ce qui est en place sur ce Mac."
  doctor
  if [ -n "$FAILED_STEPS" ] || [ "$DOCTOR_MISSING" != 0 ]; then
    local why="Il reste ${DOCTOR_MISSING} élément(s) en rouge dans le bilan."
    [ -n "$FAILED_STEPS" ] && why="Étapes à reprendre :$(printf '%b' "$FAILED_STEPS")"
    ui_card warn "Presque prêt" "$why" "" \
      "Relance « mon-env-ia » une fois le problème réglé : ce qui est fait est gardé." \
      "Le détail est dans ${LOG_FILE}."
  else
    ui_card ok "C'est prêt, petite rousse !" \
      "1. Ouvre Orca depuis le dossier Applications." \
      "2. Suis le parcours : ${GUIDE_URL}#/parcours/ouvrir-orca" \
      "3. Une question ? Le chat en bas à droite du guide répond."
  fi
  orca_held_back && ui_note "Ton Mac a macOS $(mac_os) : Orca reste en version $(echo "$ORCA_PICK" | cut -d' ' -f2) pour l'instant." \
    "Pour la dernière version, mets macOS à jour (gratuit, 30 à 45 minutes) :" \
    "Réglages Système → Général → Mise à jour de logiciels. Orca suivra tout seul."
  if [ "$DRY_RUN" != 1 ] && is_mac && ui_confirm "Ouvrir le guide dans le navigateur ?"; then open "${GUIDE_URL}#/parcours/ouvrir-orca"; fi
  [ -z "$FAILED_STEPS" ]
}

check_only() {
  ui_banner "Bilan de ton environnement IA" "Ce qui est en place sur ce Mac."
  load_paths
  doctor
  local missing=$?
  if [ "$missing" = 0 ]; then ui_card ok "Tout est en place."
  else ui_card warn "${missing} élément(s) à corriger" "Lance « mon-env-ia » pour réparer."; fi
  exit "$missing"
}

main() {
  cd "$HOME" || exit 1
  load_paths
  if [ "$MODE" = check ]; then check_only; fi
  if [ "$DRY_RUN" != 1 ]; then
    printf '\n=== %s ===\n' "$(date)" >>"$LOG_FILE" 2>/dev/null || LOG_FILE=/dev/null
  fi
  ui_banner "Mon premier env IA" "Orca, Claude Code, GitHub et les bons skills, en une fois."
  ui_heading "Ton Mac"
  preflight || exit 1
  load_paths
  local titles IFS=$'\n'
  titles="$(printf '%s\n' "$STEPS" | cut -d'|' -f2)"
  # shellcheck disable=SC2086 # une ligne = une étape
  ui_plan "Ce qui va être installé" $titles
  IFS=$' \t\n'
  ui_note "Compte 10 à 20 minutes selon ta connexion." \
    "Tu peux relancer sans risque : ce qui est déjà installé est gardé."
  ui_confirm "On y va ?" || { ui_info "Rien n'a été modifié."; exit 0; }
  run_steps
  finish
}

trap 'printf "\n"; ui_warn "Installation interrompue. Relance « mon-env-ia » pour reprendre."; exit 130' INT

main
