{
  self,
  inputs,
  config,
  ...
}:
let
  userName = config.user.name;
in
{
  flake.darwinConfigurations."MacBook-Air-LeonardSuslian" = inputs.nix-darwin.lib.darwinSystem {
    system = "aarch64-darwin";
    modules = [
      {
        imports = [
          self.darwinModules.base
          self.darwinModules.extras
        ];

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          users.${userName}.imports = [ self.homeModules.work-laptop ];
        };

        system.stateVersion = 4;

        nixpkgs.hostPlatform = "aarch64-darwin";
      }
      inputs.home-manager.darwinModules.home-manager
    ];
  };
}
