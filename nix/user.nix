{ ... }:
let
  userModule =
    {
      user,
      pkgs,
      ...
    }:
    let
      homePath =
        if pkgs.stdenv.hostPlatform.isDarwin
        then "/Users/${user.name}"
        else "/home/${user.name}";
    in
    {
      users.users.${user.name} = {
        name = user.name;
        home = homePath;
        shell = pkgs.zsh;
      };
    };
in
{
  flake.nixosModules.user = userModule;
  flake.darwinModules.user = userModule;
}
