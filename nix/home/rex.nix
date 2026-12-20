{ self, inputs, ... }:
{
  flake.homeModules.rex =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.rex = {
        enable = lib.mkEnableOption "enable rex";
        server.enable = lib.mkEnableOption "run a personal rex server as a systemd user service (Linux only)";
      };

      imports = [ inputs.rex.homeManagerModules.default ];

      config = lib.mkIf config.rex.enable {
        programs.rex.enable = true;

        # home-manager writes ~/.ssh/config only when this is on, and
        # programs.rex adds the SSH fallback to it.
        programs.ssh = {
          enable = true;
          # Opt out of the legacy defaults (scheduled for removal) and
          # restate the ones we want to keep explicitly.
          enableDefaultConfig = false;
          settings."*" = {
            ForwardAgent = false;
            AddKeysToAgent = "no";
            Compression = false;
            ServerAliveInterval = 0;
            ServerAliveCountMax = 3;
            HashKnownHosts = false;
            UserKnownHostsFile = "~/.ssh/known_hosts";
            ControlMaster = "no";
            ControlPath = "~/.ssh/master-%r@%n:%p";
            ControlPersist = "no";
          };
        };

        # The Rex app runs the server on macOS, where services.rex fails the build.
        services.rex.enable = config.rex.server.enable && !pkgs.stdenv.hostPlatform.isDarwin;
      };
    };
}
