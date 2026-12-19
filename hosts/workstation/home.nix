{ self, ... }:
{
  flake.homeModules.workstation = {
    home.stateVersion = "24.05";
    programs.home-manager.enable = true;

    imports = [
      self.homeModules.base
      self.homeModules.niri
    ];

    music.enable = true;
    chat.enable = true;
    rex.server.enable = true;
  };
}
