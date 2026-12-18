{ self, ... }:
{
  flake.homeModules.krangle = {
    home.stateVersion = "24.05";
    programs.home-manager.enable = true;

    imports = [
      self.homeModules.base
    ];

    hyprland.enable = true;
    music.enable = true;
    chat.enable = true;
    rex.server.enable = true;
  };
}
