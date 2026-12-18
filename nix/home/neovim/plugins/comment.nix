{ ... }:
{
  flake.homeModules.neovim-comment = {
    programs.nixvim.plugins.comment.enable = true;
  };
}
