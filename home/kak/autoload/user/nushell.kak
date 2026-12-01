provide-module config-nushell %{
  hook global BufCreate .*[.]nu %{
    set-option buffer filetype nu
  }
}
