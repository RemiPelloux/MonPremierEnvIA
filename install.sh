#!/bin/bash
# Installation en une commande :
#   curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash
# Ce script télécharge le kit dans ~/.mon-env-ia puis lance setup.sh.
set -euo pipefail

REPO="${MON_ENV_REPO:-RemiPelloux/MonPremierEnvIA}"
BRANCH="${MON_ENV_BRANCH:-main}"
DEST="${MON_ENV_DIR:-$HOME/.mon-env-ia}"

here=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

# Lancé depuis une copie locale du repo : on l'utilise telle quelle.
if [ -n "$here" ] && [ -f "$here/setup.sh" ]; then
  DEST="$here"
else
  cd "$HOME" # au cas où la commande est lancée depuis l'ancien dossier du kit
  printf '\n  Téléchargement du kit dans %s…\n' "$DEST"
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz" \
    | tar -xz -C "$tmp" --strip-components=1
  # Remplacement en deux temps : l'ancien kit reste utilisable jusqu'au dernier moment.
  rm -rf "$DEST.old"
  if [ -d "$DEST" ]; then mv "$DEST" "$DEST.old"; fi
  mv "$tmp" "$DEST"
  rm -rf "$DEST.old"
fi

# Avec "curl | bash", l'entrée standard est le script lui-même :
# on rebranche le clavier pour que les questions fonctionnent.
if [ -r /dev/tty ]; then
  exec /bin/bash "$DEST/setup.sh" "$@" </dev/tty
fi
exec /bin/bash "$DEST/setup.sh" "$@"
