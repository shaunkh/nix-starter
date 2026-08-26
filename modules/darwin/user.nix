{ config, lib, ... }:

let
  cfg = config.my.darwinUser;
in
{
  options.my.darwinUser = {
    name = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Darwin account name managed by nix-darwin and Home Manager.";
    };

    home = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Darwin home directory for the managed user.";
    };

    gitSigningKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "GPG key ID used for Git commit signing. Null disables signing.";
    };
  };

  config = lib.mkIf (cfg.name != null) (
    let
      homeDirectory = if cfg.home != null then cfg.home else "/Users/${cfg.name}";
    in
    {
      users.users.${cfg.name}.home = homeDirectory;

      home-manager.users.${cfg.name} = {
        imports = [ ../../users/darwin/home.nix ];
        home.homeDirectory = homeDirectory;
        programs.git.signing = lib.mkIf (cfg.gitSigningKey != null) {
          key = cfg.gitSigningKey;
          signByDefault = true;
          format = "openpgp";
          signer = "gpg";
        };
      };
    }
  );
}
