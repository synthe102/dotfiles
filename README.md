# dotfiles

Nix flake (dendritic layout) managing NixOS, WSL and macOS hosts plus
Home Manager, via [flake-parts](https://flake.parts) and
[import-tree](https://github.com/vic/import-tree).

## Layout

- `flake.nix` — inputs + `mkFlake` only. Nothing else lives here.
- `nix/` — every `.nix` file is auto-imported and declares what it is:
  - `flake.nixosModules.<name>`, `flake.darwinModules.<name>`, `flake.homeModules.<name>`
  - cross-references use `self.<class>Modules.<name>`
- `hosts/<host>/default.nix` — the OS config (`flake.nixosConfigurations.<host>` /
  `flake.darwinConfigurations.<host>`)
- `hosts/<host>/home.nix` — that host's Home Manager config (`flake.homeModules.<host>`)

## Apply

`nh` is enabled by default with `NH_FLAKE` set to `~/.config/dotfiles`:

| Host | Command |
| --- | --- |
| `workstation` (NixOS desktop) | `nh os switch -H workstation` |
| `nixos` (WSL) | `nh os switch -H nixos` |

When the local hostname already matches, `nh os switch` works from anywhere without `-H`.
Before `nh` is installed on a fresh machine, run `sudo nixos-rebuild switch --flake .#<host>` from this directory.

Home Manager is embedded in the OS configs (`home-manager.*Modules.home-manager`),
so no separate `home-manager switch` is needed.

## Workstation storage and boot

`hosts/workstation/disk.nix` targets only the Sabrent Rocket by hardware ID.
Disko's destroy mode erases that entire drive, including its EFI partition.
A normal `nh os switch` does not repartition it.

NixOS installs systemd-boot on the Sabrent's own EFI partition without changing
EFI variables. Keep Windows Boot Manager first and select the Sabrent from the
firmware boot menu for NixOS. If the firmware doesn't discover it automatically,
add `\EFI\systemd\systemd-bootx64.efi` from the Sabrent as a boot option.

## Housekeeping

- `nix flake check` — evaluate all outputs
- `nix flake update` — bump all inputs (Renovate also does this via `renovate.json`)
- New module: drop a file under `nix/`, wrap the module in
  `flake.<class>Modules.<name> = ...;`, import it via `self.<class>Modules.<name>`
- New host: add `hosts/<host>/default.nix` + `hosts/<host>/home.nix`
