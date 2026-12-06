{ self, inputs, ... }:
{
  flake.homeModules."dev" =
{
  lib,
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    self.homeModules."dev-kubernetes"
    self.homeModules."dev-git"
    self.homeModules."dev-virt"
    self.homeModules."dev-iac"
  ];

  options = {
    dev.enable = lib.mkEnableOption "enable neovim";
  };

  config = lib.mkIf config.dev.enable {
    dev = {
      git.enable = lib.mkDefault true;
      kubernetes.enable = lib.mkDefault true;
      virt.enable = lib.mkDefault true;
      iac.enable = lib.mkDefault true;
    };

    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
    home.packages = with pkgs; [
      devenv
      nix-init
      gnumake
      docker-client
      docker-credential-helpers
      alejandra
      google-cloud-sdk
      unzip
      btop
      dive
      tree
      jq
      gnused
      wget
      uv
      inputs.mistral-vibe.packages.${pkgs.stdenv.hostPlatform.system}.default
      obsidian
      nix-output-monitor
      opencode
    ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ bubblewrap ];
  };
}
;
}
