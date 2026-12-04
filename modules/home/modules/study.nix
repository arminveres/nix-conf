{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.ave = {
    study.enable = lib.mkEnableOption "enables Home-Manager Study module";
  };

  config = lib.mkIf config.ave.study.enable {
    home.packages = with pkgs; [
      # use the packages version, otherwise the HM config will overwrite logins
      anki
    ];
  };
}
