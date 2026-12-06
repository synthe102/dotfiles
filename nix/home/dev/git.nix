{ self, inputs, ... }:
{
  flake.homeModules."dev-git" =
{
  pkgs,
  lib,
  config,
  ...
}:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
in
{
  options = {
    dev.git.enable = lib.mkEnableOption "enable git tooling";
  };

  config = lib.mkIf config.dev.git.enable {
    home.packages =
      with pkgs;
      [
        git
        gh
        jujutsu
        git-worktree-switcher
        git-codereview
      ]
      ++ pkgs.lib.optionals isDarwin [ pinentry_mac ];

    programs = {
      gpg.enable = true;
      git = {
        enable = true;
        signing = {
          format = "ssh";
          key = lib.mkDefault "~/.ssh/id_ed25519.pub";
          signByDefault = true;
        };
        settings = {
          user = {
            name = "synthe102";
            email = "leonard@suslian.engineer";
          };
          safe.directory = "*";
          url = {
            "git@github.com:" = {
              insteadOf = "https://github.com/";
            };
          };
        };
      };
    };
  };
}
;
}
