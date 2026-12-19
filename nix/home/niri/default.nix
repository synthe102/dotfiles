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

      programs.ghostty.enable = true;
      catppuccin = {
        enable = true;
        autoEnable = true;
        atuin.enable = false;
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

      wayland.windowManager.niri = {
        enable = true;
        systemd.enable = false;
        portalPackage = null;
        enableDefaultConfig = true;
        settings.input.keyboard.xkb = {
          inherit (osConfig.services.xserver.xkb) layout variant;
        };
        settings.binds = {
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
        };
      };
    };
}
