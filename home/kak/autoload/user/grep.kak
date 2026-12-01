provide-module config-grep %{
  map global user / ':live-grep<ret>' -docstring 'Live project grep'

  # Better :grep!
  set-option global grepcmd 'rg --column --smart-case --sort path'

  map global goto p '<esc>:grep-previous-match<ret>' -docstring 'Grep previous match'
  map global goto n '<esc>:grep-next-match<ret>' -docstring 'Grep next match'
}
