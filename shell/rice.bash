if [[ $- == *i* ]]; then
  if [[ "${TERM_PROGRAM:-}" == "ghostty" ]] && command -v fastfetch >/dev/null 2>&1; then
    clear
    fastfetch
  fi

  if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
  fi
fi
