{
  self,
  inputs,
  ...
}:
let
  user = {
    name = "synthe102";
  };
in
{
  flake.darwinConfigurations."MacBook-Air-LeonardSuslian" = inputs.nix-darwin.lib.darwinSystem {
    system = "aarch64-darwin";
    specialArgs = { inherit inputs user; };
    modules = [
      (
        {user, inputs, ...}: {
          imports = [
            self.darwinModules.base
            self.darwinModules.extras
          ];
        
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.${user.name}.imports = [ self.homeModules.work-laptop ];
            extraSpecialArgs = {inherit user inputs;};
          };
        
          system.stateVersion = 4;

          nixpkgs.hostPlatform = "aarch64-darwin";
        }
      )
      inputs.home-manager.darwinModules.home-manager
    ];
  };
}
