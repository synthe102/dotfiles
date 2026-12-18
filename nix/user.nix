{ config, lib, ... }:
let
  userName = config.user.name;
  userModule =
    {
      pkgs,
      ...
    }:
    let
      homePath = if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${userName}" else "/home/${userName}";
    in
    {
      users.users.${userName} = {
        name = userName;
        home = homePath;
        shell = pkgs.zsh;
      };
    };
in
{
  options.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "synthe102";
    };
    email = lib.mkOption {
      type = lib.types.str;
      default = "leonard@suslian.engineer";
    };
  };

  config = {
    flake.nixosModules.user = userModule;
    flake.darwinModules.user = userModule;
  };
}
