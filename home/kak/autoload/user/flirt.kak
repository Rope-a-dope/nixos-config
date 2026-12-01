provide-module config-flirt %{
  # Change the current working directory through Flirt in a kak-popup modal
  define-command -docstring 'Change directory through Flirt (select with <space>, then q)' flirt-cd %{
    popup --title Flirt --kak-script %{ try %{ cd %opt{popup_output} } } -- flirt
  }
}
