{ ... }:
{
  flake.darwinModules.extras =
    { lib, pkgs, ... }:
    {
      # Workaround for nixpkgs#513019: direnv's checkPhase hangs on darwin
      # because cache.nixos.org serves zsh/fish with broken signatures and
      # Gatekeeper SIGKILLs them mid-test. Drop once #513081 (or equivalent) lands.
      nixpkgs.overlays = [
        (_: prev: {
          direnv = prev.direnv.overrideAttrs (_: {
            doCheck = false;
          });
        })
      ];

      security.pam.services.sudo_local = {
        # pam_reattach reattaches sudo to the GUI session so pam_tid can prompt
        # for Touch ID from inside tmux/screen/SSH, not just login terminals.
        reattach = true;
        touchIdAuth = true;
      };

      nix.gc = {
        automatic = lib.mkDefault true;
        interval = {
          Weekday = 0;
          Hour = 2;
          Minute = 0;
        };
        options = "--delete-older-than 7d";
      };

      nix.optimise = {
        automatic = lib.mkDefault true;
        interval = {
          Weekday = 0;
          Hour = 3;
          Minute = 0;
        };
      };

      environment.systemPackages = with pkgs; [
        watch
      ];
    };
}
