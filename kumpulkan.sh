
#!/usr/bin/env bash
# Mengumpulkan konfigurasi rice ke folder repository.
# File asli di sistem tidak diubah.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
C="$HOME/.config"
D="${1:-$HOME/dotfiles}"

mkdir -p "$D"/config/{conky,cava,ghostty,fastfetch} "$D"/{bin,shell,plank}

salin() {
  local sumber="$1" tujuan="$2"

  if [ -f "$sumber" ]; then
    cp -f "$sumber" "$tujuan"
    echo "OK: $sumber"
  else
    echo "DILEWATI: $sumber"
  fi
}

# Konfigurasi Conky.
for f in clock.conf info.conf viz.conf settings.lua common.lua info.lua visualizer.lua start.sh; do
  salin "$C/conky/$f" "$D/config/conky/"
done

# Konfigurasi aplikasi lain.
salin "$C/cava/viz.conf" "$D/config/cava/"
salin "$C/ghostty/config.ghostty" "$D/config/ghostty/"
salin "$C/ghostty/border.css" "$D/config/ghostty/"
salin "$C/fastfetch/config.jsonc" "$D/config/fastfetch/"

for f in starship.toml ascii.txt ascii-rgb.txt stoic.txt; do
  salin "$C/$f" "$D/config/"
done

salin "$HOME/.local/bin/start-conky" "$D/bin/"

# Membuat integrasi Bash untuk Starship dan Fastfetch.
cat > "$D/shell/rice.bash" <<'BASH'
if [[ $- == *i* ]]; then
  if [[ "${TERM_PROGRAM:-}" == "ghostty" ]] && command -v fastfetch >/dev/null 2>&1; then
    clear
    fastfetch
  fi

  if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
  fi
fi
BASH

# Mengumpulkan pengaturan Plank jika tersedia.
if command -v dconf >/dev/null 2>&1; then
  dconf dump /net/launchpad/plank/ > "$D/plank/plank.dconf"
fi

# Mengumpulkan font yang digunakan.
mkdir -p "$D/fonts"

if command -v fc-list >/dev/null 2>&1; then
  while IFS= read -r f; do
    [ -f "$f" ] && cp -n "$f" "$D/fonts/"
  done < <(
    fc-list --format '%{file}\n' |
    grep -iE 'google.?sans.?code|orbitron|audiowide' || true
  )
fi

# Menyalin file utama repository.
for f in install.sh dependencies.sh README.md; do
  salin "$SRC/$f" "$D/"
done

# Mengatur izin eksekusi.
chmod +x "$D"/*.sh 2>/dev/null || true
chmod +x "$D"/bin/* "$D"/config/conky/*.sh 2>/dev/null || true

echo
echo "Selesai mengumpulkan konfigurasi: $D"
echo "Periksa kemungkinan informasi pribadi:"
grep -rniE 'api[_-]?key|token|password|/home/' \
  "$D/config" "$D/bin" "$D/shell" || true
