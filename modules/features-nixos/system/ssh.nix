let
  lan = "192.168.100.0/24";
  macbook = "3a:d2:94:ee:d7:d6";
in {
  services.openssh = {
    enable = true;
    # Opened below for the macbook's MAC on enp3s0 only; wt0 (netbird) stays closed.
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = ["ubr@${lan}"];
      KexAlgorithms = ["mlkem768x25519-sha256" "sntrup761x25519-sha512" "sntrup761x25519-sha512@openssh.com"];
    };
  };

  # nixos-fw is flushed on every firewall reload, so no extraStopCommands needed.
  networking.firewall.extraCommands = ''
    ip46tables -A nixos-fw -i enp3s0 -p tcp --dport 22 -m mac --mac-source ${macbook} -j nixos-fw-accept
  '';

  users.users.ubr.openssh.authorizedKeys.keys = [
    ''from="${lan}" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHkrmGpF8ESDvr08C4D3pF3PD4Reus/isNetm6+WmLwv mac''
  ];
}
