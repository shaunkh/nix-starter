{ ... }:

{
  # Must match `scutil --get LocalHostName`, and this directory's name must match
  # the attribute you pass to `darwin-rebuild switch --flake .#<name>`.
  networking.hostName = "example-mac";

  my.darwinUser = {
    name = "CHANGE_ME"; # output of `whoami`

    # Optional. Omit to leave commit signing off.
    # gitSigningKey = "YOUR_GPG_KEY_ID";
  };

  # Optional extras, imported per host. Delete if you don't want them.
  home-manager.users.CHANGE_ME.imports = [
    ../../modules/home/programs/claude-skills.nix
  ];
}
