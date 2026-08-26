{
  # User-facing Darwin packages live in users/darwin/packages.nix.
  # Keep this module for machine-level environment settings.
  environment.variables = {
    EDITOR = "nvim";
  };
}
