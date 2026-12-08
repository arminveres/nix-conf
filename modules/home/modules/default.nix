{
  lib,
  ...
}:
{
  imports = [
    ./gaming.nix
    ./hyprland.nix
    ./neovim.nix
    ./latex.nix
    ./study.nix
    ./rust.nix
    ./desktop.nix
    ./zsh.nix
    ./terminal-tools.nix
    ./pi.nix
  ];
  ave = {
    # First all by default enabled modules
    rustenv.enable = lib.mkDefault true;

    # then all the ones needing manual enabling
    desktop.enable = lib.mkDefault false;
    gaming.enable = lib.mkDefault false;
    hyprlandwm.enable = lib.mkDefault false;
    neovim.enable = lib.mkDefault false;
    latex.enable = lib.mkDefault false;
    study.enable = lib.mkDefault false;
    zsh.enable = lib.mkDefault false;
    terminal-tools.enable = lib.mkDefault false;
    pi.enable = lib.mkDefault false;
    pi.gondolin.enable = lib.mkDefault false;
  };
}
