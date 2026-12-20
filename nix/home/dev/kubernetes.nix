{ ... }:
{
  flake.homeModules.dev-kubernetes =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options = {
        dev.kubernetes.enable = lib.mkEnableOption "enable k8s tooling";
      };

      config = lib.mkIf config.dev.kubernetes.enable {
        home.packages = with pkgs; [
          kubectx
          fzf
          kubectl
          kubelogin-oidc
          krew
          kubeseal
          kubernetes-helm
          kubectl-cnpg
          fluxcd
        ];

        # k9s is configured via home-manager so the catppuccin module
        # (imported with autoEnable on themed hosts) can install its skin.
        # Aliases migrated from the previously k9s-managed aliases.yaml;
        # all other settings were k9s defaults and are omitted.
        programs.k9s = {
          enable = true;
          aliases = {
            dp = "deployments";
            sec = "v1/secrets";
            jo = "jobs";
            cr = "clusterroles";
            crb = "clusterrolebindings";
            ro = "roles";
            rb = "rolebindings";
            np = "networkpolicies";
          };
        };

        programs.zsh = {
          shellAliases = {
            "k" = "kubectl";
            "ks" = "kubeseal";
            "kctx" = "kubectx";
          };
        };
      };
    };
}
