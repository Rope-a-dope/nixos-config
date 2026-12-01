{ inputs, pkgs-unstable, ... }:

{
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;

    # Named after each plugin's own manifest name, so the plugin directories
    # keep stable, readable names.
    plugins = {
      context7 = "${inputs.claude-plugins-official}/external_plugins/context7";
      code-review = "${inputs.claude-plugins-official}/plugins/code-review";
      frontend-design = "${inputs.claude-plugins-official}/plugins/frontend-design";
      phx = "${inputs.claude-elixir-phoenix}/plugins/elixir-phoenix";
      ecto = "${inputs.claude-elixir-phoenix}/plugins/ecto";
      lv = "${inputs.claude-elixir-phoenix}/plugins/lv";
      ash = "${inputs.claude-marketplace-elixir}/plugins/ash";
      egm = "${inputs.elephant-goldfish-model}";
      hallmark = "${inputs.hallmark}";
      impeccable = "${inputs.impeccable}/plugin";
      superpowers = "${inputs.superpowers}";
    };

    skills = {
      modern-web-guidance = "${inputs.modern-web-guidance}/skills/modern-web-guidance";
    };
  };
}
