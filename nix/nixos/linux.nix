{ self, ... }:
{
  flake.nixosModules.linux = {
    imports = [
      self.nixosModules.virt
      self.nixosModules.docker
    ];
    programs.nix-ld.enable = true;
    services.gnome.gnome-keyring.enable = true;

    nix.gc = {
      automatic = true;
      dates = "Sun 02:00";
      options = "--delete-older-than 7d";
    };

    nix.optimise = {
      automatic = true;
      dates = [ "Sun 03:00" ];
    };
  };
}
