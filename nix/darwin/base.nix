{ self, inputs, ... }:
{
  flake.darwinModules."base" =
{
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    self.darwinModules.user
    self.darwinModules.cache
  ];

  nix.package = pkgs.nix;

  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;
}
;
}
