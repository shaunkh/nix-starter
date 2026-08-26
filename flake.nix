{
  description = "nix-darwin starter flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      # The `follows` keyword in inputs is used for inheritance.
      # Here, `inputs.nixpkgs` of home-manager is kept consistent with
      # the `inputs.nixpkgs` of the current flake,
      # to avoid problems caused by different versions of nixpkgs.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nix-darwin,
      ...
    }:
    let
      inherit (builtins) pathExists readDir;
      inherit (nixpkgs.lib)
        attrNames
        filterAttrs
        listToAttrs
        nameValuePair
        ;

      nixpkgsLib = nixpkgs.lib.extend (_: _: nix-darwin.lib);
      lib = nixpkgsLib.extend (import ./lib inputs);

      # Every hosts/<name>/default.nix becomes darwinConfigurations.<name>.
      # Adding a machine means adding a directory - nothing here changes.
      hostDirs = filterAttrs (
        name: type: type == "directory" && pathExists (./hosts + "/${name}/default.nix")
      ) (readDir ./hosts);

      hostEntries = map (name: nameValuePair name (import (./hosts + "/${name}") lib)) (
        attrNames hostDirs
      );

      darwinConfigurations = listToAttrs hostEntries;

      hostConfigs = listToAttrs (map ({ name, value }: nameValuePair name value.config) hostEntries);
    in
    hostConfigs
    // {
      inherit
        darwinConfigurations
        inputs
        lib
        ;
    };
}
