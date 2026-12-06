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
        
          # Used for backwards compatibility, please read the changelog before changing.
          # $ darwin-rebuild changelog
          system.stateVersion = 4;
        
          # The platform the configuration will be used on.
          nixpkgs.hostPlatform = "aarch64-darwin";
        }
      )
      inputs.home-manager.darwinModules.home-manager
    ];
  };
}
