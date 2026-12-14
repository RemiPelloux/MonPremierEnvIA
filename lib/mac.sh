# shellcheck shell=bash
# Ce que l'installeur sait du Mac : puce, version de macOS, modèle. Tout le reste s'y adapte.
# Lu par setup.sh et par lib/fetch-tool.sh. FAKE_MACOS et FETCH_ARCH servent aux tests.

mac_os() { # 13.1
  if [ -n "${FAKE_MACOS:-}" ]; then echo "$FAKE_MACOS"
  elif [ -n "${FETCH_MACOS:-}" ]; then echo "$FETCH_MACOS"
  elif [ "$(uname -s)" = Darwin ]; then sw_vers -productVersion
  else echo 99; fi
}

# Un Terminal lancé sous Rosetta répond x86_64 à uname -m sur une puce Apple :
# on demande au matériel, pour ne pas installer les versions Intel, plus lentes.
mac_arch() { # arm64 ou x86_64
  if [ -n "${FETCH_ARCH:-}" ]; then echo "$FETCH_ARCH"
  elif [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ]; then echo arm64
  else uname -m; fi
}

mac_rosetta() { [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = 1 ]; }

mac_os_name() { # 13.1 → Ventura
  case "${1%%.*}" in
    11) echo "Big Sur" ;; 12) echo Monterey ;; 13) echo Ventura ;; 14) echo Sonoma ;;
    15) echo Sequoia ;; 26) echo Tahoe ;; *) echo "" ;;
  esac
}

mac_model() { # MacBook Air (vide hors Mac)
  system_profiler SPHardwareDataType 2>/dev/null | sed -n 's/^ *Model Name: *//p' | head -n 1
}

mac_chip() { # Apple M1, ou Intel Core i5
  local c; c="$(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
  case "$c" in
    Apple*) echo "$c" ;;
    *Intel*) echo "$c" | sed -E 's/\((R|TM)\)//g; s/ CPU.*//; s/ +/ /g; s/^ //' ;;
    *) [ "$(mac_arch)" = arm64 ] && echo "Apple Silicon" || echo Intel ;;
  esac
}

mac_ram_gb() { echo $(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 )); }

# Les fichiers de mise à jour d'Orca donnent le minimum en version Darwin (celle de uname -r).
darwin_to_macos() { # 22.5.0 → 13.4 ; 21.0.0 → 12.0
  local d="${1%%.*}" m; m="$(echo "$1" | cut -d. -f2)"; m="${m:-0}"
  if [ "$d" -le 22 ]; then [ "$m" -gt 0 ] && m=$((m - 1)); echo "$((d - 9)).$m"
  elif [ "$d" -le 24 ]; then echo "$((d - 9)).$m"
  else echo "$((d + 1)).$m"; fi
}

mac_arch_label() { [ "$(mac_arch)" = arm64 ] && echo "puce Apple" || echo "processeur Intel"; }

mac_summary() { # MacBook Air, Apple M1, 8 Go de mémoire
  local model ram; model="$(mac_model)"; ram="$(mac_ram_gb)"
  printf '%s%s' "${model:+$model, }" "$(mac_chip)"
  [ "$ram" -gt 0 ] && printf ', %s Go de mémoire' "$ram"
  echo
}
