{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # vcs tooling used by Git config
    jujutsu
    mergiraf
    difftastic
    lazygit

    # multiplexer
    zellij

    # cli tools
    ripgrep
    fzf
    fd
    gnupg
    taskwarrior-tui

    # shell
    starship
    carapace

    # text editor
    neovim
    helix

    # devshell
    direnv
    devenv

    # js
    nodejs_22
    pnpm
    deno

    # ai
    pkgs.claude-code
    pkgs.codex

    # languages
    lua

    # lsp
    nixfmt
  ];
}
