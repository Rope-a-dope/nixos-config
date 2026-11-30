provide-module config-expand %{
  require-module expand

  declare-user-mode expand

  # Space e — expand once
  map global user e ':expand<ret>' -docstring 'Expand selection'

  # Space E — enter repeatable expansion mode
  map global user E ':expand; enter-user-mode -lock expand<ret>' \
    -docstring 'Expand selection repeatedly'

  # Space in expand mode — expand again
  map global expand <space> ':expand<ret>' -docstring 'Expand selection'
}
