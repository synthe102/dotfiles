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
  flake.nixosConfigurations.nixos = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs user; };
    modules = [
      (
        {
          user,
          pkgs,
          inputs,
          ...
        }: {
          imports = [
            self.nixosModules.base
            self.nixosModules.linux
          ];

          users.defaultUserShell = pkgs.zsh;

          # sshd so the Windows Rex client can reach the rex server in WSL
          # via ssh:// (WSL2 localhost forwarding exposes it on Windows localhost).
          services.openssh = {
            enable = true;
            settings.StrictModes = false; # home-manager symlinks authorized_keys into /nix/store (group-writable)
          };

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.${user.name}.imports = [ self.homeModules.wsl ];
            extraSpecialArgs = {inherit user inputs;};
          };

          services.xserver.videoDrivers = ["nvidia"];
          hardware.nvidia.open = true;

          # GPU passthrough into containers: `docker run --device nvidia.com/gpu=all`.
          # The module auto-enables CDI in the Docker daemon (Docker >= 25) and writes a
          # CDI spec to /run/cdi at boot. WSL specifics:
          #  - driver libs come from Windows under /usr/lib/wsl, so use WSL discovery and
          #    skip the assertion that a NixOS-provided Nvidia driver is installed;
          #  - disable-hooks = [] keeps the create-symlinks hook, which WSL needs or NVML
          #    fails inside containers with "Failed to initialize NVML: Unknown Error".
          hardware.nvidia-container-toolkit = {
            enable = true;
            discovery-mode = "wsl";
            suppressNvidiaDriverAssertion = true;
            disable-hooks = [];
            # On WSL nvidia-smi is wired in by the create-symlinks hook above; leaving
            # mount-nvidia-executables on as well makes both fight over /usr/bin/nvidia-smi
            # ("device or resource busy"), so disable the bind-mount path.
            mount-nvidia-executables = false;
            # Don't mount the NixOS nvidia-x11 driver into /usr/local/nvidia/lib. The
            # CUDA images add that dir to their ldcache, so its libnvidia-ml (the NixOS
            # driver version) shadows the Windows/WSL one and NVML fails to init. With
            # this off, only the WSL libs (which match the Windows driver) are loaded.
            mount-nvidia-docker-1-directories = false;
          };

          environment.sessionVariables = {
            CUDA_PATH = "${pkgs.cudatoolkit}";
            EXTRA_LDFLAGS = "-L/lib -L${pkgs.linuxPackages.nvidia_x11}/lib";
            EXTRA_CCFLAGS = "-I/usr/include";
            LD_LIBRARY_PATH = [
              "/usr/lib/wsl/lib"
              "${pkgs.linuxPackages.nvidia_x11}/lib"
              "${pkgs.ncurses5}/lib"
            ];
            MESA_D3D12_DEFAULT_ADAPTER_NAME = "Nvidia";
          };

          services.envfs.enable = false;

          wsl = {
            enable = true;
            defaultUser = "synthe102";
            useWindowsDriver = true;
          };

          wsl.wslConf = {
            automount = {
              enabled = true;
              mountFsTab = true;
            };
          };

          system.stateVersion = "24.05";
        }
      )
      inputs.nixos-wsl.nixosModules.default
      inputs.home-manager.nixosModules.home-manager
    ];
  };
}
