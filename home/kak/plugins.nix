# Kakoune plugins.
#
# Passed to `pkgs.kakoune.override { plugins = ...; }` in ../editors.nix. The
# wrapper links each plugin under share/kak/autoload/plugins/<pname> and adds
# share/kak/bin to Kakoune's PATH (that is where hop-kak's binary lives).
# ../editors.nix links that plugins directory into ~/.config/kak/autoload.
#
# Third-party plugins are pinned to exact upstream revisions. To update one,
# bump `rev`, set `hash = lib.fakeHash`, and copy the hash from the error.
{ pkgs }:

let
  inherit (pkgs)
    fetchFromCodeberg
    fetchFromGitHub
    fetchFromGitLab
    ;
  inherit (pkgs.kakouneUtils) buildKakounePluginFrom2Nix;
in
{
  # --- From nixpkgs ---------------------------------------------------------

  # https://github.com/alexherbo2/auto-pairs.kak
  inherit (pkgs.kakounePlugins) auto-pairs-kak;

  # https://github.com/evanrelf/byline.kak
  inherit (pkgs.kakounePlugins) byline-kak;

  # https://git.sr.ht/~hadronized/hop.kak (binary only: share/kak/bin/hop-kak)
  inherit (pkgs.kakounePlugins) hop-kak;

  # https://github.com/occivink/kakoune-vertical-selection
  # Needed by kakoune-text-objects' `v` (vertical selection) object.
  inherit (pkgs.kakounePlugins) kakoune-vertical-selection;

  # --- Pinned upstream ------------------------------------------------------

  # Lua scripting support (used by Peneira)
  # https://github.com/gustavo-hms/luar
  luar = buildKakounePluginFrom2Nix {
    pname = "luar";
    version = "2024-10-29";
    src = fetchFromGitHub {
      owner = "gustavo-hms";
      repo = "luar";
      rev = "2f430316f8fc4d35db6c93165e2e77dc9f3d0450";
      hash = "sha256-vHn/V3sfzaxaxF8OpA5jPEuPstOVwOiQrogdSGtT6X4=";
    };
  };

  # Fuzzy finder
  # https://github.com/gustavo-hms/peneira
  peneira = buildKakounePluginFrom2Nix {
    pname = "peneira";
    version = "2024-10-29";
    src = fetchFromGitHub {
      owner = "gustavo-hms";
      repo = "peneira";
      rev = "cd47a790f3cfce9e9dfeb7a1c4ed85433c906158";
      hash = "sha256-sEyxtNu1VEsU7Txi02ZVJirwYL7GKBh2VI7SbyVht6c=";
    };

    postPatch = ''
      # peneira-symbols needs Universal Ctags JSON output. Call it by store
      # path instead of PATH, where `ctags` is Emacs ctags or missing.
      substituteInPlace peneira.lua \
        --replace-fail '"ctags --output-format=json' \
          '"${pkgs.universal-ctags}/bin/ctags --output-format=json'

      # This config adds window/number-lines from a WinCreate hook, but a
      # picker window may lack it (e.g. already removed); don't abort over that.
      substituteInPlace peneira.kak \
        --replace-fail '    remove-highlighter window/number-lines' \
          '    try %{ remove-highlighter window/number-lines }'
    '';
  };

  # Cursor line/column highlighting (`cursorcolumn`)
  # https://github.com/insipx/kak-crosshairs
  kak-crosshairs = buildKakounePluginFrom2Nix {
    pname = "kak-crosshairs";
    version = "0-unstable-2020-01-27";
    src = fetchFromGitHub {
      owner = "insipx";
      repo = "kak-crosshairs";
      rev = "7edba13c535ce1bc67356b1c9461f5d261949d29";
      hash = "sha256-VOn9GGHludJasEwcCv6t1Q3/63w9139MCEkdRDnTw6E=";
    };
  };

  # Expand the selection to enclosing text objects
  # https://github.com/occivink/kakoune-expand
  kakoune-expand = buildKakounePluginFrom2Nix {
    pname = "kakoune-expand";
    version = "0-unstable-2023-04-23";
    src = fetchFromGitHub {
      owner = "occivink";
      repo = "kakoune-expand";
      rev = "36da21591c78a7886714b0bd3b319fb57adbe182";
      hash = "sha256-v6xQHUCvD0wvDO9Biek7uhFpnssUqoWVEog4ndY4w2U=";
    };
  };

  # Numbered file bookmarks. The GitHub repo is archived and prints a
  # "moved to Codeberg" warning at startup; use Codeberg.
  # https://codeberg.org/raiguard/kak-harpoon
  kak-harpoon = buildKakounePluginFrom2Nix {
    pname = "kak-harpoon";
    version = "0-unstable-2025-12-28";
    src = fetchFromCodeberg {
      owner = "raiguard";
      repo = "kak-harpoon";
      rev = "28e2019d4a619e3a4a14d420177532a82c7903f3";
      hash = "sha256-jO9ceZ4MKM+yBwhXPl4duKeSJMnPRMGL/4+/UxwM8Og=";
    };
  };

  # Select the file/commit under the cursor in git status and log buffers
  # (needed by the %val{selections} mappings in user/git.kak)
  # https://github.com/chambln/kakoune-kit
  kakoune-kit = buildKakounePluginFrom2Nix {
    pname = "kakoune-kit";
    version = "0-unstable-2022-10-30";
    src = fetchFromGitHub {
      owner = "chambln";
      repo = "kakoune-kit";
      rev = "0b5c9662cdf43197e9bc93c12958b5de5e93c247";
      hash = "sha256-M/lSI/772avrusPXmLrV9X3I96x0/lhu+hdUyU3UuYI=";
    };

    # Kakoune 2022.10 turned <a-x> into "trim to full lines" and made x
    # select whole lines. Upstream still uses <a-x>, which now fails on a
    # cursor selection, so kit silently selected nothing.
    postPatch = ''
      substituteInPlace rc/kit.kak --replace-fail '<a-x>' 'x'
    '';
  };

  # Live project grep
  # https://codeberg.org/raiguard/kak-live-grep
  kak-live-grep = buildKakounePluginFrom2Nix {
    pname = "kak-live-grep";
    version = "0-unstable-2025-12-28";
    src = fetchFromCodeberg {
      owner = "raiguard";
      repo = "kak-live-grep";
      rev = "fb03dade139c6de8df6cdd45cce15b8b528dcec8";
      hash = "sha256-3xyNPZZXtKeNgyun29+uUJsomUexLEw/h+RGOAzRAAE=";
    };
  };

  # Saved selections to iterate over
  # https://github.com/occivink/kakoune-phantom-selection
  kakoune-phantom-selection = buildKakounePluginFrom2Nix {
    pname = "kakoune-phantom-selection";
    version = "0-unstable-2023-10-03";
    src = fetchFromGitHub {
      owner = "occivink";
      repo = "kakoune-phantom-selection";
      rev = "ffbed4ac8a9b2f0277213ca479a62ccc6620e33d";
      hash = "sha256-KnLoaC9uZVcZDZuuqxe9LMmveH0m4LwQJtUhDolKWOA=";
    };
  };

  # REPLs running in a Kakoune buffer
  # https://gitlab.com/Screwtapello/kakoune-repl-buffer
  kakoune-repl-buffer = buildKakounePluginFrom2Nix {
    pname = "kakoune-repl-buffer";
    version = "0-unstable-2026-06-17";
    src = fetchFromGitLab {
      owner = "Screwtapello";
      repo = "kakoune-repl-buffer";
      rev = "4fa3ec86c00946b92ffc92f742e4e45fc0ba4088";
      hash = "sha256-ICKV3kk9JLgDnsvPCa02NESAHf2eo6aYmRySS28xmcc=";
    };

    # repl-buffer-input is a Python script (#!/usr/bin/env python3); let
    # patchShebangs point it at a store Python instead of relying on PATH.
    buildInputs = [ pkgs.python3 ];
  };

  # Surround selections with pairs and tags
  # https://github.com/h-youhei/kakoune-surround
  kakoune-surround = buildKakounePluginFrom2Nix {
    pname = "kakoune-surround";
    version = "0-unstable-2018-09-17";
    src = fetchFromGitHub {
      owner = "h-youhei";
      repo = "kakoune-surround";
      rev = "efe74c6f434d1e30eff70d4b0d737f55bf6c5022";
      hash = "sha256-0PicMTkYRnhtrFAMWVgynE4HfoL9/EHZIu4rTSE+zSU=";
    };
  };

  # Extra text objects and previous/next block objects
  # https://github.com/Delapouite/kakoune-text-objects
  kakoune-text-objects = buildKakounePluginFrom2Nix {
    pname = "kakoune-text-objects";
    version = "0-unstable-2021-08-06";
    src = fetchFromGitHub {
      owner = "Delapouite";
      repo = "kakoune-text-objects";
      rev = "da9a268c3f239e40e0ca4665faa17f709563795b";
      hash = "sha256-kuef+hxz/QisHL1UL6XKMcPq+OAq09wUT8thDhqee8Q=";
    };
  };
}
