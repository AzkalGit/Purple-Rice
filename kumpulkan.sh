#!/usr/bin/env bash
# Menyalin config rice ke ~/dotfiles. File asli tidak diubah.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
C="$HOME/.config"
D="${1:-$HOME/dotfiles}"

mkdir -p "$D"/config/{conky,cava,ghostty,fastfetch} "$D"/{bin,shell,plank}

salin() { if [ -f "$1" ]; then cp "$1" "$2"; else echo "DILEWATI (tidak ada): $1"; fi; }

for f in clock.conf info.conf viz.conf settings.lua common.lua info.lua visualizer.lua start.sh; do
  salin "$C/conky/$f" "$D/config/conky/"
done
salin "$C/cava/viz.conf"          "$D/config/cava/"
salin "$C/ghostty/config.ghostty" "$D/config/ghostty/"
salin "$C/ghostty/border.css"     "$D/config/ghostty/"
salin "$C/fastfetch/config.jsonc" "$D/config/fastfetch/"
for f in starship.toml ascii.txt ascii-rgb.txt stoic.txt; do salin "$C/$f" "$D/config/"; done
salin "$HOME/.local/bin/start-conky" "$D/bin/"

cat > "$D/shell/rice.bash" <<'BASH'
if [[ $- == *i* ]]; then
  if [[ "$TERM_PROGRAM" == "ghostty" ]] && command -v fastfetch >/dev/null; then
    clear
    fastfetch --logo ~/.config/ascii-rgb.txt --logo-type file-raw \
      --logo-width "$(wc -L < ~/.config/ascii.txt)" \
      --logo-height "$(wc -l < ~/.config/ascii.txt)"
  fi
  command -v starship >/dev/null && eval "$(starship init bash)"
fi
BASH

if command -v dconf >/dev/null; then
  dconf dump /net/launchpad/plank/ > "$D/plank/plank.dconf"
fi

# Bersihkan path pribadi dan perangkat audio khusus laptop ini (hanya di salinan)
grep -rlF "$HOME/" "$D/config" "$D/bin" | while read -r f; do sed -i "s|$HOME/|~/|g" "$f"; done
[ -f "$D/config/cava/viz.conf" ] && sed -i 's|^source *=.*|source = auto|' "$D/config/cava/viz.conf"

# Font yang dipakai, disalin dari sistemmu
mkdir -p "$D/fonts"
if command -v fc-list >/dev/null; then
  fc-list --format '%{file}\n' | grep -iE 'googlesanscode|orbitron|audiowide' \
    | while read -r f; do cp "$f" "$D/fonts/"; done || true
fi
ls "$D/fonts"

for f in install.sh dependencies.sh README.md; do salin "$SRC/$f" "$D/"; done
chmod +x "$D"/*.sh "$D"/bin/* "$D"/config/conky/*.sh 2>/dev/null || true

echo; echo "Selesai: $D"
echo "Periksa baris berikut (kosong = aman):"
grep -rniE "api[_-]?key|token|password|/home/" "$D/config" "$D/bin" "$D/shell" || true
