{ self, ... }:
{
  flake.homeModules."wsl" =
{...}: {
  home.stateVersion = "24.05";
  programs.home-manager.enable = true;

  imports = [
    self.homeModules.base
  ];
}
;
}
