{ self, inputs, ... }:
{
  flake.darwinModules."extras" =
{ pkgs, ... }:
{
  # Workaround for nixpkgs#513019: direnv's checkPhase hangs on darwin
  # because cache.nixos.org serves zsh/fish with broken signatures and
  # Gatekeeper SIGKILLs them mid-test. Drop once #513081 (or equivalent) lands.
  nixpkgs.overlays = [
    (_: prev: {
      direnv = prev.direnv.overrideAttrs (_: { doCheck = false; });
    })
  ];

  security.pam.services.sudo_local.touchIdAuth = true;
  nix.gc = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 2;
      Minute = 0;
    }; # Weekly on Sunday
    options = "--delete-older-than 7d";
  };

  # Optional: auto optimize store
  nix.optimise = {
    automatic = true;
    interval = {
      Weekday = 0;
      Hour = 3;
      Minute = 0;
    };
  };

  environment.systemPackages = with pkgs; [
    watch
  ];
}
;
}
