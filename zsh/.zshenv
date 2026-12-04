. "$HOME/.cargo/env"

# Ensure UTF-8 locale suffix so tmux and TUI apps enable UTF-8 (system LANG=en_IN omits .UTF-8)
case "${LANG:-}" in
  *UTF-8*|*utf8*) ;;
  *) export LANG="${LANG:-en_IN}.UTF-8" ;;
esac
export LC_CTYPE="${LANG}"
