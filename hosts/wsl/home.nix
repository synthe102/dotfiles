{ self, ... }:
{
  flake.homeModules."wsl" =
{...}: {
  home.stateVersion = "24.05";
  programs.home-manager.enable = true;

  rex.server.enable = true;

  # Formerly a hand-written ~/.ssh/config, now managed by home-manager.
  programs.ssh.matchBlocks = {
    "github.com" = {
      user = "git";
      identityFile = "~/.ssh/id_ed25519";
    };
    "open-nitro-ubuntu" = {
      hostname = "10.30.1.10";
      user = "ubuntu";
      userKnownHostsFile = "/home/synthe102/.cache/open-nitro/baremetal-poc/known-hosts";
      proxyCommand = "ssh -o BatchMode=yes -o ConnectTimeout=10 ubuntu@192.168.16.174 sudo -n ip netns exec on-metal-diag nc %h %p";
      extraOptions.ConnectTimeout = "15";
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
}
;
}
