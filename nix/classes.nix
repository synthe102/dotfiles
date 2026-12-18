{ lib, moduleLocation, ... }:
{
  options = {
    # Mirror flake-parts' built-in flake.nixosModules for the other two
    # module classes used by this flake.
    flake.darwinModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = { };
      apply = lib.mapAttrs (
        k: v: {
          _class = "darwin";
          _file = "${toString moduleLocation}#darwinModules.${k}";
          imports = [ v ];
        }
      );
    };
    flake.homeModules = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.deferredModule;
      default = { };
      apply = lib.mapAttrs (
        k: v: {
          _class = "homeManager";
          _file = "${toString moduleLocation}#homeModules.${k}";
          imports = [ v ];
        }
      );
    };
  };
}
