{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ../../features-nixos/system/appgate.nix
    ../../features-nixos/system/desktop-utils.nix
    ../../features-nixos/system/privileged.nix
    ../../features-nixos/system/dolphin.nix
    ../../features-nixos/system/hyprland.nix
    ../../features-nixos/system/nvidia.nix
    ../../features-nixos/system/ssh.nix
  ];

  boot = {
    # Bootloader
    loader.timeout = 1;
    loader.grub.enable = true;
    loader.grub.device = "/dev/nvme0n1";
    loader.grub.useOSProber = false;
    loader.grub.configurationLimit = 5;
    loader.efi.canTouchEfiVariables = true;

    # DDC/CI for monitor brightness control
    kernelModules = ["i2c-dev"];
    initrd.kernelModules = ["nvme"];
    kernelParams = ["quiet" "loglevel=3"];
    blacklistedKernelModules = ["algif_aead"];
  };
  hardware.i2c.enable = true;

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    nameservers = ["1.1.1.1"];

    firewall.interfaces.enp3s0 = {
      allowedTCPPortRanges = [
        {
          from = 32768;
          to = 60999;
        }
      ];
      allowedTCPPorts = [25565];
      allowedUDPPorts = [4445];
    };
  };

  # Timezone
  time.timeZone = "America/Argentina/Buenos_Aires";

  # Locale
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_AR.UTF-8";
    LC_IDENTIFICATION = "es_AR.UTF-8";
    LC_MEASUREMENT = "es_AR.UTF-8";
    LC_MONETARY = "es_AR.UTF-8";
    LC_NAME = "es_AR.UTF-8";
    LC_NUMERIC = "es_AR.UTF-8";
    LC_PAPER = "es_AR.UTF-8";
    LC_TELEPHONE = "es_AR.UTF-8";
    LC_TIME = "es_AR.UTF-8";
  };

  # Keymap
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.blueman.enable = true;

  # Storage nvme optimization
  services.fstrim.enable = true;

  # Zram swap
  zramSwap.enable = true;

  # User
  users.users.ubr = {
    isNormalUser = true;
    description = "ubr";
    extraGroups = ["video" "audio" "disk" "storage" "networkmanager" "wheel" "i2c"];
    shell = pkgs.zsh;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    vim
    git
    ddcutil
    foot
    glfw
    glib
    gobject-introspection
    gsettings-desktop-schemas
    shared-mime-info
  ];

  # Display manager
  services.displayManager.ly.enable = true;
  systemd.services.home-manager-ubr.before = lib.mkForce [];

  # XDG
  xdg = {
    portal.enable = true;
    portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];
    portal.config.common = {
      default = ["hyprland" "gtk"];
      "org.freedesktop.impl.portal.ScreenCast" = ["hyprland"];
      "org.freedesktop.impl.portal.Screenshot" = ["hyprland"];
    };
    mime.enable = true;
    menus.enable = true;
  };

  # Services
  services.udisks2.enable = true;
  services.upower.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
    extraConfig.pipewire."91-virtual-sink" = {
      "context.objects" = [
        {
          factory = "adapter";
          args = {
            "factory.name" = "support.null-audio-sink";
            "node.name" = "VirtualSink";
            "node.description" = "Virtual Sink (Discord share)";
            "media.class" = "Audio/Sink";
            "audio.position" = "FL,FR";
            "monitor.channel-volumes" = true;
            "monitor.passthrough" = true;
          };
        }
      ];
    };
  };

  programs.zsh.enable = true;
  services.udev.packages = [pkgs.qFlipper];

  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
    KITTY_ENABLE_WAYLAND = "1";
    QT_QPA_PLATFORM = "wayland";
    GDK_BACKEND = "wayland";
    GI_TYPELIB_PATH = "${pkgs.glib.out}/lib/girepository-1.0:${pkgs.gobject-introspection}/lib/girepository-1.0";
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  system.stateVersion = "26.05";

  nix = {
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };

    settings = {
      experimental-features = ["nix-command" "flakes"];
      warn-dirty = false;
      auto-optimise-store = true;
    };
  };

  nixpkgs.config.allowUnfree = true;
}
