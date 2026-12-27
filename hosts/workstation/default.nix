{
  self,
  inputs,
  config,
  ...
}:
let
  userName = config.user.name;
in
{
  flake.nixosModules.workstation =
    { config, pkgs, lib, ... }:
    {
      imports = [
        self.nixosModules.workstation-hardware
        self.nixosModules.workstation-disk
        self.nixosModules.base
        self.nixosModules.vibe-desktop
        inputs.lanzaboote.nixosModules.lanzaboote
      ];

      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.efi.canTouchEfiVariables = false;
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };
      boot.kernelPackages = pkgs.linuxPackages_latest;

      networking.hostName = "workstation";
      networking.networkmanager.enable = true;

      time.timeZone = "Europe/Paris";
      time.hardwareClockInLocalTime = true;

      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings = {
        LC_ADDRESS = "fr_FR.UTF-8";
        LC_IDENTIFICATION = "fr_FR.UTF-8";
        LC_MEASUREMENT = "fr_FR.UTF-8";
        LC_MONETARY = "fr_FR.UTF-8";
        LC_NAME = "fr_FR.UTF-8";
        LC_NUMERIC = "fr_FR.UTF-8";
        LC_PAPER = "fr_FR.UTF-8";
        LC_TELEPHONE = "fr_FR.UTF-8";
        LC_TIME = "fr_FR.UTF-8";
      };

      services.displayManager.defaultSession = "niri";
      services.xserver.displayManager.lightdm.extraSeatDefaults = ''
        user-session = ${config.services.displayManager.defaultSession}
      '';
      services.xserver.enable = true;
      services.xserver.xkb = {
        layout = "us";
        variant = "intl";
      };
      services.xserver.videoDrivers = [ "nvidia" ];
      console.keyMap = "us-acentos";

      services.printing = {
        enable = true;
        # Auto-create queues for printers discovered via mDNS/DNS-SD.
        # Note: services.printing.browsed.enable defaults to
        # services.avahi.enable, so Avahi below also starts cups-browsed.
        browsedConf = ''
          BrowseDNSSDSubTypes _cups,_print
          BrowseRemoteProtocols all
          CreateIPPPrinterQueues all
        '';
      };

      # mDNS/Bonjour: discover network printers, resolve *.local names
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };

      services.pulseaudio.enable = false;
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      users.users.${userName} = {
        isNormalUser = true;
        description = userName;
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      # Passwordless sudo for wheel (this machine only)
      security.sudo.wheelNeedsPassword = false;

      programs.firefox.enable = true;
      programs.niri.enable = true;
      programs.solaar.enable = true;
      programs.steam = {
        enable = true;
        extraCompatPackages = with pkgs; [ proton-ge-bin ];
      };

      # NixOS's niri module already configures portals (gnome for screencast,
      # gtk for file choosers). We only add the wlr backend and route
      # Screenshot requests to it — xdg-desktop-portal-gnome cannot take
      # screenshots outside GNOME Shell.
      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
        config.niri."org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };

      environment.systemPackages = with pkgs; [
        neovim
        ghostty
        sbctl
      ];
      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      system.stateVersion = "25.05";

      hardware.graphics.enable = true;
      hardware.nvidia = {
        modesetting.enable = true;
        powerManagement.enable = false;
        powerManagement.finegrained = false;
        open = true;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.latest;
      };
      # Allow non-root users to use GPU performance counters (e.g. for profiling)
      boot.extraModprobeConfig = "options nvidia NVreg_RestrictProfilingToAdminUsers=0";
      hardware.bluetooth.enable = true;
      services.blueman.enable = true;

      fonts.packages = with pkgs; [ nerd-fonts.fira-code ];

      users.defaultUserShell = pkgs.zsh;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${userName}.imports = [ self.homeModules.workstation ];
      };
    };

  flake.nixosConfigurations.workstation = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      self.nixosModules.workstation
      inputs.home-manager.nixosModules.home-manager
    ];
  };
}
