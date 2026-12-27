{ inputs, ... }:
{
  # Mistral Vibe Desktop (unofficial packaging flake, see flake.nix input
  # `vibe-desktop`). NixOS-level because it installs systemPackages and can
  # optionally enable a keyring service for persistent sign-in.
  flake.nixosModules.vibe-desktop =
    { ... }:
    {
      imports = [ inputs.vibe-desktop.nixosModules.default ];

      programs.vibe-desktop.enable = true;

      # Without a keyring you must sign in on every launch. niri ships no
      # keyring by default; uncomment to use GNOME Keyring (works fine
      # outside GNOME, unlocked via PAM on login):
      # programs.vibe-desktop.enableGnomeKeyring = true;
    };
}
