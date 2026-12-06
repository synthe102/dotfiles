{
  self,
  inputs,
  ...
}:
let
  user = {
    name = "synthe102";
  };
in
{
  flake.nixosConfigurations.krangle = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs user; };
    modules = [
      (
        {
          user,
          inputs,
          config,
          pkgs,
          ...
        }: {
          imports = [
            self.nixosModules."krangle-hardware"
            self.nixosModules.base
          ];

          boot.loader.systemd-boot.enable = true;
          boot.loader.efi.canTouchEfiVariables = true;

          boot.kernelPackages = pkgs.linuxPackages_latest;

          networking.hostName = "krangle";
          networking.networkmanager.enable = true;

          time.timeZone = "Europe/Paris";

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

          services.xserver.enable = true;

          services.xserver.xkb = {
            layout = "us";
            variant = "intl";
          };

          console.keyMap = "us-acentos";

          services.printing.enable = true;

          services.pulseaudio.enable = false;
          security.rtkit.enable = true;
          services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
          };

          users.users.synthe102 = {
            isNormalUser = true;
            description = "synthe102";
            extraGroups = [
              "networkmanager"
              "wheel"
            ];
          };

          programs.firefox.enable = true;

          environment.systemPackages = with pkgs; [
            neovim
            ghostty
          ];

          system.stateVersion = "25.05";

          hardware.graphics = {
            enable = true;
          };

          services.xserver.videoDrivers = ["nvidia"];

          hardware.nvidia = {
            modesetting.enable = true;

            powerManagement.enable = false;

            powerManagement.finegrained = false;

            open = true;

            nvidiaSettings = true;

            package = config.boot.kernelPackages.nvidiaPackages.latest;
          };

          nixpkgs.config.allowUnfree = true;
          environment.sessionVariables.NIXOS_OZONE_WL = "1";

          hardware.bluetooth.enable = true;
          time.hardwareClockInLocalTime = true;

          fonts.packages = with pkgs; [nerd-fonts.fira-code];

          users.defaultUserShell = pkgs.zsh;
          programs.hyprland.enable = true;

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.${user.name}.imports = [ self.homeModules.krangle ];
            extraSpecialArgs = {inherit user inputs;};
          };
        }
      )
      inputs.home-manager.nixosModules.home-manager

    ];
  };
}
