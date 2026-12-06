{ self, inputs, ... }:
{
  flake.homeModules."neovim-helm" =
{
  programs.nixvim = {
    plugins.helm.enable = true;
  };
}
;
}
