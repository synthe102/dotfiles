{ self, inputs, ... }:
{
  flake.homeModules."neovim-plugins" =
{ ... }:
{
  imports = [
    self.homeModules."neovim-md"
    self.homeModules."neovim-codecompanion"
    self.homeModules."neovim-neo-tree"
    self.homeModules."neovim-bar"
    self.homeModules."neovim-lualine"
    self.homeModules."neovim-treesitter"
    self.homeModules."neovim-lsp"
    self.homeModules."neovim-cmp"
    self.homeModules."neovim-telescope"
    self.homeModules."neovim-git"
    self.homeModules."neovim-ui"
    self.homeModules."neovim-comment"
    self.homeModules."neovim-helm"
    self.homeModules."neovim-snacks"
    self.homeModules."neovim-worktree"
  ];
}
;
}
