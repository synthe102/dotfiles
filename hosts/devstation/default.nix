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
  flake.nixosModules.devstation =
    { config, pkgs, lib, ... }:
    {
      imports = [
        self.nixosModules.devstation-hardware
        self.nixosModules.devstation-disk
        self.nixosModules.base
        self.nixosModules.linux
      ];

      networking.hostName = "devstation";

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # Headless server: systemd-networkd with DHCP on all interfaces.
      # Primary uplink is the Broadcom 10GbE (enp36s0f1np1).
      networking.useNetworkd = true;
      networking.useDHCP = false;
      systemd.network.enable = true;
      systemd.network.networks = {
        "10-lan" = {
          matchConfig.Name = "en*";
          networkConfig.DHCP = "yes";
          dhcpV4Config.RouteMetric = 100;
        };
      };

      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };

      time.timeZone = "Europe/Paris";
      time.hardwareClockInLocalTime = true;

      i18n.defaultLocale = "en_US.UTF-8";
      console.keyMap = "us-acentos";

      users.users.${userName} = {
        isNormalUser = true;
        description = userName;
        extraGroups = [ "wheel" ];
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPpImAuOJLlSWirZ4ZZVny3rycrioOJedfEx8I2BRRRD leonard@suslian.engineer"
        ];
      };

      security.sudo.wheelNeedsPassword = false;

      # NVIDIA driver for CUDA/compute on the RTX 3080 (headless — no X11).
      hardware.graphics.enable = true;
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.nvidia = {
        modesetting.enable = true;
        open = true;
        package = config.boot.kernelPackages.nvidiaPackages.latest;
      };
      hardware.nvidia-container-toolkit.enable = true;

      environment.systemPackages = with pkgs; [
        neovim
        git
        curl
        wget
        htop
        tmux
        talosctl
        ghostty.terminfo # xterm-ghostty terminfo for SSH from ghostty
      ];

      users.defaultUserShell = pkgs.zsh;

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.${userName}.imports = [ self.homeModules.devstation ];
      };

      system.stateVersion = "25.05";
    };

  flake.nixosConfigurations.devstation = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      self.nixosModules.devstation
      inputs.home-manager.nixosModules.home-manager
    ];
  };
}
