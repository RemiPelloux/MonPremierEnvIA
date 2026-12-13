#!/bin/bash
# Les outils choisis pour macOS 13.1 démarrent-ils sur macOS 13.1 ? On télécharge chaque binaire,
# Apple Silicon et Intel, et on lit le macOS minimum inscrit dedans (tests/minos.py).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
TARGET="${TARGET_MACOS:-13.1}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
fails=0
le() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n | tail -n 1)" = "$2" ]; } # $1 <= $2
for arch in arm64 x86_64; do
  for tool in gum gh ripgrep jq node; do
    d="$tmp/$arch-$tool"; mkdir -p "$d"
    url="$(FETCH_MACOS="$TARGET" FETCH_ARCH="$arch" /bin/bash lib/fetch-tool.sh --url "$tool")" &&
      curl -fsSL -o "$d/dl" "$url" || { echo "  FAIL $arch $tool : téléchargement"; fails=$((fails + 1)); continue; }
    case "$tool" in
      gh) unzip -q "$d/dl" -d "$d" ;;
      jq) cp "$d/dl" "$d/jq" ;;
      *) tar -xzf "$d/dl" -C "$d" ;;
    esac
    exe="$(find "$d" -type f \( -name gum -o -name gh -o -name rg -o -name jq -o -path '*/bin/node' \) | head -n 1)"
    min="$(python3 tests/minos.py "$exe")" || { echo "  FAIL $arch $tool : $min"; fails=$((fails + 1)); continue; }
    if le "$min" "$TARGET"; then echo "  ok   $arch $tool demande macOS $min"
    else echo "  FAIL $arch $tool demande macOS $min (cible $TARGET)"; fails=$((fails + 1)); fi
  done
done
[ "$fails" = 0 ] && echo "Tout démarre sur macOS $TARGET." || echo "$fails outil(s) trop récents."
exit "$fails"
