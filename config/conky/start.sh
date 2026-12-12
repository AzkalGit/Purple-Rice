#!/bin/bash
# Menjalankan semua widget. Jeda awal bisa diatur: start.sh 0
sleep "${1:-5}"
D="$HOME/.config/conky"
OUT="${XDG_RUNTIME_DIR:-/tmp}/rice-cava.txt"

pkill -x conky
pkill -f "cava -p"
sleep 0.5

conky -c "$D/clock.conf" &
conky -c "$D/info.conf" &

if command -v cava >/dev/null; then
  cava -p "$HOME/.config/cava/viz.conf" | while read -r l; do echo "$l" > "$OUT"; done &
fi
conky -c "$D/viz.conf" &
