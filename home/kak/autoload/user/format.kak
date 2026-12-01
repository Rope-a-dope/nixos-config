provide-module config-format %{
  # Format on save with the same formatters as Neovim's Conform and Helix,
  # run directly through `formatcmd` rather than the language servers:
  # kakoune-lsp's synchronous formatting has no timeout, so a server that
  # never answers (elixir-ls outside a Mix project) would freeze the editor.
  # If a formatter fails or times out, the buffer is left as it was and the
  # file is still written; the error is reported.
  hook global BufSetOption filetype=.* %{
    remove-hooks buffer config-format
    evaluate-commands %sh{
      file=$kak_buffile
      # Nearest ancestor directory of the file that contains $1.
      find_up() {
        dir=$(dirname "$file")
        while :; do
          if [ -e "$dir/$1" ]; then printf '%s' "$dir"; return; fi
          [ "$dir" = / ] && return
          dir=$(dirname "$dir")
        done
      }

      # formatcmd can't see $kak_buffile, so paths are inserted now.
      case "${kak_hook_param#filetype=}" in
        nix)
          cmd="timeout 10 nixfmt"
          ;;
        lua)
          # The path lets stylua find the project's stylua.toml.
          cmd="timeout 10 stylua --stdin-filepath '$file' -"
          ;;
        elixir|eex)
          # From the Mix project root, so .formatter.exs and its plugins
          # (e.g. the HEEx formatter) apply.
          root=$(find_up mix.exs)
          cmd="cd '${root:-$(dirname "$file")}' && timeout 30 mix format --stdin-filename '$file' -"
          ;;
        rust)
          # From the crate root (rustfmt.toml), with the crate's edition.
          root=$(find_up Cargo.toml)
          edition=$( [ -n "$root" ] && sed -n 's/^edition *= *"\([0-9]*\)".*/\1/p' "$root/Cargo.toml" | head -n 1)
          cmd="cd '${root:-$(dirname "$file")}' && timeout 10 rustfmt --edition ${edition:-2021}"
          ;;
        *)
          exit
          ;;
      esac
      printf '%s\n' \
        "set-option buffer formatcmd %{$cmd}" \
        'hook -group config-format buffer BufWritePre .* format-buffer'
    }
  }
}
