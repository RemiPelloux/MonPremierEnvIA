#!/bin/bash
# Installe un outil depuis le site de son éditeur, dans la version qui convient à CE Mac
# (puce Apple ou Intel, version de macOS). Sans Homebrew ni compilation : Homebrew ne fournit plus de
# versions prêtes pour macOS 13 et 14, et ne s'installe plus sur les Mac Intel.
#   fetch-tool.sh gum|gh|node|ripgrep|jq|orca    installe l'outil (binaires dans ~/.local/bin)
#   fetch-tool.sh --url <outil>                  affiche seulement l'adresse de téléchargement
#   fetch-tool.sh --pick orca                    « étiquette version minimum minimum-de-la-dernière »
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/config.sh"
. "$here/mac.sh"

mode=install
case "${1:-}" in --url) mode=url; shift ;; --pick) mode=pick; shift ;; esac
tool="${1:?outil attendu}"
bin="${LOCAL_BIN:-$HOME/.local/bin}"
arch="$(mac_arch)"
macos="$(mac_os)"
apple() { [ "$arch" = arm64 ]; }

newer_or_equal() { # $1 >= $2, versions « 13.5.1 »
  [ "$(printf '%s\n%s\n' "$2" "$1" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$2" ]
}

# --- Orca : la version la plus récente qui s'ouvre sur ce macOS ----------------------------------
# Chaque version publie latest-mac.yml avec son macOS minimum (en version Darwin). On le lit au lieu
# de figer une version : quand Orca relèvera encore son minimum, l'installeur suivra tout seul.
ORCA_REPO=stablyai/orca

orca_info() { # étiquette ou latest → « version minimum-macOS » (rien si illisible)
  local path="download/$1" yml v d
  [ "$1" = latest ] && path=latest/download
  yml="$(curl -fsSL --max-time 15 "https://github.com/$ORCA_REPO/releases/$path/latest-mac.yml" 2>/dev/null)" || return 0
  v="$(printf '%s\n' "$yml" | sed -n 's/^version: *//p' | tr -d "\"' \r")"
  d="$(printf '%s\n' "$yml" | sed -n 's/^minimumSystemVersion: *//p' | tr -d "\"' \r")"
  if [ -n "$v" ] && [ -n "$d" ]; then echo "$v $(darwin_to_macos "$d")"; fi
}

orca_tags() { # versions de bureau publiées, de la plus récente à la plus ancienne
  curl -fsSL --max-time 20 "https://api.github.com/repos/$ORCA_REPO/releases?per_page=100" 2>/dev/null |
    grep -oE '"(tag_name|prerelease)": *("[^"]*"|true|false)' |
    awk -F'"' '$2 == "tag_name" { t = $4 } $2 == "prerelease" && $3 ~ /false/ && t ~ /^v[0-9]/ { print t }'
}

orca_fits() { # étiquette → vrai si elle s'ouvre sur ce macOS ; sa ligne reste dans $fit
  fit="$(orca_info "$1")"
  [ -n "$fit" ] && newer_or_equal "$macos" "${fit#* }"
}

orca_pick() {
  local latest tags n lo hi mid tag="" fit=""
  latest="$(orca_info latest)"
  if [ -z "$latest" ]; then # GitHub injoignable : ce qu'on savait en décembre 2026
    if newer_or_equal "$macos" "$ORCA_MIN_MACOS"; then echo "latest ? $ORCA_MIN_MACOS $ORCA_MIN_MACOS"
    else echo "$ORCA_LEGACY ${ORCA_LEGACY#v} 12.0 $ORCA_MIN_MACOS"; fi
    return 0
  fi
  if newer_or_equal "$macos" "${latest#* }"; then echo "latest $latest ${latest#* }"; return 0; fi
  # Dichotomie sur les versions publiées : le minimum ne fait que monter d'une version à l'autre.
  tags="$(orca_tags || true)"
  n="$(printf '%s\n' "$tags" | grep -c . || true)"
  lo=1; hi="$n"
  if [ "$n" -gt 1 ] && orca_fits "$(printf '%s\n' "$tags" | sed -n "${n}p")"; then
    while [ $((hi - lo)) -gt 1 ]; do
      mid=$(((lo + hi) / 2))
      if orca_fits "$(printf '%s\n' "$tags" | sed -n "${mid}p")"; then hi=$mid; else lo=$mid; fi
    done
    tag="$(printf '%s\n' "$tags" | sed -n "${hi}p")"
  elif orca_fits "$ORCA_LEGACY"; then
    tag="$ORCA_LEGACY" # API GitHub saturée, ou versions compatibles trop anciennes pour la liste
  fi
  [ -n "$tag" ] || { echo "Aucune version d'Orca ne s'ouvre sur macOS $macos." >&2; return 1; }
  orca_fits "$tag" || true
  echo "$tag $fit ${latest#* }"
}

# --- Outils en ligne de commande -------------------------------------------------------------------
# Versions de secours mesurées en décembre 2026 : leur binaire déclare un macOS minimum de 13.0 ou
# moins, Apple Silicon et Intel (tests/macos13.sh). Sous macOS 14 on les prend d'office : les éditeurs
# relèvent leur minimum sans prévenir (jq 1.8 demande macOS 14). À partir de 14, on prend la dernière
# version et on revient à celle de secours si elle ne démarre pas.
latest_tag() { # dépôt → étiquette de la dernière version (par la redirection, sans l'API limitée)
  curl -fsSIL -o /dev/null -w '%{url_effective}' --max-time 15 "https://github.com/$1/releases/latest" 2>/dev/null |
    sed -n 's|.*/releases/tag/||p'
}

