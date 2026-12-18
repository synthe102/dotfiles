{ self, ... }:
{
  flake.homeModules.base =
    { lib, ... }:
    {
      imports = [
        self.homeModules.shell
        self.homeModules.neovim
        self.homeModules.dev
        self.homeModules.hyprland
        self.homeModules.apps
        self.homeModules.rex
        self.homeModules.nh
      ];

      shell.enable = lib.mkDefault true;
      neovim.enable = lib.mkDefault true;
      dev.enable = lib.mkDefault true;
      hyprland.enable = lib.mkDefault false;
      chat.enable = lib.mkDefault false;
      music.enable = lib.mkDefault false;
      rex = {
        enable = lib.mkDefault true;
        server.enable = lib.mkDefault false;
      };
    };
}
