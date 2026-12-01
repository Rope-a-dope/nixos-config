provide-module config-pickers %{
  # Buffer management
  declare-user-mode user-buffer

  map global user b ':enter-user-mode user-buffer<ret>' -docstring 'Buffer management'
  map global user-buffer o ':buffer-only<ret>' -docstring 'Keep only current buffer'

  # Delete every other buffer; modified buffers fail to delete and are kept.
  define-command buffer-only -docstring 'Delete all saved buffers except the current one' %{
    evaluate-commands %sh{
      eval "set -- $kak_quoted_buflist"
      for buf do
        [ "$buf" = "$kak_bufname" ] && continue
        printf "buffer-only-delete '%s'\n" "$(printf '%s' "$buf" | sed "s/'/''/g")"
      done
    }
  }

  define-command -hidden -params 1 buffer-only-delete %{
    try %{ delete-buffer %arg{1} }
  }

  # Fuzzy buffer picker
  define-command buffer-picker %{
    peneira 'buffers: ' %{
      printf '%s\n' $kak_quoted_buflist
    } %{
      buffer %arg{1}
    }
  }

  map global user-buffer b ':buffer-picker<ret>' -docstring 'Fuzzy buffer picker'
  map global user-buffer '(' ':buffer-previous<ret>' -docstring 'Previous buffer'
  map global user-buffer ')' ':buffer-next<ret>' -docstring 'Next buffer'
  map global user-buffer d ':delete-buffer<ret>' -docstring 'Delete buffer'
  map global user-buffer D ':delete-buffer!<ret>' -docstring 'Force-delete buffer'
  map global user-buffer r ':rename-buffer ' -docstring 'Rename buffer'

  # Peneira file and navigation pickers
  map global user f ':peneira-files<ret>' -docstring 'Find file with Peneira'
  map global user l ':peneira-lines<ret>' -docstring 'Find line in current buffer'
  map global user S ':peneira-symbols<ret>' -docstring 'Find symbol in current buffer'
}
