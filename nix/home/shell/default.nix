{ self, inputs, ... }:
{
  flake.homeModules.shell =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      homePath = config.home.homeDirectory;
      expandHome =
        dir:
        if dir == "~" then
          homePath
        else if lib.hasPrefix "~/" dir then
          "${homePath}/${lib.removePrefix "~/" dir}"
        else
          dir;
      sessionizerDirsShell = lib.escapeShellArgs (map expandHome config.shell.sessionizerDirs);
      renderSessionizer =
        path:
        builtins.replaceStrings [ "@sessionizerDirs@" ] [ sessionizerDirsShell ] (builtins.readFile path);
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
    in
    {
      options = {
        shell.enable = lib.mkEnableOption "enable shell config";
        shell.sessionizerDirs = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [
            "~/code"
            "~/.config"
          ];
          description = "Directories searched by rex-sessionizer and tmux-sessionizer.";
        };
      };

      config = lib.mkMerge [
        (lib.mkIf config.shell.enable {
          programs = {
            atuin.enable = true;
            starship.enable = true;
            zsh = {
              enable = true;
              autosuggestion.enable = true;
              defaultKeymap = "viins";
              syntaxHighlighting.enable = true;
            };
            tmux = {
              enable = true;
              clock24 = true;
              escapeTime = 25;
              keyMode = "vi";
              customPaneNavigationAndResize = true;
              prefix = "C-a";
              baseIndex = 1;
              mouse = true;

              plugins = [
                {
                  # Catppuccin v3 from the catppuccin/nix flake input
                  # (nixpkgs' tmuxPlugins.catppuccin is the legacy v2)
                  plugin = inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.tmux;
                  # Options the plugin reads at load time — must be set
                  # before its run-shell line (plugin extraConfig does this)
                  extraConfig = ''
                    set -g @catppuccin_flavor "mocha"
                    set -g @catppuccin_window_current_text " #{pane_current_command}"
                    set -g @catppuccin_window_text " #{pane_current_command}"
                    set -g @catppuccin_status_left_separator "█"
                  '';
                }
              ];

              # Runs after plugins load — v3 status modules are only defined
              # once the plugin has run, so status-left/right belong here
              extraConfig = ''
                set -ga terminal-overrides ",xterm-256color:Tc"
                set -g status-right-length 100
                set -g status-left-length 100
                set -g status-left ""
                set -g status-right "#{E:@catppuccin_status_session}"
                set -ag status-right "#{E:@catppuccin_status_date_time}"

                bind | split-window -h
                bind - split-window -v
                bind a send-keys C-a

                set -g focus-events on

                # tmux 3.8 defaults the active window style to underscore; opt out
                set -g window-status-current-style default
              '';
            };
          };

          home.file.".local/bin/tmux-sessionizer" = {
            text = renderSessionizer ./scripts/tmux-sessionizer.sh;
            executable = true;
          };

          home.file.".local/bin/rex-sessionizer" = {
            text = renderSessionizer ./scripts/rex-sessionizer.sh;
            executable = true;
          };

          home.sessionPath = [
            "${homePath}/.local/bin"
            "${homePath}/.krew/bin"
            "/opt/homebrew/bin"
          ];
          programs.btop.enable = true;
        })
        (lib.mkIf (config.shell.enable && isDarwin) {
          home.sessionVariables = {
            SSH_AUTH_SOCK = "$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh";
          };
          programs.zsh.shellAliases = {
            tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
          };
        })
      ];
    };
}
