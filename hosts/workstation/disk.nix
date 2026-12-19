{ inputs, ... }:
{
  flake.nixosModules.workstation-disk = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices.disk.workstation = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-Sabrent_Rocket_4.0_2TB_7D39071611E000002629";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            priority = 1;
            type = "EF00";
            size = "1G";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          swap = {
            size = "16G";
            content.type = "swap";
          };
          root = {
            size = "100%";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/";
            };
          };
        };
      };
    };
  };
}
