{ ... }:
{
  flake.homeModules.nh =
    {
      config,
      lib,
      ...
    }:
    {
      programs.nh = {
        enable = lib.mkDefault true;
        flake = lib.mkDefault "${config.home.homeDirectory}/.config/dotfiles";
      };
    };
}
