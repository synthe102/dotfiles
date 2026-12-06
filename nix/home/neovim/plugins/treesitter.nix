{ self, inputs, ... }:
{
  flake.homeModules."neovim-treesitter" =
{
  programs.nixvim.plugins = {
    treesitter = {
      enable = true;

      nixvimInjections = true;

      settings = {
        highlight.enable = true;
        indent.enable = true;
      };
    };
  };
}
;
}
