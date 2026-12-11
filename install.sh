#!/bin/bash
# Installation en une commande :
#   curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash
# Ce script télécharge le kit dans ~/.mon-env-ia puis lance setup.sh.
# Tout est dans main() : avec « curl | bash », un téléchargement coupé ne lance rien.
set -uo pipefail

main() {
  local repo="${MON_ENV_REPO:-RemiPelloux/MonPremierEnvIA}"
  local branch="${MON_ENV_BRANCH:-main}"
  local dest="${MON_ENV_DIR:-$HOME/.mon-env-ia}"
  local here="" tmp

  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  fi

  # Lancé depuis une copie locale du repo : on l'utilise telle quelle.
  if [ -n "$here" ] && [ -f "$here/setup.sh" ]; then
    dest="$here"
  else
    cd "$HOME" || exit 1 # au cas où la commande est lancée depuis l'ancien dossier du kit
    printf '\n  Téléchargement du kit dans %s…\n' "$dest"
    tmp="$(mktemp -d)"
    if curl -fsSL "https://github.com/$repo/archive/refs/heads/$branch.tar.gz" 2>/dev/null |
      tar -xz -C "$tmp" --strip-components=1 2>/dev/null && [ -f "$tmp/setup.sh" ]; then
      # Remplacement en deux temps : l'ancien kit reste utilisable jusqu'au dernier moment.
      rm -rf "$dest.old"
      if [ -d "$dest" ]; then mv "$dest" "$dest.old"; fi
      mv "$tmp" "$dest" && rm -rf "$dest.old"
    else
      rm -rf "$tmp"
      if [ ! -f "$dest/setup.sh" ]; then
        printf '\n  Téléchargement impossible. Vérifie ta connexion internet, puis relance la commande.\n\n' >&2
        exit 1
      fi
      printf '  Téléchargement impossible : je garde le kit déjà installé.\n'
    fi
    export MON_ENV_FRESH=1 # setup.sh n'a pas à retélécharger
  fi

  # Avec « curl | bash », l'entrée standard est le script lui-même : on rebranche le clavier
  # pour que les questions fonctionnent. Sans terminal (lancé par Claude), on s'en passe.
  if (exec </dev/tty) 2>/dev/null; then
    exec /bin/bash "$dest/setup.sh" "$@" </dev/tty
  fi
  exec /bin/bash "$dest/setup.sh" "$@"
}

main "$@"
