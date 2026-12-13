#!/bin/bash
# Installe un outil depuis le site de son éditeur, sans Homebrew ni compilation.
# Homebrew ne fournit plus de versions prêtes pour macOS 13 et 14, et ne s'installe plus sur les Mac Intel :
# les éditeurs, eux, publient des binaires pour macOS 13 et plus, Intel comme Apple Silicon.
#   fetch-tool.sh gum|gh|node|ripgrep|jq|orca    installe l'outil (binaires dans ~/.local/bin)
#   fetch-tool.sh --url <outil>                  affiche seulement l'adresse de téléchargement
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/config.sh"

print_only=0
[ "${1:-}" = --url ] && { print_only=1; shift; }
tool="${1:?outil attendu}"
bin="${LOCAL_BIN:-$HOME/.local/bin}"
arch="${FETCH_ARCH:-$(uname -m)}"                   # arm64 ou x86_64
macos="${FETCH_MACOS:-$(sw_vers -productVersion 2>/dev/null || echo 15.0)}"
apple() { [ "$arch" = arm64 ]; }

newer_or_equal() { # $1 >= $2, versions « 13.5.1 »
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$2" ]
}

# Sous macOS 14, on prend des versions dont le binaire déclare « minos » 13.0 ou moins (vérifié avec
# otool en décembre 2026) : les éditeurs relèvent leur minimum sans prévenir (jq 1.8 demande macOS 14).
tag_for() { # dépôt GitHub, version figée pour macOS 13 → étiquette à télécharger
  if ! newer_or_equal "$macos" 14.0; then echo "$2"; return; fi
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" |
    sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1
}

url_for() {
  local v a
  case "$tool" in
    gum)
      v="$(tag_for charmbracelet/gum v2.0.2)"; v="${v#v}"
      a="$(apple && echo arm64 || echo x86_64)"
      echo "https://github.com/charmbracelet/gum/releases/download/v$v/gum_${v}_Darwin_$a.tar.gz" ;;
    gh)
      v="$(tag_for cli/cli v2.107.0)"; v="${v#v}"
      a="$(apple && echo arm64 || echo amd64)"
      echo "https://github.com/cli/cli/releases/download/v$v/gh_${v}_macOS_$a.zip" ;;
    ripgrep)
      v="$(tag_for BurntSushi/ripgrep 16.0.0)"
      a="$(apple && echo aarch64 || echo x86_64)"
      echo "https://github.com/BurntSushi/ripgrep/releases/download/$v/ripgrep-$v-$a-apple-darwin.tar.gz" ;;
    jq)
      v="$(tag_for jqlang/jq jq-1.7.1)"
      echo "https://github.com/jqlang/jq/releases/download/$v/jq-macos-$(apple && echo arm64 || echo amd64)" ;;
    node)
      # Node 24 demande macOS 13.5 ; Node 22 marche dès macOS 11 et suffit au CLI des skills.
      local major=22 file
      newer_or_equal "$macos" 13.5 && major=24
      a="$(apple && echo arm64 || echo x64)"
      file="$(curl -fsSL "https://nodejs.org/dist/latest-v$major.x/SHASUMS256.txt" | awk -v a="darwin-$a.tar.gz" '$2 ~ a"$" { print $2 }')"
      [ -n "$file" ] || return 1
      echo "https://nodejs.org/dist/latest-v$major.x/$file" ;;
    orca)
      # Sous macOS 13.4, la dernière version d'Orca ne s'ouvre pas : on prend la dernière qui marche.
      local rel=latest/download
      newer_or_equal "$macos" "$ORCA_MIN_MACOS" || rel="download/$ORCA_LEGACY"
      echo "https://github.com/stablyai/orca/releases/$rel/orca-macos-$(apple && echo arm64 || echo x64).dmg" ;;
    *) echo "Outil inconnu : $tool" >&2; return 2 ;;
  esac
}

url="$(url_for)"
[ -n "$url" ] || { echo "Adresse de téléchargement introuvable pour $tool" >&2; exit 1; }
if [ "$print_only" = 1 ]; then echo "$url"; exit 0; fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$bin"
echo "Téléchargement : $url"
curl -fSL --retry 2 -o "$tmp/download" "$url"

put() { # fichier trouvé dans l'archive → ~/.local/bin/<nom>
  local found; found="$(find "$tmp/x" -type f -name "$1" -perm -u+x | head -n 1)"
  [ -n "$found" ] || { echo "$1 introuvable dans l'archive" >&2; exit 1; }
  install -m 755 "$found" "$bin/$1"
}

mkdir -p "$tmp/x"
case "$tool" in
  gum) tar -xzf "$tmp/download" -C "$tmp/x"; put gum ;;
  ripgrep) tar -xzf "$tmp/download" -C "$tmp/x"; put rg ;;
  gh) unzip -q "$tmp/download" -d "$tmp/x"; put gh ;;
  jq) install -m 755 "$tmp/download" "$bin/jq" ;;
  node)
    tar -xzf "$tmp/download" -C "$tmp/x"
    dest="$HOME/.local/lib/node"
    rm -rf "$dest"; mkdir -p "$(dirname "$dest")"
    mv "$tmp/x"/node-v* "$dest"
    for c in node npm npx; do ln -sf "$dest/bin/$c" "$bin/$c"; done ;;
  orca)
    # Les administrateurs peuvent écrire dans /Applications ; sinon, ~/Applications.
    apps="${ORCA_APPS_DIR:-/Applications}"
    [ -w "$apps" ] || { apps="$HOME/Applications"; mkdir -p "$apps"; }
    hdiutil attach -nobrowse -readonly -noautoopen -mountpoint "$tmp/mnt" "$tmp/download" >/dev/null
    rm -rf "$apps/Orca.app"
    ditto "$tmp/mnt/Orca.app" "$apps/Orca.app" || { hdiutil detach -quiet "$tmp/mnt"; exit 1; }
    hdiutil detach -quiet "$tmp/mnt" || true
    ln -sf "$apps/Orca.app/Contents/Resources/bin/orca" "$bin/orca" ;;
esac
# Un binaire fait pour un macOS plus récent refuse de démarrer : on le dit plutôt que de laisser un outil cassé.
cmd="$tool"; [ "$tool" = ripgrep ] && cmd=rg
if [ "$tool" != orca ] && ! "$bin/$cmd" --version >/dev/null 2>&1; then
  rm -f "$bin/$cmd"
  echo "$tool ne démarre pas sur macOS $macos ($(uname -m))." >&2
  exit 1
fi
echo "$tool installé."
