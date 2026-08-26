{ lib, pkgs, ... }:

let
  # Pinned skill repo. To update: bump rev to the new commit and refresh the
  # hash with `nix flake prefetch github:JuliusBrussee/caveman/<rev>`.
  caveman = pkgs.fetchFromGitHub {
    owner = "JuliusBrussee";
    repo = "caveman";
    rev = "655b7d9c5431f822264b7732e9901c5578ac84cf";
    hash = "sha256-BydREt/vai3j7kO5+e1OxsjXf6Vy+jSY1yA/yyxjHbI=";
  };

  skills = [
    "caveman"
    "caveman-commit"
    "caveman-compress"
    "caveman-help"
    "caveman-review"
    "caveman-stats"
    "cavecrew"
  ];
in
{
  home.file = lib.listToAttrs (
    map (
      name:
      lib.nameValuePair ".claude/skills/${name}" {
        source = "${caveman}/skills/${name}";
      }
    ) skills
  );
}
