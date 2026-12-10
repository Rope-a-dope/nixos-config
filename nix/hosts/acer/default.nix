{ inputs, ... }:

{
  flake.nixosConfigurations.acer = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };

    modules = [
      inputs.self.nixosModules.desktop
      ./_hardware-configuration.nix
      ./_hardware.nix

      (
        { pkgs, ... }:
        let
          # Upstream copies its bundled Python project out of the read-only
          # Nix store into ~/.config/VoiceStudio/runtime/project with fs.cp,
          # which keeps the store's read-only modes, so `uv sync` then fails
          # with EACCES on uv.lock. Make each staged copy user-writable.
          # Also expose the NVIDIA driver so the CUDA build of PyTorch works.
          # Drop each workaround once its upstream issue is fixed:
          #   https://github.com/debpalash/VoiceStudio/issues/4764 (EACCES)
          #   https://github.com/debpalash/VoiceStudio/issues/4765 (libcuda)
          voicestudio = inputs.voicestudio.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
            installPhase = old.installPhase + ''
              main="$out/libexec/electron/resources/app/out/main/index.js"
              chmod u+w "$(dirname "$main")" "$main"
              ${pkgs.perl}/bin/perl -0pi -e \
                's#fs:([\w\$]+)=\{cp:([\w\$]+),rm:([\w\$]+)\}#fs:$1={cp:async(__s,__d,__o)=>{await $2(__s,__d,__o);(await import("node:child_process")).execFileSync("${pkgs.coreutils}/bin/chmod",["-R","u+w",__d])},rm:$3}# or die "VoiceStudio: staging copy not found\n"' \
                "$main"
              grep -qF 'u+w",__d' "$main"
              chmod a-w "$(dirname "$main")" "$main"

              # PyTorch's CUDA build dlopens libcuda.so.1, which NixOS keeps in
              # /run/opengl-driver/lib; without it the app falls back to CPU.
              wrapProgramShell "$out/bin/voicestudio" \
                --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
            '';
          });
        in
        {
          networking.hostName = "acer";

          my.sshFrom = [ "lenovo" ];

          # YouTube video production: screen recording, editing, media
          # conversion, graphics, and VoiceStudio for voice (TTS/dictation).
          programs.obs-studio.enable = true;
          environment.systemPackages = [
            pkgs.kdePackages.kdenlive
            pkgs.ffmpeg
            pkgs.inkscape
            voicestudio
          ];

          # VoiceStudio's first run installs uv's generic-Linux CPython and
          # PyTorch wheels into ~/.config/VoiceStudio, which need a standard
          # ELF loader (upstream docs/install/nix.md).
          programs.nix-ld.enable = true;

          # Syncthing keeps its data on the second disk.
          services.syncthing.guiAddress = "127.0.0.1:8385";
          systemd.services.syncthing = {
            requires = [ "mnt-smallv.mount" ];
            after = [ "mnt-smallv.mount" ];
          };

          # Set this to the release used for the initial Acer installation.
          system.stateVersion = "26.05";
        }
      )
    ];
  };
}
