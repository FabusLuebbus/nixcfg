{
  pkgs,
  username,
  inputs,
  ...
}: {
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        system = prev.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    })
  ];

  # ---------------------------------------------------------------- nix itself
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    auto-optimise-store = true;
    substituters = [
      "https://cache.nixos.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
  };

  # The store grows fast. Set this on day one, not after you fill a disk.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nixpkgs.config.allowUnfree = true;

  # ------------------------------------------------------------ locale / time
  time.timeZone = "Europe/Berlin";

  # English interface, German formats for dates/paper/units.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TIME = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
  };

  console.keyMap = "de";

  # ------------------------------------------------------------------- users
  users.users.${username} = {
    isNormalUser = true;
    description = "";
    extraGroups = [
      "wheel" # sudo
      "networkmanager"
      "docker"
      "video"
      "audio"
    ];
    shell = pkgs.zsh;
  };

  # Required for zsh to work as a login shell — home-manager alone is not
  # enough, the shell must also be registered system-wide.
  programs.zsh.enable = true;

  # ---------------------------------------------------------------- networking
  networking.networkmanager.enable = true;
  # The NetworkManager plugin must be visible to the system service, not just
  # the user profile — home-manager's home.packages doesn't reach it.
  networking.networkmanager.plugins = [pkgs.networkmanager-openvpn];
  networking.firewall.enable = true;

  # ------------------------------------------------------------------ packages
  # Keep this list minimal. Almost everything belongs in home/ instead.
  # Rule of thumb: system packages are things needed to REPAIR a broken system.
  environment.systemPackages = with pkgs; [
    git
    neovim
    wget
    curl
    pciutils
    usbutils
  ];

  # --------------------------------------------------------------------- fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # ------------------------------------------------------------------- misc QoL
  services.fwupd.enable = true; # firmware updates
  hardware.enableRedistributableFirmware = true;
  # Makes /bin and /usr/bin resolve common tools, so scripts with
  # #!/bin/bash or #!/usr/bin/env shebangs run unmodified.
  services.envfs.enable = true;

  # Uncomment if you want to SSH *into* this machine.
  # services.openssh = {
  #   enable = true;
  #   settings.PasswordAuthentication = false;
  # };
}
