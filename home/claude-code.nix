{ inputs, pkgs, ... }:

let
  # Home Manager builds each plugin as a directory of symlinks into the Nix
  # store. Claude Code rejects explicit manifest paths (`skills`, `agents`)
  # that resolve outside the plugin directory, but follows symlinks for the
  # default `skills/` and `agents/` folders. So drop the explicit paths and
  # put the files where the defaults look.
  fixPluginPaths =
    name: src: script:
    pkgs.runCommand "${name}-claude-plugin" { nativeBuildInputs = [ pkgs.jq ]; } ''
      cp -r ${src} $out
      chmod -R u+w $out
      cd $out
      ${script}
    '';

  egmPlugin = fixPluginPaths "egm" inputs.elephant-goldfish-model ''
    # The Claude-specific agent files (with tools/model) live under
    # .claude-plugin/agents; the root agents/ copies are generic.
    rm -rf agents
    mv .claude-plugin/agents agents
    jq 'del(.agents)' .claude-plugin/plugin.json > plugin.json.tmp
    mv plugin.json.tmp .claude-plugin/plugin.json
  '';

  impeccablePlugin = fixPluginPaths "impeccable" "${inputs.impeccable}/plugin" ''
    jq 'del(.skills)' .claude-plugin/plugin.json > plugin.json.tmp
    mv plugin.json.tmp .claude-plugin/plugin.json
  '';
in
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;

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
      egm = egmPlugin;
      hallmark = "${inputs.hallmark}";
      impeccable = impeccablePlugin;
      superpowers = "${inputs.superpowers}";
    };

    skills = {
      modern-web-guidance = "${inputs.modern-web-guidance}/skills/modern-web-guidance";
    };
  };
}
