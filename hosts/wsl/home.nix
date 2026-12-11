{ self, ... }:
{
  flake.homeModules."wsl" = { ... }: {
    home.stateVersion = "24.05";
    programs.home-manager.enable = true;

    rex.server.enable = true;

    services.rex.tailscale = {
      enable = true;
      hostname = "rex-wsl-server";
    };

    programs.ssh.matchBlocks = {
      "github.com" = {
        user = "git";
        identityFile = "~/.ssh/id_ed25519";
      };
    };

    # Key used by the Windows Rex client to reach this host's rex server over SSH.
    home.file.".ssh/authorized_keys" = {
      text = ''
        ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC6UE7sOYss9q0WRU87yf0OctmN8j6OOgN/yxIpnCGom rex-wsl
      '';
    };

    imports = [
      self.homeModules.base
    ];
  };
}
