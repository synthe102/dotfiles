{ self, inputs, ... }:
{
  flake.homeModules.neovim =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      imports = [
        inputs.nixvim.homeModules.nixvim
        self.homeModules.neovim-plugins
        self.homeModules.neovim-options
        self.homeModules.neovim-theme
        self.homeModules.neovim-mappings
      ];

      options = {
        neovim.enable = lib.mkEnableOption "enable neovim";
      };

      config = lib.mkIf config.neovim.enable {
        home.packages = with pkgs; [
          ripgrep
          nodejs_22
        ];

        programs.nixvim = {
          enable = true;
          defaultEditor = true;
          nixpkgs.pkgs = pkgs;
          viAlias = true;
          vimAlias = true;
        };
      };
    };
}