tag_for() { # dépôt, version de secours, latest|pinned → étiquette
  local t=""
  if [ "$3" = latest ] && newer_or_equal "$macos" 14.0; then t="$(latest_tag "$1" || true)"; fi
  echo "${t:-$2}"
}

url_for() { # latest|pinned
  local v a
  case "$tool" in
    gum)
      v="$(tag_for charmbracelet/gum v2.0.2 "$1")"; v="${v#v}"
      a="$(apple && echo arm64 || echo x86_64)"
      echo "https://github.com/charmbracelet/gum/releases/download/v$v/gum_${v}_Darwin_$a.tar.gz" ;;
    gh)
      v="$(tag_for cli/cli v2.107.0 "$1")"; v="${v#v}"
      a="$(apple && echo arm64 || echo amd64)"
      echo "https://github.com/cli/cli/releases/download/v$v/gh_${v}_macOS_$a.zip" ;;
    ripgrep)
      v="$(tag_for BurntSushi/ripgrep 16.0.0 "$1")"
      a="$(apple && echo aarch64 || echo x86_64)"
      echo "https://github.com/BurntSushi/ripgrep/releases/download/$v/ripgrep-$v-$a-apple-darwin.tar.gz" ;;
    jq)
      v="$(tag_for jqlang/jq jq-1.7.1 "$1")"
      echo "https://github.com/jqlang/jq/releases/download/$v/jq-macos-$(apple && echo arm64 || echo amd64)" ;;
    node)
      # Node 24 demande macOS 13.5 ; Node 22 marche dès macOS 11 et suffit au CLI des skills.
      local major=22 file
      if [ "$1" = latest ] && newer_or_equal "$macos" 13.5; then major=24; fi
      a="$(apple && echo arm64 || echo x64)"
      file="$(curl -fsSL "https://nodejs.org/dist/latest-v$major.x/SHASUMS256.txt" | awk -v a="darwin-$a.tar.gz" '$2 ~ a"$" { print $2 }')"
      [ -n "$file" ] || return 1
      echo "https://nodejs.org/dist/latest-v$major.x/$file" ;;
    orca)
      local tag="${ORCA_TAG:-}" rel=latest/download
      if [ -z "$tag" ]; then tag="$(orca_pick)" || return 1; tag="${tag%% *}"; fi
      [ "$tag" = latest ] || rel="download/$tag"
      echo "https://github.com/$ORCA_REPO/releases/$rel/orca-macos-$(apple && echo arm64 || echo x64).dmg" ;;
    *) echo "Outil inconnu : $tool" >&2; return 2 ;;
  esac
}

case "$mode" in
  pick) [ "$tool" = orca ] || { echo "--pick : seulement orca" >&2; exit 2; }; orca_pick; exit ;;
  url) url_for latest; exit ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$bin"

put() { # fichier trouvé dans l'archive → ~/.local/bin/<nom>
  local found; found="$(find "$tmp/x" -type f -name "$1" -perm -u+x | head -n 1)"
  [ -n "$found" ] || { echo "$1 introuvable dans l'archive" >&2; exit 1; }
  install -m 755 "$found" "$bin/$1"
}

install_from() { # adresse → outil installé
  local dest
  echo "Téléchargement : $1"
  rm -rf "$tmp/x" "$tmp/download"; mkdir -p "$tmp/x"
  curl -fSL --retry 2 -o "$tmp/download" "$1"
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
}

url="$(url_for latest)"
[ -n "$url" ] || { echo "Adresse de téléchargement introuvable pour $tool" >&2; exit 1; }
install_from "$url"

if [ "$tool" = orca ]; then
  plist="$apps/Orca.app/Contents/Info.plist"
  min="$(plutil -extract LSMinimumSystemVersion raw "$plist" 2>/dev/null || true)"
  if [ -n "$min" ] && ! newer_or_equal "$macos" "$min"; then
    echo "Cette Orca demande macOS $min : elle ne s'ouvrira pas sur macOS $macos." >&2; exit 1
  fi
  echo "Orca $(plutil -extract CFBundleShortVersionString raw "$plist" 2>/dev/null || true) installée (macOS ${min:-?} minimum)."
  exit 0
fi

# Un binaire fait pour un macOS plus récent refuse de démarrer : on revient à la version de secours,
# et si elle non plus ne démarre pas, on le dit plutôt que de laisser un outil cassé.
cmd="$tool"; [ "$tool" = ripgrep ] && cmd=rg
if ! "$bin/$cmd" --version >/dev/null 2>&1; then
  alt="$(url_for pinned)"
  if [ -n "$alt" ] && [ "$alt" != "$url" ]; then
    echo "Cette version ne démarre pas sur macOS $macos : j'installe la version de secours."
    install_from "$alt"
  fi
  if ! "$bin/$cmd" --version >/dev/null 2>&1; then
    rm -f "$bin/$cmd"
    echo "$tool ne démarre pas sur macOS $macos ($arch)." >&2
    exit 1
  fi
fi
echo "$tool installé : $("$bin/$cmd" --version 2>/dev/null | head -n 1)"
