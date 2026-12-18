{ self, inputs, ... }:
{
  flake.darwinModules.base =
    { lib, ... }:
    {
      imports = [
        self.darwinModules.user
        self.darwinModules.cache
      ];

      nix.registry.nixpkgs.flake = inputs.nixpkgs;
      nix.settings.experimental-features = lib.mkDefault [
        "nix-command"
        "flakes"
      ];
      programs.zsh.enable = true;
      nixpkgs.config.allowUnfree = true;
    };
}
