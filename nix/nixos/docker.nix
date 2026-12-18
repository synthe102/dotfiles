{ config, ... }:
let
  userName = config.user.name;
in
{
  flake.nixosModules.docker =
    { pkgs, ... }:
    {
      virtualisation.docker.enable = true;
      environment.systemPackages = with pkgs; [
        docker-credential-helpers
      ];
      users.users.${userName}.extraGroups = [ "docker" ];
    };
}
