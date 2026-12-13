# shellcheck shell=bash
# Affichage du terminal. Utilise gum (charmbracelet) dès qu'il est installé,
# sinon de simples couleurs ANSI : l'installeur marche aussi avant d'avoir installé gum.
#
# Attention, bash 3.2 de macOS : une variable collée à un caractère accentué ou à « … »
# se lit mal, le caractère est pris pour la fin du nom. Toujours écrire ${titre}….

# Couleurs lisibles sur le fond blanc du Terminal du Mac comme sur un fond sombre.
SEA=30; GREEN=35; ORANGE=172
C_RESET=$'\033[0m'; C_BOLD=$'\033[1m'; C_DIM=$'\033[2m'
C_SEA=$'\033[38;5;30m'; C_GOLD=$'\033[38;5;178m'
C_OK=$'\033[38;5;35m'; C_WARN=$'\033[38;5;172m'; C_ERR=$'\033[38;5;160m'

# Les questions de gum prennent les mêmes couleurs (variables ignorées par les vieux gum).
export GUM_CONFIRM_SELECTED_BACKGROUND=$SEA GUM_CONFIRM_SELECTED_FOREGROUND=255
export GUM_INPUT_PROMPT_FOREGROUND=$SEA GUM_INPUT_CURSOR_FOREGROUND=$SEA
export GUM_SPIN_SPINNER_FOREGROUND=$SEA

has_gum() { [ "${NO_GUM:-0}" != 1 ] && command -v gum >/dev/null 2>&1; }

# Grand titre : l'ouverture de l'installeur et du bilan.
ui_banner() { # titre, sous-titre
  if has_gum; then
    printf '\n'
    gum style --border rounded --border-foreground "$SEA" --padding "1 3" --margin "0 2" \
      "${C_BOLD}🐋  ${1}${C_RESET}" "${C_DIM}    ${2}${C_RESET}"
    return
  fi
  printf '\n  %s%s🐋  %s%s\n      %s%s%s\n' "$C_SEA" "$C_BOLD" "$1" "$C_RESET" "$C_DIM" "$2" "$C_RESET"
}

# La liste numérotée des étapes à venir, avant de commencer.
ui_plan() { # titre, lignes...
  printf '\n  %s%s%s\n' "$C_BOLD" "$1" "$C_RESET"; shift
  local n=0 line
  for line in "$@"; do
    n=$((n + 1))
    printf '  %s%2d%s  %s\n' "$C_SEA" "$n" "$C_RESET" "$line"
  done
}

# Barre de progression ━━━━──── (pas de découpage de chaîne : bash 3.2 compte les octets).
ui_bar() { # fait, total, largeur
  local filled=$(($1 * $3 / $2)) i=0 full="" rest=""
  while [ "$i" -lt "$3" ]; do
    if [ "$i" -lt "$filled" ]; then full="${full}━"; else rest="${rest}─"; fi
    i=$((i + 1))
  done
  printf '%s%s%s%s%s' "$C_GOLD" "$full" "$C_DIM" "$rest" "$C_RESET"
}

# En-tête d'une étape : la progression, puis le titre.
ui_section() { # numéro, total, titre
  printf '\n\n  %s  %sÉtape %s sur %s%s\n' "$(ui_bar "$1" "$2" 30)" "$C_DIM" "$1" "$2" "$C_RESET"
  printf '  %s%s%s\n' "$C_BOLD" "$3" "$C_RESET"
}

# Intertitre du bilan.
ui_heading() { printf '\n  %s%s%s%s\n' "$C_SEA" "$C_BOLD" "$1" "$C_RESET"; }

ui_ok()   { printf '  %s✓%s %s\n' "$C_OK" "$C_RESET" "$*"; }
ui_warn() { printf '  %s!%s %s\n' "$C_WARN" "$C_RESET" "$*"; }
ui_err()  { printf '  %s✗%s %s\n' "$C_ERR" "$C_RESET" "$*"; }
ui_info() { printf '  %s%s%s\n' "$C_DIM" "$*" "$C_RESET"; }

# Encadré « À savoir » (ex. « ton mot de passe va être demandé »).
ui_note() { # lignes...
  if has_gum; then
    gum style --border rounded --border-foreground "$SEA" --padding "0 2" --margin "1 0 0 2" \
      "${C_SEA}${C_BOLD}À savoir${C_RESET}" "$@"
    return
  fi
  local line
  printf '\n  %s│ %sÀ savoir%s\n' "$C_SEA" "$C_BOLD" "$C_RESET"
  for line in "$@"; do printf '  %s│%s %s\n' "$C_SEA" "$C_RESET" "$line"; done
}

# Carte de fin : verte si tout est prêt, orangée s'il reste à faire.
ui_card() { # ok|warn, titre, lignes...
  local color="$GREEN" c="$C_OK" title line
  [ "$1" = warn ] && { color="$ORANGE"; c="$C_WARN"; }
  title="$2"; shift 2
  if has_gum; then
    printf '\n'
    gum style --border rounded --border-foreground "$color" --padding "1 3" --margin "0 2" \
      "${c}${C_BOLD}${title}${C_RESET}" "" "$@"
    return
  fi
  printf '\n  %s%s%s%s\n\n' "$c" "$C_BOLD" "$title" "$C_RESET"
  for line in "$@"; do printf '  %s\n' "$line"; done
}

ui_confirm() { # question → 0 si oui
  [ "${ASSUME_YES:-0}" = 1 ] && return 0
  printf '\n'
  if has_gum; then
    local rc=0
    gum confirm --affirmative "Oui" --negative "Non" "$1" || rc=$?
    [ "$rc" = 130 ] && kill -INT $$ # gum avale Ctrl-C : on le transmet au script
    return "$rc"
  fi
  local answer
  read -r -p "  ${C_BOLD}${1}${C_RESET} [O/n] " answer
  case "$answer" in n|N|non|Non) return 1 ;; *) return 0 ;; esac
}

ui_input() { # libellé, valeur par défaut → écrit la réponse sur stdout
  if [ "${ASSUME_YES:-0}" = 1 ]; then printf '%s' "$2"; return; fi
  if has_gum; then
    local rc=0
    gum input --prompt "  ${1} › " --value "$2" --width 64 || rc=$?
    [ "$rc" = 130 ] && kill -INT $$
    return "$rc"
  fi
  local answer
  read -r -p "  ${1} [${2}] : " answer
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
    gum spin --spinner dot --title " ${title}…" -- \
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
