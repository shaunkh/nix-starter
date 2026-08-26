{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.programs.taskwarrior;
in
{
  options.my.programs.taskwarrior = {
    enable = lib.mkEnableOption "shared Taskwarrior configuration";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.taskwarrior3;
      description = "Taskwarrior package for Home Manager to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.taskwarrior = {
      enable = true;
      inherit (cfg) package;
      config = {
        weekstart = "monday";
        default.command = "next";
      };
    };
  };
}
