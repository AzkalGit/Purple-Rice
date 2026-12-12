#!/usr/bin/env bash
# Memasang rice. Config lama dicadangkan dulu.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
C="$HOME/.config"
BK="$HOME/.rice-backup/$(date +%Y%m%d-%H%M%S)"

pasang() { # sumber tujuan
  [ -f "$1" ] || return 0
  if [ -e "$2" ]; then
    mkdir -p "$BK$(dirname "$2")"; cp -a "$2" "$BK$2"
  fi
  mkdir -p "$(dirname "$2")"; cp "$1" "$2"
}

read -rp "Pasang semua paket, tema, dan kursor? [y/N] " a
if [[ $a == [yY] ]]; then bash "$R/dependencies.sh"; fi

if compgen -G "$R/fonts/*" >/dev/null; then
  mkdir -p "$HOME/.local/share/fonts/rice"
  cp "$R"/fonts/* "$HOME/.local/share/fonts/rice/"
  fc-cache -f
fi

while IFS= read -r -d '' f; do
  pasang "$f" "$C/${f#"$R/config/"}"
done < <(find "$R/config" -type f -print0)
pasang "$R/bin/start-conky" "$HOME/.local/bin/start-conky"
chmod +x "$HOME/.local/bin/start-conky" "$C/conky/start.sh"

# Ghostty juga membaca file "config" lama, jadi dipindahkan ke cadangan
if [ -f "$C/ghostty/config" ]; then
  mkdir -p "$BK$C/ghostty"; mv "$C/ghostty/config" "$BK$C/ghostty/config"
fi

pasang "$R/shell/rice.bash" "$C/rice.bash"
if ! grep -qF '.config/rice.bash' "$HOME/.bashrc"; then
  mkdir -p "$BK"; cp "$HOME/.bashrc" "$BK/bashrc"
  printf '\n[ -f ~/.config/rice.bash ] && . ~/.config/rice.bash\n' >> "$HOME/.bashrc"
fi

mkdir -p "$C/autostart"
cat > "$C/autostart/conky-rice.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Conky Rice
Exec=$HOME/.local/bin/start-conky
DESK

read -rp "Terapkan pengaturan Plank (menimpa dock kamu)? [y/N] " a
if [[ $a == [yY] && -f "$R/plank/plank.dconf" ]]; then
  mkdir -p "$BK"; dconf dump /net/launchpad/plank/ > "$BK/plank.dconf"
  dconf load /net/launchpad/plank/ < "$R/plank/plank.dconf"
fi

read -rp "Terapkan tema (WhiteSur & Bibata harus sudah terpasang)? [y/N] " a
if [[ $a == [yY] ]]; then
  I=org.cinnamon.desktop.interface
  gsettings set org.cinnamon.theme name 'WhiteSur-Dark-solid-purple'
  gsettings set $I gtk-theme 'WhiteSur-Dark-solid-purple'
  gsettings set $I icon-theme 'WhiteSur-purple-dark'
  gsettings set $I cursor-theme 'Bibata-Modern-Classic'
  gsettings set $I font-name 'Inter 12'
fi

echo "Selesai. Cadangan (jika ada): $BK"
echo "Logout lalu login lagi."
