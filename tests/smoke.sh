#!/bin/bash
# Tests sans rien installer : syntaxe, simulation complète, bloc CLAUDE.md, affichage, nouveau-projet.
# Sur macOS ils tournent avec le bash 3.2 du système, comme chez Marine.
# BASH_BIN=/chemin/vers/bash-3.2 bash tests/smoke.sh  pour tester un autre bash.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
KIT="$PWD"
SH="${BASH_BIN:-/bin/bash}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILS=0
pass() { printf '  ok   %s\n' "$1"; }
fail() { printf '  FAIL %s\n' "$1"; FAILS=$((FAILS + 1)); }
check() { if eval "$2" >/dev/null 2>&1; then pass "$1"; else fail "$1"; fi; }

# Machine isolée : ni le git ni le HOME de la personne qui lance les tests.
export HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/xdg" GIT_CONFIG_GLOBAL="$TMP/gitconfig"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir -p "$HOME/.claude" "$XDG_CONFIG_HOME"
lib() { "$SH" -c ". lib/config.sh; . lib/mac.sh; . lib/ui.sh; . lib/checks.sh; . lib/steps.sh; . lib/claude.sh; KIT_DIR='$KIT'; $1"; }

echo "Syntaxe ($("$SH" -c 'echo $BASH_VERSION'))"
for f in install.sh setup.sh lib/*.sh bin/nouveau-projet tests/smoke.sh; do
  check "$f" "'$SH' -n '$f'"
done

# mon-env-ia relance install.sh pour prendre la dernière version, une seule fois.
printf '#!/bin/bash\necho "MAJ $*"\n' >"$TMP/fake-install.sh"
out="$(MON_ENV_DIR="$PWD" MON_ENV_INSTALLER="file://$TMP/fake-install.sh" ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" "$SH" setup.sh --check 2>&1)"
case "$out" in "MAJ --check") pass "mon-env-ia se met à jour avant de démarrer" ;; *) fail "mise à jour du kit : $out" ;; esac
out="$(MON_ENV_FRESH=1 MON_ENV_DIR="$PWD" MON_ENV_INSTALLER="file://$TMP/fake-install.sh" ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" "$SH" setup.sh --check 2>&1)"
case "$out" in *MAJ*) fail "le kit se retélécharge en boucle" ;; *) pass "pas de deuxième téléchargement" ;; esac

# bash 3.2 de macOS lit « $titre… » comme la variable « titre… » : il faut ${titre}….
if LC_ALL=C grep -nE '\$[A-Za-z_][A-Za-z0-9_]*[^ -~]' install.sh setup.sh lib/*.sh bin/nouveau-projet; then
  fail "variable collée à un caractère non ASCII (écrire \${nom})"
else
  pass "pas de variable collée à un caractère non ASCII"
fi

echo "Simulation complète"
ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" "$SH" setup.sh --dry-run --yes >/dev/null 2>&1
check "identité git manquante : code de sortie non nul" "[ $? != 0 ]"
printf '[user]\n\tname = Marine\n\temail = marine@example.com\n' >"$GIT_CONFIG_GLOBAL"
ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" "$SH" setup.sh --dry-run --yes >"$TMP/out" 2>&1
code=$?
sed -n '1,/Bilan/p' "$TMP/out" >"$TMP/steps"
check "les 10 étapes s'affichent" "grep -q 'Étape 10 sur 10' '$TMP/steps'"
check "aucune étape en échec" "! grep -q '✗' '$TMP/steps'"
check "pas d'erreur bash" "! grep -qE 'unbound variable|command not found|syntax error' '$TMP/out'"
check "le bilan s'affiche" "grep -q 'Outils' '$TMP/out'"
check "code de sortie 0" "[ $code = 0 ]"
FAKE_MACOS=13.1 ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE="$TMP/log" "$SH" setup.sh --dry-run --yes >"$TMP/out131" 2>&1
check "macOS 13.1 : Orca ${ORCA_LEGACY:-1.4.251} annoncé, sans échec" "grep -q '1.4.251' '$TMP/out131' && ! sed -n '1,/Bilan/p' '$TMP/out131' | grep -q '✗'"
check "macOS 13.1 : conseil de mise à jour de macOS à la fin" "grep -q 'Mise à jour de logiciels' '$TMP/out131'"
mkdir -p "$HOME/Applications/Orca.app/Contents"
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>LSMinimumSystemVersion</key><string>13.4</string></dict></plist>\n' >"$HOME/Applications/Orca.app/Contents/Info.plist"
if command -v plutil >/dev/null 2>&1; then
  check "Orca trop récente pour macOS 13.1 : remplacée" "DRY_RUN=1 FAKE_MACOS=13.1 ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE='$TMP/log' lib 'step_orca' | grep -q 'demande macOS 13.4'"
fi
check "Orca illisible ou à jour : gardée" "DRY_RUN=1 FAKE_MACOS=15.0 ALLOW_NON_MAC=1 NO_GUM=1 LOG_FILE='$TMP/log' lib 'step_orca' | grep -q 'Orca déjà là'"
rm -rf "$HOME/Applications/Orca.app"

echo "Adapté au Mac"
check "Darwin → macOS (22.5 = 13.4, 21.0 = 12.0, 23.0 = 14.0, 25.0 = 26.0)" \
  "[ \"\$(lib 'for d in 22.5.0 21.0.0 23.0.0 25.0.0; do darwin_to_macos \$d; done' | tr '\n' ' ')\" = '13.4 12.0 14.0 26.0 ' ]"
check "Intel : versions x86_64" "FETCH_ARCH=x86_64 FETCH_MACOS=13.1 '$SH' lib/fetch-tool.sh --url gum | grep -q 'Darwin_x86_64'"
check "puce Apple : versions arm64" "FETCH_ARCH=arm64 FETCH_MACOS=13.1 '$SH' lib/fetch-tool.sh --url gh | grep -q 'macOS_arm64'"
check "macOS 13.1 : jq 1.7.1 (jq 1.8 demande macOS 14)" "FETCH_MACOS=13.1 '$SH' lib/fetch-tool.sh --url jq | grep -q 'jq-1.7.1'"
check "macOS 13.1 : Node 22, macOS 15 : Node 24" "FETCH_MACOS=13.1 '$SH' lib/fetch-tool.sh --url node | grep -q latest-v22 && FETCH_MACOS=15.0 '$SH' lib/fetch-tool.sh --url node | grep -q latest-v24"
# Orca : choix en direct chez Orca, d'après les minimums publiés par chaque version.
check "macOS 13.1 : Orca la plus récente pour 13.1 (1.4.251)" "FETCH_MACOS=13.1 '$SH' lib/fetch-tool.sh --pick orca | grep -q '^v1.4.251 1.4.251 12.0 '"
check "macOS 15 : dernière Orca" "FETCH_MACOS=15.0 '$SH' lib/fetch-tool.sh --pick orca | grep -q '^latest '"
check "macOS 11 : aucune Orca, erreur claire" "! FETCH_MACOS=11.0 '$SH' lib/fetch-tool.sh --pick orca"
check "--check ne touche pas au journal" "echo garde >'$TMP/log2'; LOG_FILE='$TMP/log2' ALLOW_NON_MAC=1 '$SH' setup.sh --check; grep -qx garde '$TMP/log2'"

echo "Bloc géré dans CLAUDE.md"
md="$HOME/.claude/CLAUDE.md"
printf 'Mes notes\n' >"$md"
lib step_claude_config >/dev/null; lib step_claude_config >/dev/null
check "notes perso conservées" "grep -qx 'Mes notes' '$md'"
check "un seul bloc après deux passages" "[ \$(grep -c 'mon-env-ia:start' '$md') = 1 ]"
check "une seule sauvegarde (rien n'a changé au 2e passage)" "[ \$(ls '$HOME/.claude' | grep -c 'CLAUDE.md.bak') = 1 ]"
check "guidelines copiées et importées" "[ -f '$HOME/.claude/pelloux-guidelines.md' ] && grep -q '^@pelloux-guidelines.md' '$md'"
printf 'Notes\n<!-- mon-env-ia:start -->\nancien bloc sans fin\nNotes après\n' >"$md"
cp "$md" "$TMP/broken"
check "marqueur de fin absent : refus" "! lib step_claude_config"
check "marqueur de fin absent : fichier intact" "cmp -s '$md' '$TMP/broken'"
printf 'Avant\n<!-- mon-env-ia:end -->\nmilieu\n<!-- mon-env-ia:start -->\nfin\n' >"$md"
cp "$md" "$TMP/broken"
check "marqueurs inversés : refus" "! lib step_claude_config"
check "marqueurs inversés : fichier intact" "cmp -s '$md' '$TMP/broken'"
printf 'Lien\n' >"$TMP/dotfile.md"; rm -f "$md"; ln -s "$TMP/dotfile.md" "$md"
lib step_claude_config >/dev/null
check "lien symbolique conservé" "[ -L '$md' ] && grep -q 'mon-env-ia:start' '$TMP/dotfile.md'"

echo "Affichage"
for mode in 1 0; do
  label="$([ $mode = 1 ] && echo sans || echo avec) gum"
  [ $mode = 0 ] && ! command -v gum >/dev/null && { echo "  --   gum absent, test sauté"; continue; }
  check "ui_task réussite ($label)" "NO_GUM=$mode LOG_FILE='$TMP/l' lib 'ui_task test true'"
  check "ui_task échec remonté ($label)" "NO_GUM=$mode LOG_FILE='$TMP/l' lib 'ui_task test false'; [ \$? = 1 ]"
done
check "échec de curl détecté (Claude)" "LOG_FILE='$TMP/l' NO_GUM=1 lib 'CLAUDE_INSTALLER=http://127.0.0.1:9/x; PATH=/usr/bin:/bin; step_claude'; [ \$? != 0 ]"

echo "nouveau-projet"
np() { PROJECTS_DIR="$TMP/p" PATH="/usr/bin:/bin" "$SH" bin/nouveau-projet "$@"; }
check "refuse un nom invalide" "! np Mon_Site --local"
check "crée un projet local" "np demo --local && git -C '$TMP/p/demo' log --oneline | grep -q initial"
check "refuse un projet existant" "! np demo --local"
check "sans identité git : refus, sans dossier à moitié créé" \
  "! GIT_CONFIG_GLOBAL=/dev/null np vide --local 2>/dev/null && [ ! -e '$TMP/p/vide' ]"

echo
[ "$FAILS" = 0 ] && echo "Tout passe." || echo "$FAILS échec(s)."
exit "$FAILS"
