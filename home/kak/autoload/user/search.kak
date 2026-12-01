provide-module config-search %{
  # Search match highlighting (colour-neutral fallback; colorschemes may override it)
  set-face global SearchMatch +r
  add-highlighter global/search dynregex '%reg{/}' 0:SearchMatch

  # Clear search highlighting
  map global normal <a-backspace> ':set-register slash ""<ret>' \
  -docstring 'Clear search highlighting'
}
