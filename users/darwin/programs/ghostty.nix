{ ... }:

{
  programs.ghostty = {
    enable = true;
    # Ghostty is treated as an externally installed macOS app; Home Manager owns its config.
    package = null;
    settings = {
      theme = "carbonfox";
      font-size = 18;
      # Using a shell installed via nix (fish, nushell, ...)? Point Ghostty at it:
      #   command = "/etc/profiles/per-user/YOUR_USERNAME/bin/nu";
      font-family = "JetBrainsMonoNL NFM Regular";
      window-decoration = true;
      window-theme = "dark";
      window-save-state = "always";
      window-width = 1920;
      window-height = 1080;
      window-padding-x = 10;
      window-padding-y = 10;
      mouse-hide-while-typing = true;
      copy-on-select = true;
      keybind = "cmd+k=ignore";
    };
  };
}
