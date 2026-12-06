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
        programs.ssh.enable = true;

        # The Rex app runs the server on macOS, where services.rex fails the build.
        services.rex.enable = config.rex.server.enable && !pkgs.stdenv.hostPlatform.isDarwin;
      };
    };
}
