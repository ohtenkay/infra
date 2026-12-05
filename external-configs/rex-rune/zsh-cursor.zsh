if [[ ${TERM_PROGRAM-} == rex && ${TERM-} == xterm-rex ]]; then
  autoload -Uz add-zle-hook-widget add-zsh-hook

  _rex_update_cursor() {
    case ${KEYMAP-} in
      vicmd|visual) builtin printf '\e[2 q' > /dev/tty ;;
      *)            builtin printf '\e[6 q' > /dev/tty ;;
    esac
  }

  _rex_reset_cursor() {
    builtin printf '\e[0 q' > /dev/tty
  }

  # Set the initial shape at the prompt, independently of other ZLE init widgets.
  add-zsh-hook precmd _rex_update_cursor
  add-zle-hook-widget keymap-select _rex_update_cursor
  add-zsh-hook preexec _rex_reset_cursor
fi
