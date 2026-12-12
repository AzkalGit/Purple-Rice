#!/usr/bin/env bash
# Memasang semua kebutuhan rice (Linux Mint 22.x / basis Ubuntu 24.04)
set -euo pipefail

sudo apt update
sudo apt install -y software-properties-common git curl xz-utils conky-all cava playerctl plank fonts-inter
sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch
sudo apt update
sudo apt install -y ghostty fastfetch

command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh

T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

git clone --depth 1 https://github.com/vinceliuice/WhiteSur-gtk-theme.git "$T/gtk"
"$T/gtk/install.sh" -c dark -o solid -t purple
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$T/icon"
"$T/icon/install.sh" -t purple

mkdir -p "$HOME/.icons"
curl -fL https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Classic.tar.xz \
  | tar -xJ -C "$HOME/.icons"
