{
  pkgs,
  lib,
  config,
  systemSettings,
  ...
}:
let
  helpers = import ../helpers.nix { inherit config systemSettings; };
in
{
  options.ave = {
    desktop.enable = lib.mkEnableOption "enables Home-Manager Desktop module, which includes basic tools to work with a GUI based system.";
  };

  config = lib.mkIf config.ave.desktop.enable {
    services.nextcloud-client = {
      enable = true;
      startInBackground = true;
    };

    programs = {
      mpv.enable = true;
      zathura = {
        enable = true;
        options = {
          selection-clipboard = "clipboard";
          font = "JetBrainsMono Nerd Font Propo 10";
          scroll-step = 50;
        };
        mappings = {
          "<C-/>" = "recolor";
          "D" = "set first-page-column 1:1";
          # "<C-d>" = "set first-page-column 1:2";
        };
      };

      # No reason to enable it for now...
      # java = { enable = true; };

      firefox.enable = true;
      chromium.enable = true; # Some web-based apps do not work in firefox
    };

    home = {
      packages = with pkgs; [
        nextcloud-client # ensure we have the binary as well
        gnome-calculator
        gnome-disk-utility
        dconf
        alacritty # terminal
        ghostty
        nautilus # filebrowser
        baobab # disk usage
        networkmanagerapplet # network tools
        pavucontrol # audio system tray
        solaar # logitech peripherals
        thunderbird # email client
        mission-center
        libreoffice
        kdePackages.okular
        obsidian
        signal-desktop
        # vesktop
        discord
        drawio
        teams-for-linux
        freecad
        prusa-slicer
        proton-pass
      ];

      pointerCursor = {
        # name = "Adwaita";
        # package = pkgs.adwaita-icon-theme;
        # size = 24;

        name = "phinger-cursors-light";
        package = pkgs.phinger-cursors;
        size = 32;
        gtk.enable = true;
      };

      sessionVariables = {
        GTK_THEME = "Colloid-Orange-Dark";
      };

      file = {
        ".face".source = ../.assets/profile.jpg;
        ".config/face.jpg".source = ../.assets/profile.jpg;
      };
    };

    xdg.configFile = helpers.linkDir "alacritty" // helpers.linkDir "ghostty";

    xdg.mime.enable = true;
    dconf = {
      enable = true;
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
        };
      };
    };

    gtk = {
      enable = true;
      # GTK 2/3
      theme = {
        name = "Colloid-Orange-Dark";
        package = (
          pkgs.colloid-gtk-theme.override {
            themeVariants = [ "orange" ];
            colorVariants = [ "dark" ];
            tweaks = [
              "black"
              "rimless"
              "normal"
              "gruvbox"
            ];
          }
        );
      };
      # TODO(aver): Update home state version to 26.05 or newer, then this can be removed
      gtk4 = {
        theme = {
          name = "Colloid-Orange-Dark";
          package = (
            pkgs.colloid-gtk-theme.override {
              themeVariants = [ "orange" ];
              colorVariants = [ "dark" ];
              tweaks = [
                "black"
                "rimless"
                "normal"
              ];
            }
          );
        };
      };
      iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };
  };
}
