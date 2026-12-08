{
  pkgs,
  systemSettings,
  ...
}:
{

  programs = {
    home-manager.enable = true;
    btop = {
      enable = true;
      settings = {
        vim_keys = true;
        color_theme = "default";
        theme_background = true;
        update_ms = 1000;
      };
    };
    yazi.enable = true;

    nh = {
      enable = true;
      flake = "git+file://${systemSettings.homeDirectory}/nix-conf?submodules=1"; # sets NH_OS_FLAKE variable for you
      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };
    };

  };

  imports = [ ./modules ];

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
    };
  };

  home = {
    username = systemSettings.username;
    homeDirectory = systemSettings.homeDirectory;
    # IMPORTANT: set this once and don’t change it casually.
    stateVersion = "26.05"; # pick your HM release/state version
    packages = with pkgs; [
      # fastfetch
      # gh
      # tldr
      # ncdu
      # imagemagick # for converting stuff
      # stow

      # TODO(aver): investigate utility
      # age
      # termshark
      # atac
      # sshs
      # portal
      # miro
    ];
  };
}
