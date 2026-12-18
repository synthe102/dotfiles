{ config, ... }:
let
  userName = config.user.name;
in
{
  flake.nixosModules.virt =
    { pkgs, ... }:
    {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          package = pkgs.qemu_kvm;
          runAsRoot = true;
          swtpm.enable = true;
        };
      };
      users.users.${userName}.extraGroups = [ "libvirtd" ];
    };
}
