{
  config,
  pkgs,
  pwndbg,
  system,
  xwayland-satellite,
  claude-code,
  llm-agents,
  ...
}: {
  environment.systemPackages = with pkgs; [
    aria2
    pciutils
    pstree
    netcat-openbsd
    sqlite
    claude-code.packages.${system}.default
    mold
    btop
    ripgrep
    llama-cpp-vulkan
    llm-agents.packages.${system}.ori
    flyctl
    entr
    distrobox
    usbutils
    killall
    borgbackup
    tmux
    libnotify
    man-pages
    man-pages-posix
  ];

  documentation.dev.enable = true;
  documentation.man.generateCaches = true;

  services.udisks2.enable = true;

  systemd.services.update = {
    serviceConfig = {
      Type = "oneshot";
      User = "josh";
      ExecStart = "/home/josh/dotfiles/update.sh";
    };
  };

  systemd.timers.update = {
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };
  };

  programs.fuse.enable = true;
  programs.fuse.userAllowOther = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.efi.canTouchEfiVariables = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  security.sudo.wheelNeedsPassword = false;

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  services.tailscale.enable = true;
  programs.zsh = {
    enable = true;
    enableCompletion = false;
  };
  users.defaultUserShell = pkgs.zsh;
  virtualisation.podman.enable = true;
  virtualisation.docker.enable = true;

  networking.networkmanager.enable = true;
  networking.networkmanager.packages = with pkgs; [networkmanager-openvpn];

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "caps:escape";
  };

  users.users."josh" = {
    isNormalUser = true;
    description = "josh";
    extraGroups = ["networkmanager" "wheel" "docker"];
  };

  environment.sessionVariables = {
    PATH = ["/usr/local/bin"];
    _JAVA_AWT_WM_NONREPARENTING = 1;
    _JAVA_OPTIONS = "-Dsun.java2d.uiScale=2";
  };

  services.openssh.enable = true;
  services.openssh.passwordAuthentication = false;
  services.upower.enable = true;

  networking.firewall.allowedTCPPorts = [22];

  boot.kernel.sysctl = {
    "net.ipv6.conf.all.forwarding" = 1;
  };
}
