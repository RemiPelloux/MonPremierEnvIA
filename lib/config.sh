# shellcheck shell=bash disable=SC2034  # variables lues par les autres fichiers
# Réglages partagés par tous les scripts. Bash 3.2 (celui de macOS) : pas de tableaux associatifs.

GUIDE_URL="https://remipelloux.github.io/MonPremierEnvIA/"
KIT_INSTALLER="${MON_ENV_INSTALLER:-https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh}"
KIT_HOME="${MON_ENV_DIR:-$HOME/.mon-env-ia}"   # la copie du kit installée par install.sh

MIN_MACOS="13.4"          # minimum demandé par Orca
MIN_FREE_GB=10
MIN_NODE="22.20"         # minimum du CLI « skills »
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/orca/projects}"
LOCAL_BIN="$HOME/.local/bin"
CLAUDE_DIR="$HOME/.claude"
LOG_FILE="${LOG_FILE:-$HOME/.mon-env-ia.log}"

CLAUDE_INSTALLER="https://claude.ai/install.sh"
BREW_INSTALLER="https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"
BREW_FORMULAS="git gh node ripgrep jq"
ORCA_CASK="stablyai/orca/orca"   # le nom court "orca" est un autre logiciel
ORCA_APP="/Applications/Orca.app"

# Une ligne par skill : dépôt|nom|à quoi il sert
SKILLS="blader/humanizer|humanizer|rend tes textes moins « écrits par une IA »
Leonxlnx/taste-skill|design-taste-frontend|anti AI slop pour les sites web
pbakaus/impeccable|impeccable|concevoir, critiquer et peaufiner une interface
nextlevelbuilder/ui-ux-pro-max-skill|ui-ux-pro-max|base de connaissances UI/UX
anthropics/skills|frontend-design|direction visuelle qui ne fait pas template
vercel-labs/agent-skills|web-design-guidelines|audit UI et accessibilité
stablyai/orca|orca-cli|permet à Claude de piloter Orca"

MARK_START="<!-- mon-env-ia:start -->"
MARK_END="<!-- mon-env-ia:end -->"
