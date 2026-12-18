{ config, ... }:
let
  userName = config.user.name;
in
{
  flake.nixosModules.docker =
    { ... }:
    {
      virtualisation.docker.enable = true;
      users.users.${userName}.extraGroups = [ "docker" ];
    };
}
