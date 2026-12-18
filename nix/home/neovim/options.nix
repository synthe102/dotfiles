{ ... }:
{
  flake.homeModules.neovim-options = {
    programs.nixvim = {
      globals = {
        mapleader = " ";
      };
      clipboard = {
        register = "unnamedplus";
      };
      opts = {
        relativenumber = true;
        number = true;
        cursorline = true;
        cursorlineopt = "number";
        signcolumn = "yes";
        swapfile = false;
        undofile = true;
        incsearch = true;
        ignorecase = true;
        smartcase = true;
        updatetime = 100;
        tabstop = 2;
        softtabstop = 2;
        shiftwidth = 2;
        expandtab = true;
      };
    };
  };
}
