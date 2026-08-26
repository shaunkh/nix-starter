{ ... }:
{
  imports = [
    ../../modules/home/programs/taskwarrior.nix

    ./packages.nix
    ./programs/gh.nix
    ./programs/ghostty.nix
    ./programs/git.nix
  ];

  home.stateVersion = "24.11";

  my.programs = {
    taskwarrior.enable = true;
  };
}
