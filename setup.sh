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

STEPS="step_homebrew|Homebrew, le gestionnaire d'outils
step_gum|L'affichage de l'installeur
step_cli_tools|Outils de base : git, GitHub CLI, Node.js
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
    if [ "$fn" = step_homebrew ]; then ui_err "Sans Homebrew, la suite ne peut pas s'installer."; break; fi
  done
  FAILED_STEPS="$failed"
}

finish() {
  ui_banner "Bilan" "Ce qui est en place sur ce Mac"
  doctor
  if [ -n "$FAILED_STEPS" ]; then
    ui_warn "Étapes à reprendre :"; printf '%b\n' "$FAILED_STEPS"
    ui_info "Relance « mon-env-ia » une fois le problème réglé. Journal : $LOG_FILE"
  fi
  ui_note "Et maintenant :" \
    "1. Ouvre Orca depuis le dossier Applications." \
    "2. Suis le parcours, étape par étape : ${GUIDE_URL}#/parcours/ouvrir-orca" \
    "   Une question ? Le chat en bas à droite du guide répond."
  if [ "$DRY_RUN" != 1 ] && is_mac && ui_confirm "Ouvrir le guide dans le navigateur ?"; then open "${GUIDE_URL}#/parcours/ouvrir-orca"; fi
  [ -z "$FAILED_STEPS" ]
}

main() {
  cd "$HOME" || exit 1
  load_paths
  if [ "$MODE" = check ]; then ui_banner "Bilan de ton environnement IA" "$KIT_DIR"; doctor; exit $?; fi
  if [ "$DRY_RUN" != 1 ]; then
    printf '\n=== %s ===\n' "$(date)" >>"$LOG_FILE" 2>/dev/null || LOG_FILE=/dev/null
  fi
  ui_banner "Ton environnement IA" "Orca, Claude Code, GitHub et les bons skills, en une fois."
  ui_info "Vérifications avant de commencer"
  preflight || exit 1
  ui_note "L'installation prend 10 à 20 minutes selon ta connexion." \
    "Elle peut être relancée sans risque : ce qui est déjà installé est gardé."
  ui_confirm "On y va ?" || { ui_info "Rien n'a été modifié."; exit 0; }
  run_steps
  finish
}

trap 'printf "\n"; ui_warn "Installation interrompue. Relance « mon-env-ia » pour reprendre."; exit 130' INT

main
