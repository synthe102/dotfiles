{ config, ... }:
let
  userName = config.user.name;
  cacheModule = {
    nix.settings = {
      trusted-users = [ userName ];

      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];

      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };
in
{
  flake.nixosModules.cache = cacheModule;
  flake.darwinModules.cache = cacheModule;
}
