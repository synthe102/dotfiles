{ config, ... }:
let
  userName = config.user.name;
  userEmail = config.user.email;
in
{
  flake.homeModules.dev-git =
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
                name = userName;
                email = userEmail;
              };
              gpg = {
                ssh = {
                  allowedSignersFile = "~/.ssh/allowed_signers";
                };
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
    };
}
