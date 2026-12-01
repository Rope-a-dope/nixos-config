{ inputs, pkgs, ... }:

let
  voxtypePackages = inputs.voxtype.packages.${pkgs.stdenv.hostPlatform.system};

  # nixpkgs 26.11's Rust setup hook makes onig_sys and libsqlite3-sys link the
  # system Oniguruma and SQLite instead of their bundled copies, but voxtype's
  # flake (v1.2.1, and v1.3.2 too) doesn't list them as build inputs, so the
  # build fails. Remove this once upstream adds them.
  voxtypeUnwrapped = voxtypePackages.voxtype-onnx-unwrapped.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [
      pkgs.oniguruma
      pkgs.sqlite
    ];
  });

  # The flake's `onnx` package is a wrapper (ONNX Runtime paths) around the
  # unwrapped build; point it at the fixed one.
  voxtype = voxtypePackages.onnx.overrideAttrs { paths = [ voxtypeUnwrapped ]; };
in
{
  programs.voxtype = {
    enable = true;
    package = voxtype;

    model.name = "base.en";

    service.enable = true;

    settings = {
      hotkey.enabled = false;

      whisper.language = "en";

      output = {
        mode = "type";
        fallback_to_clipboard = true;
      };
    };
  };
}
