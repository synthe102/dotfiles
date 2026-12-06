{ self, inputs, ... }:
{
  flake.homeModules."neovim-theme" =
{
  programs.nixvim = {
    colorschemes.catppuccin.enable = true;
  };
}
;
}
