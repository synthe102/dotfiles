{ config, ... }:
let
  userName = config.user.name;
  cacheModule = {
    nix.settings = {
      eval-cache = true;

      trusted-users = [ userName ];

      substituters = [
        # Homelab niks3 cache (priority 30, beats cache.nixos.org's 40).
        "https://nix-cache.k8s-01.suslian.engineer"
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];

      trusted-public-keys = [
        "nix-cache.k8s-01.suslian.engineer-1:g49enbSMlFtaRTbO7GppXAvWmAcVK2rYwHyGEveoFeI="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };
in
{
  flake.nixosModules.cache = cacheModule;
  flake.darwinModules.cache = cacheModule;
}
