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

Run from this directory:

| Host | Command |
| --- | --- |
| `krangle` (NixOS laptop) | `sudo nixos-rebuild switch --flake .#krangle` |
| `nixos` (WSL) | `sudo nixos-rebuild switch --flake .#nixos` |
| `MacBook-Air-LeonardSuslian` (macOS) | `darwin-rebuild switch --flake .#MacBook-Air-LeonardSuslian` |

Home Manager is embedded in the OS configs (`home-manager.*Modules.home-manager`),
so no separate `home-manager switch` is needed.

## Housekeeping

- `nix flake check` — evaluate all outputs
- `nix flake update` — bump all inputs (Renovate also does this via `renovate.json`)
- New module: drop a file under `nix/`, wrap the module in
  `flake.<class>Modules.<name> = ...;`, import it via `self.<class>Modules.<name>`
- New host: add `hosts/<host>/default.nix` + `hosts/<host>/home.nix`
