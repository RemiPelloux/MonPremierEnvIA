# shellcheck shell=bash disable=SC2034  # variables lues par les autres fichiers
# Réglages partagés par tous les scripts. Bash 3.2 (celui de macOS) : pas de tableaux associatifs.

GUIDE_URL="https://remipelloux.github.io/MonPremierEnvIA/"
KIT_INSTALLER="${MON_ENV_INSTALLER:-https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh}"
KIT_HOME="${MON_ENV_DIR:-$HOME/.mon-env-ia}"   # la copie du kit installée par install.sh

MIN_MACOS="13.0"          # minimum de Claude Code
# La version d'Orca est choisie en direct d'après le macOS du Mac (lib/fetch-tool.sh).
# Ces deux valeurs ne servent que si GitHub ne répond pas : ce qu'on savait en décembre 2026.
ORCA_MIN_MACOS="13.4"     # minimum des versions d'Orca depuis la 1.4.252
ORCA_LEGACY="v1.4.251"    # dernière version d'Orca pour macOS 12 à 13.3
MIN_FREE_GB=10
MIN_NODE="22.20"         # minimum du CLI « skills »
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/orca/projects}"
LOCAL_BIN="$HOME/.local/bin"
CLAUDE_DIR="$HOME/.claude"
LOG_FILE="${LOG_FILE:-$HOME/.mon-env-ia.log}"

CLAUDE_INSTALLER="https://claude.ai/install.sh"
# Outils téléchargés chez leur éditeur par lib/fetch-tool.sh : nom|commande|libellé
TOOLS="gh|gh|GitHub CLI
node|node|Node.js
ripgrep|rg|ripgrep
jq|jq|jq"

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
