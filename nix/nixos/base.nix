{ self, inputs, ... }:
{
  flake.nixosModules.base =
    { pkgs, ... }:
    {
      imports = [
        self.nixosModules.user
        self.nixosModules.cache
      ];

      nix.package = pkgs.nix;
      nix.registry.nixpkgs.flake = inputs.nixpkgs;
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      programs.zsh.enable = true;
      nixpkgs.config.allowUnfree = true;
    };
}
