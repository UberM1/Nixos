{...}: {
  imports = [
    # Cross-platform features
    ../../features/stylix.nix
    ../../features/zsh.nix
    ../../features/nvim
    ../../features/kitty.nix
    ../../features/shell-tools.nix
    ../../features/apps.nix
    ../../features/git.nix
    ../../features/cli-packages.nix
    ../../features/work-pkgs.nix
    ../../features/twg.nix
    ../../features/claude.nix
    ../../features/orca-slicer.nix

    # NixOS-only home features
    ../../features-nixos/home/apps.nix
    ../../features-nixos/home/ssh.nix
    ../../features-nixos/home/stylix.nix
    ../../features-nixos/home/kitty.nix
    ../../features-nixos/home/hypr
    ../../features-nixos/home/gaming.nix
    ../../features-nixos/home/hacking.nix
    ../../features-nixos/home/reversing.nix
    ../../features-nixos/home/work-pkgs.nix
    ../../features-nixos/home/rofi.nix
    ../../features-nixos/home/gtk.nix
    ../../features-nixos/home/dolphin.nix
    ../../features-nixos/home/lutris.nix
    ../../features-nixos/home/scripts.nix
    ../../features-nixos/home/bars/noctalia.nix
  ];

  claude.skillsRepoPath = "/home/ubr/nixos_conf/skills";

  home.username = "ubr";
  home.homeDirectory = "/home/ubr";
  home.stateVersion = "26.05";

  home.packages = [];
  home.file = {};
  home.sessionVariables = {};

  programs.home-manager.enable = true;
}
