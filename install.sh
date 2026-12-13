
#!/usr/bin/env bash
# Memasang Purple-Rice. Config lama dicadangkan dulu.
set -euo pipefail

R="$(cd "$(dirname "$0")" && pwd)"
C="$HOME/.config"
BK="$HOME/.rice-backup/$(date +%Y%m%d-%H%M%S)"

pasang() {
  local sumber="$1" tujuan="$2"

  [ -f "$sumber" ] || return 0

  if [ -e "$tujuan" ]; then
    mkdir -p "$BK$(dirname "$tujuan")"
    cp -a "$tujuan" "$BK$tujuan"
  fi

  mkdir -p "$(dirname "$tujuan")"
  cp -a "$sumber" "$tujuan"
}

read -rp "Pasang paket, tema, dan kursor? [y/N] " a
if [[ "$a" == [yY] ]]; then
  bash "$R/dependencies.sh"
fi

# Font
if [ -d "$R/fonts" ] && compgen -G "$R/fonts/*" >/dev/null; then
  mkdir -p "$HOME/.local/share/fonts/rice"
  cp -a "$R"/fonts/* "$HOME/.local/share/fonts/rice/"
  fc-cache -f
fi

# Semua konfigurasi aplikasi
if [ -d "$R/config" ]; then
  while IFS= read -r -d '' f; do
    pasang "$f" "$C/${f#"$R/config/"}"
  done < <(find "$R/config" -type f -print0)
fi

# Launcher Conky
if [ -f "$R/bin/start-conky" ]; then
  pasang "$R/bin/start-conky" "$HOME/.local/bin/start-conky"
  chmod +x "$HOME/.local/bin/start-conky"
fi

[ -f "$C/conky/start.sh" ] && chmod +x "$C/conky/start.sh"

# Integrasi Bash
if [ -f "$R/shell/rice.bash" ]; then
  pasang "$R/shell/rice.bash" "$C/rice.bash"

  if ! grep -qF '.config/rice.bash' "$HOME/.bashrc"; then
    mkdir -p "$BK"
    cp -a "$HOME/.bashrc" "$BK/bashrc"
    printf '\n[ -f ~/.config/rice.bash ] && . ~/.config/rice.bash\n' >> "$HOME/.bashrc"
  fi
fi

# Autostart Conky
if [ -x "$HOME/.local/bin/start-conky" ]; then
  mkdir -p "$C/autostart"
  cat > "$C/autostart/conky-rice.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Conky Rice
Exec=$HOME/.local/bin/start-conky
DESK
fi

# Pengaturan Plank
read -rp "Terapkan pengaturan Plank (menimpa dock kamu)? [y/N] " a
if [[ "$a" == [yY] ]]; then
  if [ -f "$R/plank/plank.dconf" ]; then
    mkdir -p "$BK"
    dconf dump /net/launchpad/plank/ > "$BK/plank.dconf"
    dconf load /net/launchpad/plank/ < "$R/plank/plank.dconf"
  else
    echo "Konfigurasi Plank tidak ditemukan, dilewati."
  fi
fi

# Tema
read -rp "Terapkan tema WhiteSur dan Bibata? [y/N] " a
if [[ "$a" == [yY] ]]; then
  I=org.cinnamon.desktop.interface
  gsettings set org.cinnamon.theme name 'WhiteSur-Dark-solid-purple'
  gsettings set "$I" gtk-theme 'WhiteSur-Dark-solid-purple'
  gsettings set "$I" icon-theme 'WhiteSur-purple-dark'
  gsettings set "$I" cursor-theme 'Bibata-Modern-Classic'
  gsettings set "$I" font-name 'Inter 12'
fi

echo "Selesai. Cadangan (jika ada): $BK"
echo "Logout lalu login lagi."

