# shellcheck shell=bash
# Affichage du terminal. Utilise gum (charmbracelet) dès qu'il est installé,
# sinon de simples couleurs ANSI : l'installeur marche aussi avant Homebrew.

C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'
C_OK=$'\033[38;5;79m'; C_WARN=$'\033[38;5;220m'; C_ERR=$'\033[38;5;203m'; C_SEA=$'\033[38;5;38m'
ACCENT=220   # jaune balise
SEA=38       # bleu lagon

has_gum() { [ "${NO_GUM:-0}" != 1 ] && command -v gum >/dev/null 2>&1; }

ui_banner() {
  if has_gum; then
    gum style --border rounded --border-foreground "$ACCENT" --padding "1 4" --margin "1 0" \
      --bold "$1" "" "$(gum style --faint "$2")"
    return
  fi
  printf '\n%s  %s%s\n  %s%s%s\n\n' "$C_BOLD" "$1" "$C_RESET" "$C_DIM" "$2" "$C_RESET"
}

ui_section() { # numéro, total, titre
  if has_gum; then
    printf '\n'
    gum style --foreground "$SEA" --bold "[$1/$2] $3"
    return
  fi
  printf '\n%s%s[%s/%s] %s%s\n' "$C_SEA" "$C_BOLD" "$1" "$2" "$3" "$C_RESET"
}

ui_ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_RESET" "$*"; }
ui_warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_RESET" "$*"; }
ui_err()  { printf '  %s✗%s %s\n' "$C_ERR" "$C_RESET" "$*"; }
ui_info() { printf '  %s%s%s\n' "$C_DIM" "$*" "$C_RESET"; }

ui_note() { # paragraphe mis en avant (ex. « ton mot de passe va être demandé »)
  if has_gum; then
    gum style --border normal --border-foreground "$ACCENT" --padding "0 2" --margin "0 2" "$@"
    return
  fi
  printf '\n'; for line in "$@"; do printf '  %s│%s %s\n' "$C_WARN" "$C_RESET" "$line"; done; printf '\n'
}

ui_confirm() { # question → 0 si oui
  [ "${ASSUME_YES:-0}" = 1 ] && return 0
  if has_gum; then
    gum confirm --affirmative "Oui" --negative "Non" "$1"
    return
  fi
  local answer
  read -r -p "  $1 [O/n] " answer
  case "$answer" in n|N|non|Non) return 1 ;; *) return 0 ;; esac
}

ui_input() { # libellé, valeur par défaut → écrit la réponse sur stdout
  if [ "${ASSUME_YES:-0}" = 1 ]; then printf '%s' "$2"; return; fi
  if has_gum; then
    gum input --prompt "  $1 : " --value "$2" --width 60
    return
  fi
  local answer
  read -r -p "  $1 [$2] : " answer
  printf '%s' "${answer:-$2}"
}

# Lance une commande avec un spinner. Sa sortie va dans le journal ; en cas
# d'échec on affiche la fin du journal pour comprendre ce qui s'est passé.
ui_task() { # titre, commande...
  local title="$1"; shift
  if [ "${DRY_RUN:-0}" = 1 ]; then ui_info "[simulation] $*"; return 0; fi
  printf '\n$ %s\n' "$*" >>"$LOG_FILE"
  local status=0
  if has_gum; then
    gum spin --spinner dot --title " $title…" -- \
      bash -c '"$@" >>"$0" 2>&1' "$LOG_FILE" "$@" || status=$?
  else
    printf '  %s…%s %s\r' "$C_DIM" "$C_RESET" "$title"
    "$@" >>"$LOG_FILE" 2>&1 || status=$?
  fi
  if [ "$status" = 0 ]; then ui_ok "$title"; return 0; fi
  # Ctrl-C pendant un spinner gum : on arrête tout plutôt que de passer à la suite.
  [ "$status" = 130 ] && kill -INT $$
  ui_err "$title (code $status)"
  ui_info "Fin du journal ($LOG_FILE) :"
  tail -n 15 "$LOG_FILE" | sed 's/^/      /'
  return "$status"
}

# Pour les commandes qui doivent parler avec la personne (mot de passe, navigateur).
ui_interactive() { # commande...
  if [ "${DRY_RUN:-0}" = 1 ]; then ui_info "[simulation] $*"; return 0; fi
  "$@"
}
