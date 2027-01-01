{ self, inputs, ... }:
{
  flake.homeModules.dev =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      imports = [
        self.homeModules.dev-kubernetes
        self.homeModules.dev-git
        self.homeModules.dev-iac
      ];

      options = {
        dev.enable = lib.mkEnableOption "enable dev tooling";
        dev.mistralVibe.enable = lib.mkEnableOption "enable the standalone Mistral Vibe package" // {
          default = true;
        };
      };

      config = lib.mkIf config.dev.enable {
        dev = {
          git.enable = lib.mkDefault true;
          kubernetes.enable = lib.mkDefault true;
          iac.enable = lib.mkDefault true;
        };

        programs.direnv = {
          enable = true;
          enableZshIntegration = true;
          nix-direnv.enable = true;
        };
        home.packages =
          with pkgs;
          [
            rustup
            devenv
            nix-init
            gnumake
            docker-client
            alejandra
            nixfmt
            google-cloud-sdk
            unzip
            dive
            tree
            jq
            gnused
            wget
            uv
            obsidian
            nix-output-monitor
            opencode
            (t3code.override {
              t3code-unwrapped = t3code.unwrapped.overrideAttrs (prev: {
                postPatch = (prev.postPatch or "") + ''
                  cp .env.example .env
                '';
              });
            })
          ]
          ++ lib.optional config.dev.mistralVibe.enable (
            inputs.mistral-vibe.packages.${pkgs.stdenv.hostPlatform.system}.default
          )
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ bubblewrap ];
      };
    };
}
