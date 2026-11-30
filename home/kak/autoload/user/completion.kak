provide-module config-completion %{
  # Tab: navigate snippet placeholders, otherwise insert a normal Tab
  map global insert <tab> '<a-;>:try lsp-snippets-select-next-placeholders catch %{ execute-keys -with-hooks <lt>tab> }<ret>' -docstring 'Next snippet placeholder or Tab'

  # Window-scoped Tab while the completion menu is shown. Kept in one option so
  # the cleanup can pass the exact keys to unmap's <expected> argument.
  declare-option -hidden str completion_menu_tab_keys '<a-;>:try lsp-snippets-select-next-placeholders catch %{ execute-keys -with-hooks <c-n> }<ret>'

  # Navigate insert completion menu
  hook global InsertCompletionShow .* %{
    map window insert <tab> %opt{completion_menu_tab_keys}
    map window insert <s-tab> <c-p>
  }
  hook global InsertCompletionHide .* %{
    unmap window insert <tab> %opt{completion_menu_tab_keys}
    unmap window insert <s-tab> <c-p>
  }
}
