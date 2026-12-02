{ pkgs, ... }:

{
  home.packages = [
    pkgs.tuios
    # The Claude Code hooks below reach the TUIOS daemon through socat, and
    # fall back to `tuios agent-hook` without it.
    pkgs.socat
  ];

  xdg.configFile."tuios/config.toml".source = ./files/tuios/config.toml;

  # TUIOS's Claude Code integration: report agent state to the TUIOS rail and
  # Inbox. These are what `tuios integration install claude-code` writes
  # (TUIOS 0.13.3); compare with its output after a TUIOS upgrade.
  programs.claude-code = {
    # Merge into the writable ~/.claude/settings.json and keep its other keys.
    mutableSettings = true;
    settings.hooks = builtins.fromJSON (builtins.readFile ./files/tuios/claude-hooks.json);
    skills.tuios = ./files/tuios/claude-skill.md;
  };
}
