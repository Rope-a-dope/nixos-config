provide-module config-search %{
  # Search match highlighting
  set-face global SearchMatch rgb:2d353b,rgb:dbbc7f+b
  add-highlighter global/search dynregex '%reg{/}' 0:SearchMatch

  # Clear search highlighting
  map global normal <a-backspace> ':set-register slash ""<ret>' \
  -docstring 'Clear search highlighting'
}
