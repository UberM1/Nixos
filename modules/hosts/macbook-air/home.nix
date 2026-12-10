{
  lib,
  pkgs,
  ...
}: {
  imports = [
    # Cross-platform features (shared with NixOS)
    ../../features/stylix.nix
    ../../features/zsh.nix
    ../../features/nvim
    ../../features/kitty.nix
    ../../features/shell-tools.nix
    ../../features/apps.nix
    ../../features/claude.nix
    ../../features/git.nix
    ../../features/cli-packages.nix
    ../../features/work-pkgs.nix
    ../../features/twg.nix
    ../../features/orca-slicer.nix

    # Darwin-only home features
    ../../features-darwin/home/aerospace.nix
    ../../features-darwin/home/sketchybar.nix
    ../../features-darwin/home/cli-packages.nix
    ../../features-darwin/home/ruby.nix
    ../../features-darwin/home/games.nix
    ../../features-darwin/home/spotlight-apps.nix
  ];

  claude.skillsRepoPath = "/Users/matiasuberti/Nixos/skills";

  home.username = lib.mkForce "matiasuberti";
  home.homeDirectory = lib.mkForce "/Users/matiasuberti";
  home.stateVersion = "25.05";

  programs.home-manager.enable = true;

  home.activation.installGitAccount = lib.hm.dag.entryAfter ["writeBoundary"] ''
    mkdir -p "$HOME/.local/bin"
    if [ ! -d "$HOME/.npm/node_modules/git-account" ]; then
      ${pkgs.nodejs}/bin/npm install --prefix "$HOME/.npm" git-account
    fi
    ln -sf "$HOME/.npm/node_modules/.bin/git-account" "$HOME/.local/bin/git-account"
  '';

  home.sessionPath = ["$HOME/.local/bin"];
}
