
#!/usr/bin/env bash
# Memasang kebutuhan rice Linux Mint 22.x / Ubuntu 24.04.
set -euo pipefail

echo "=== Memasang paket dari repository Ubuntu ==="
sudo apt update
sudo apt install -y \
  software-properties-common \
  git curl xz-utils \
  conky-all cava playerctl plank fonts-inter

echo "=== Menambahkan PPA Ghostty dan Fastfetch ==="
sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch

sudo apt update
sudo apt install -y ghostty fastfetch

echo "=== Memasang Starship ==="
if ! command -v starship >/dev/null 2>&1; then
  curl -sS https://starship.rs/install.sh | sh
else
  echo "Starship sudah terpasang, dilewati."
fi

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

echo "=== Memasang tema WhiteSur ==="
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$T/gtk"
"$T/gtk/install.sh" -c dark -o solid -t purple

echo "=== Memasang ikon WhiteSur ==="
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$T/icon"
"$T/icon/install.sh" -t purple

echo "=== Memasang kursor Bibata ==="
mkdir -p "$HOME/.icons"
curl -fL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Classic.tar.xz \
  | tar -xJ -C "$HOME/.icons"

echo
echo "Semua proses instalasi selesai."
