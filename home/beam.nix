{ pkgs, ... }:

# What building an Elixir/Phoenix/Ash project needs, on the laptops and on
# Beelink (which builds its own releases). One list keeps every machine on the
# same Erlang and Elixir. Editor tooling such as elixir-ls stays in
# development.nix.
{
  home.packages =
    (with pkgs; [
      gnumake # with gcc (editors.nix): NIFs such as picosat_elixir
      # Phoenix projects point their tailwind config at this binary: the
      # standalone CLI that `mix tailwind.install` downloads does not run on
      # NixOS.
      tailwindcss_4
    ])
    ++ (with pkgs.beam29Packages; [
      erlang
      elixir_1_20
      hex
      rebar3
    ]);
}
