{ ... }:

{
  nixpkgs.config.allowUnfree = true;

  # Determinate Nix owns /etc/nix/nix.conf (nix.enable = false below), so
  # nix-darwin's `nix.settings.*` are silent no-ops here. Extra caches must go
  # in nix.custom.conf, which Determinate's nix.conf pulls in via
  # `!include nix.custom.conf`. Determinate already provides cache.nixos.org and
  # cache.flakehub.com by default.
  #
  # NOT running Determinate Nix? See README - delete `nix.enable = false` and
  # move these settings to `nix.settings.*` instead, or they do nothing.
  environment.etc."nix/nix.custom.conf".text = ''
    extra-substituters = https://nix-community.cachix.org
    extra-trusted-public-keys = nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=
    auto-optimise-store = true
  '';

  # For determinate nix
  nix.enable = false;

  # Intel Mac? Set this to "x86_64-darwin" AND pin the nixpkgs input to the
  # 26.05 darwin branch in flake.nix - nixpkgs 26.11 (nixos-unstable) has
  # dropped x86_64-darwin support entirely. See README.
  nixpkgs.hostPlatform = "aarch64-darwin";
}
