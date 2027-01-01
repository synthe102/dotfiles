{ self, ... }:
{
  flake.homeModules.devstation = {
    home.stateVersion = "25.05";
    programs.home-manager.enable = true;

    imports = [
      self.homeModules.base
    ];

    # Headless dev box: no chat, no music, no niri.
    chat.enable = false;
    music.enable = false;
  };
}
