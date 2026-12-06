{
  systemSettings,
  pkgs,
  lib,
  config,
  ...
}:
let
  cursor = config.home-manager.users.${systemSettings.username}.home.pointerCursor;
in
{
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?

  imports = [ ../../modules/core ];

  printing.enable = true;
  fm.enable = true;
  fingerprint.enable = true;
  bluetooth.enable = true;
  docker.enable = true;
  desktop.enable = true;

  # NOTE: enable the gaming module, but since we do not have dGPU and powersettings are managed by nix,
  # skip corectl.
  gaming.enable = true;
  programs.corectrl.enable = lib.mkForce false;

  # enable hyprlock pam authentication
  security.pam.services.hyprlock = {
    fprintAuth = false;
    enableGnomeKeyring = true;
  };

  services.xremap = {
    enable = true;
    config = {
      modmap = [
        {
          name = "Laptop Keyboard";
          device.only = "AT Translated Set 2 keyboard";
          remap = {
            CapsLock = "LeftCtrl";
            LeftCtrl = "CapsLock";
            LeftAlt = "LeftMeta";
            LeftMeta = "LeftAlt";
          };
        }
      ];
    };
  };

  home-manager.users.${systemSettings.username} = {
    programs.hyprlock.settings.auth = {
      "fingerprint:enabled" = true;
      "fingerprint:retry_delay" = 250;
    };

    # my modules
    ave = {
      zsh.enable = true;
      neovim.enable = true;
      latex.enable = true;
      desktop.enable = true;
      terminal-tools.enable = true;
      study.enable = true;
      gaming.xftScale = 1.25;

      hyprlandwm = {
        enable = true;
        hostConfig = {
          config = {
            input = {
              kb_layout = "eu";
              repeat_rate = 30;
              repeat_delay = 250;

              follow_mouse = 1;
              sensitivity = 0; # -1.0 - 1.0, 0 means no modification.
              touchpad.natural_scroll = true;

              force_no_accel = false;
              accel_profile = "adaptive"; # flat
            };

            decoration = {
              blur.enabled = false;
              shadow.enabled = false;
            };
          };

          monitor = [
            {
              output = "";
              mode = "preferred";
              position = "auto";
              scale = 1.0;
            }
          ];

          # only swap keys for the builtin laptop keyboard
          device = [
            {
              name = "tpps/2-elan-trackpoint";
              accel_profile = "flat";
              sensitivity = 0.75;
            }
            {
              name = "elan0672:00-04f3:3187-touchpad";
              accel_profile = "flat";
              sensitivity = 1.0; # -1.0 - 1.0
            }
          ];

          env = [
            {
              _args = [
                "XCURSOR_SIZE"
                (toString cursor.size)
              ];
            }
            {
              _args = [
                "HYPRCURSOR_SIZE"
                (toString cursor.size)
              ];
            }
            {
              _args = [
                "HYPRCURSOR_THEME"
                cursor.name
              ];
            }
            {
              _args = [
                "QT_QPA_PLATFORM"
                "wayland"
              ];
            }
          ];

          workspace_rule = [
            {
              workspace = "1";
              monitor = "eDP-1";
              default = true;
            }
          ];

          window_rule = [
            {
              match.class = "^Spotify$";
              workspace = "4 silent";
            }
            {
              match.class = "^blueman-manager$";
              workspace = "4 silent";
            }
            {
              match.class = "^easyeffects$";
              workspace = "4 silent";
            }

            {
              match.class = "^steam$";
              workspace = "5 silent";
            }
            # add steam games to ws 5
            {
              match.class = "^steam_app_d*$";
              workspace = "5 silent";
            }
            {
              match.class = "^steam_app_d*$";
              monitor = "1";
            }
            {
              match.class = "^steam_app_d*$";
              fullscreen = true;
            }

            {
              match.class = "^thunderbird$";
              workspace = "7 silent";
            }
            {
              match.class = "^ch.proton.bridge-gui$";
              workspace = "7 silent";
            }

            {
              match.class = "^signal$";
              workspace = "6 silent";
            }
            {
              match.class = "^Signal$";
              workspace = "6 silent";
            }
            {
              match.class = "^discord$";
              workspace = "6 silent";
            }
            {
              match.class = "^Discord$";
              workspace = "6 silent";
            }
            {
              match.class = "^WebCord$";
              workspace = "6 silent";
            }
            {
              match.title = "^Microsoft Teams*$";
              workspace = "6 silent";
            }
            {
              match.title = "^Microsoft Teams*$";
              tile = true;
            }
            {
              match.class = "^org.gnome.Calculator$";
              float = true;
            }
          ];

          gesture = [
            {
              fingers = 3;
              direction = "horizontal";
              action = "workspace";
            }
          ];
        };
      };
    };

    programs.keychain.keys = [ "id_ed25519" ];
    services = {
      blueman-applet.enable = true;
      # Effects only on laptop speakers: speaker route autoloads "Laptop",
      # every other device falls back to the empty "Bypass" preset.
      easyeffects = {
        enable = true;
        extraPresets.Bypass.output = {
          blocklist = [ ];
          plugins_order = [ ];
        };
        settings.Window = {
          outputAutoloadingUsesFallback = true;
          outputAutoloadingFallbackPreset = "Bypass";
        };
      };
      hyprpaper = {
        settings = {
          # set the default wallpaper(s) seen on initial workspace(s) --depending on the number of monitors used
          wallpaper = [
            {
              monitor = "eDP-1";
              path = "~/nix-conf/dotfiles/wallpapers/Pictures/wallpapers/selected/desert-dunes-4k-bx.jpg";
            }
          ];
        };
      };
    };
    home.packages = with pkgs; [ blueman ];
    xdg.dataFile."easyeffects/autoload/output/alsa_output.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__Speaker__sink:Speaker.json".text =
      builtins.toJSON {
        device = "alsa_output.pci-0000_00_1f.3-platform-skl_hda_dsp_generic.HiFi__Speaker__sink";
        device-description = "500 Series Chipset Family On-Package High Definition Audio (HD Audio) Speaker";
        device-profile = "Speaker";
        preset-name = "Laptop";
      };

  };
}
