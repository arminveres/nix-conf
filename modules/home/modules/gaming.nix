{
  pkgs,
  lib,
  config,
  ...
}:
let
  getXDpi = scalingFactor: toString (builtins.floor (96 * scalingFactor));
in
{
  options.ave.gaming = {
    enable = lib.mkEnableOption "enables Home-Manager Gaming module";
    # TODO: consider moving xftScale out of gaming, it affects all X11 apps
    xftScale = lib.mkOption {
      type = lib.types.float;
      default = 1.5;
      description = "Scaling factor for all X11 apps (e.g. Steam) via Xft.dpi.";
    };
  };

  config = lib.mkIf config.ave.gaming.enable {
    home.packages = with pkgs; [
      # TODO(aver): move games into separate dir
      mangohud
      heroic # heroic game launcher
      # protonup-qt
      protonplus
      xrdb
    ];
    # scale X11 apps (e.g. steam). Base is 96, multiply with whatever scaling
    xresources.extraConfig = "Xft.dpi: ${getXDpi config.ave.gaming.xftScale}";

    # Save game backup tool
    services.ludusavi = {
      enable = true;
      settings = {
        backup.path = "~/Nextcloud/Backups/ludusavi";
        restore.path = "~/Nextcloud/Backups/ludusavi";
        roots = [
          {
            store = "steam";
            path = "~/.local/share/Steam";
          }
          {
            store = "heroic";
            path = "~/.config/heroic";
          }
        ];
      };
    };
  };
}
