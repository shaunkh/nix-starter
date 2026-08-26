{ inputs, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      nodejs_22 = prev.nodejs_22.overrideAttrs (old: {
        doCheck = false;
      });
      nodejs-slim_22 = prev.nodejs-slim_22.overrideAttrs (old: {
        doCheck = false;
      });
      direnv = prev.direnv.overrideAttrs (old: {
        doCheck = false;
      });
      starship = prev.starship.overrideAttrs (_old: {
        # notify-rust / mac-notification-sys crashes the darwin linker; the
        # `notify` cargo feature is unused for a shell prompt. Build default
        # features minus notify. See starship Cargo.toml note.
        cargoBuildNoDefaultFeatures = true;
        cargoBuildFeatures = [ "battery" ];
        doCheck = false; # tests would re-pull the notify feature; matches repo pattern
      });
    })
    inputs.claude-code.overlays.default
    (final: prev: {
      codex = inputs.codex-cli-nix.packages.${prev.stdenv.hostPlatform.system}.default;
    })
  ];
}
