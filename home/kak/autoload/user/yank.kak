provide-module config-yank %{
  # Clipboard mappings
  map global user p ':read-clipboard<ret>:execute-keys p<ret>' -docstring 'Paste from system clipboard'
  map global user y '<a-|>wl-copy<ret>' -docstring 'Yank selections to system clipboard'
  map global user P ':extra-yank-buffile<ret>' -docstring 'Yank current buffer path'
  map global user Y ':extra-yank-cursor<ret>' -docstring 'Yank file path and cursor position'

  # Read the Wayland clipboard
  define-command read-clipboard %{
    set-register dquote %sh{
      wl-paste --no-newline
    }
  }

  # Yank the current buffer path to the default register and the clipboard
  define-command extra-yank-buffile %{
    set-register dquote %val{buffile}
    nop %sh{ printf '%s' "$kak_reg_dquote" | wl-copy >/dev/null 2>&1 }
  }

  # Yank file path, line and column to the default register and the clipboard
  define-command extra-yank-cursor %{
    set-register dquote "%val{buffile} %val{cursor_line} %val{cursor_display_column}"
    nop %sh{ printf '%s' "$kak_reg_dquote" | wl-copy >/dev/null 2>&1 }
  }
}
