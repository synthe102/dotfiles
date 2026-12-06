{ self, inputs, ... }:
{
  flake.homeModules."neovim-md" =
{
  programs.nixvim.plugins = {
    render-markdown = {
      enable = true;

      settings = {
        file_types = [
          "markdown"
          "codecompanion"
        ];
      };
    };
  };
}
;
}
