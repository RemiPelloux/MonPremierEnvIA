#!/bin/bash
# Tests rapides, sans rien installer : syntaxe, simulation complète, bloc CLAUDE.md, nouveau-projet.
# Sur macOS, ils tournent avec le bash 3.2 du système, comme chez Marine.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
KIT="$PWD"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILS=0
pass() { printf '  ok   %s\n' "$1"; }
fail() { printf '  FAIL %s\n' "$1"; FAILS=$((FAILS + 1)); }
check() { if eval "$2" >/dev/null 2>&1; then pass "$1"; else fail "$1"; fi; }

echo "Syntaxe"
for f in install.sh setup.sh lib/*.sh bin/nouveau-projet tests/smoke.sh; do
  check "$f" "/bin/bash -n '$f'"
done

echo "Simulation complète"
mkdir -p "$TMP/home/.claude"
out="$(HOME="$TMP/home" ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" /bin/bash setup.sh --dry-run --yes 2>&1)"
printf '%s\n' "$out" >"$TMP/out"
check "les 10 étapes s'affichent" "grep -q '\[10/10\]' '$TMP/out'"
check "le bilan s'affiche" "grep -q 'Outils' '$TMP/out'"

echo "Bloc géré dans CLAUDE.md"
printf 'Mes notes\n' >"$TMP/home/.claude/CLAUDE.md"
for _ in 1 2; do
  HOME="$TMP/home" /bin/bash -c ". lib/config.sh; . lib/ui.sh; . lib/claude.sh; KIT_DIR='$KIT'; step_claude_config" >/dev/null
done
md="$TMP/home/.claude/CLAUDE.md"
check "notes perso conservées" "grep -qx 'Mes notes' '$md'"
check "un seul bloc après deux passages" "[ \$(grep -c 'mon-env-ia:start' '$md') = 1 ]"
check "guidelines copiées" "[ -f '$TMP/home/.claude/pelloux-guidelines.md' ]"
check "import des guidelines" "grep -q '^@pelloux-guidelines.md' '$md'"

echo "nouveau-projet"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
np() { HOME="$TMP/home" PROJECTS_DIR="$TMP/p" PATH="/usr/bin:/bin" bin/nouveau-projet "$@"; }
check "refuse un nom invalide" "! np Mon_Site --local"
check "crée un projet local" "np demo --local && git -C '$TMP/p/demo' log --oneline | grep -q initial"
check "refuse un projet existant" "! np demo --local"

echo
[ "$FAILS" = 0 ] && echo "Tout passe." || echo "$FAILS échec(s)."
exit "$FAILS"
