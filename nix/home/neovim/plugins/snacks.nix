{ self, inputs, ... }:
{
  flake.homeModules."neovim-snacks" =
{
  programs.nixvim = {
    plugins.snacks = {
      enable = true;
      settings = {
        indent.enabled = true;
        bufdelete.enabled = true;
      };
    };
  };
}
;
}
