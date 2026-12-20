{ inputs, ... }:
{
  flake.homeModules.niri =
    {
      config,
      osConfig,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];

      programs.ghostty = {
        enable = true;
        # Suppress the "Copied to clipboard" toast on copy
        settings."app-notifications" = "no-clipboard-copy";
      };
      catppuccin = {
        enable = true;
        autoEnable = true;
        atuin.enable = false;
        waybar.enable = false; # custom style below
        # tmux plugin is declared once in homeModules.shell (v3);
        # don't let autoEnable inject a second copy
        tmux.enable = false;
      };
      gtk = {
        enable = true;
        theme = {
          name = "Adwaita-dark";
          package = pkgs.gnome-themes-extra;
        };
        gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
        gtk4 = {
          theme = config.gtk.theme;
          extraConfig.gtk-application-prefer-dark-theme = 1;
        };
      };
      qt = {
        enable = true;
        style = {
          name = "kvantum";
        };
        platformTheme.name = "kvantum";
      };
      dconf.settings = {
        "org/gnome/desktop/interface".color-scheme = "prefer-dark";
      };
      programs.rofi = {
        enable = true;
        font = "FiraCode Nerd Font Mono 14";
      };
      home.packages = with pkgs; [
        flameshot
        wl-clipboard
      ];
      programs.waybar = {
        enable = true;
        settings = {
          mainBar = {
            layer = "top";
            position = "top";
            height = 36;
            modules-left = [ "niri/workspaces" ];
            modules-center = [ "clock" ];
            modules-right = [ "niri/window" "tray" ];
            "niri/window".max-length = 40;
            clock = {
              format = "{:%H:%M  %a %d/%m}";
              tooltip-format = "{:%A %d %B %Y}";
            };
          };
        };
        style = ''
          * {
            font-family: "FiraCode Nerd Font Mono", monospace;
            font-size: 13px;
            min-height: 0;
            border: none;
            border-radius: 0;
          }

          window#waybar {
            background: transparent;
            color: #cdd6f4;
          }

          /* floating islands */
          #workspaces,
          #window,
          #clock,
          #tray {
            background: #1e1e2e;
            border-radius: 10px;
            margin: 6px 4px;
            padding: 0 10px;
          }

          #workspaces { margin-left: 8px; }
          #tray { margin-right: 8px; }

          #workspaces button {
            background: transparent;
            color: #a6adc8;
            border-radius: 8px;
            margin: 3px 2px;
            padding: 0 6px;
          }

          #workspaces button.active,
          #workspaces button.focused {
            background: #cba6f7;
            color: #1e1e2e;
          }

          #workspaces button:hover {
            background: #313244;
            color: #cdd6f4;
          }

          #workspaces button.urgent {
            background: #f38ba8;
            color: #1e1e2e;
          }

          #window { color: #a6adc8; }

          #clock {
            color: #cdd6f4;
            padding: 0 14px;
          }

          #tray { padding: 0 8px; }
        '';
      };

      wayland.windowManager.niri = {
        enable = true;
        systemd.enable = false;
        portalPackage = null;
        enableDefaultConfig = true;
        settings = {
          prefer-no-csd = { };
          input.keyboard.xkb = {
            inherit (osConfig.services.xserver.xkb) layout variant;
          };
          layout = {
            focus-ring.off = { };
            border.off = { };
          };
          binds = {
            "Mod+Return".spawn = [
              "env"
              "GTK_IM_MODULE=gtk-im-context-simple"
              "ghostty"
              "--gtk-single-instance=false"
            ];
            "Alt+Space".spawn = [
              "rofi"
              "-show"
              "drun"
            ];
            "Mod+Shift+S".spawn = [ "flameshot" "gui" ];
            "Mod+Shift+A".spawn = [ "flameshot" "full" ];
            "Mod+Shift+D".spawn = [ "flameshot" "screen" ];
          };
          _children = [
            # NOTE: waybar is already spawned by niri 26.04's default config
            # (enableDefaultConfig), so no spawn-at-startup needed here.
            {
              output = {
                _args = [ "LG Electronics LG SDQHD 208NTKF5F637" ];
                scale = 1.25;
                position._props = {
                  x = 0;
                  y = 0;
                };
              };
            }
            {
              output = {
                _args = [ "ASUSTek COMPUTER INC VG28UQL1A 1322131231233" ];
                scale = 1.5;
                position._props = {
                  x = 2048;
                  y = 432;
                };
              };
            }
          ];
        };
      };
    };
}
