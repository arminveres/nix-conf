{
  config,
  lib,
  systemSettings,
  ...
}:
let
  src = "${systemSettings.homeDirectory}/nix-conf/dotfiles/dotfiles-secret/ssh/.ssh";
  link = f: lib.nameValuePair ".ssh/${f}" { source = config.lib.file.mkOutOfStoreSymlink "${src}/${f}"; };
  names = builtins.attrNames (builtins.readDir ../../../dotfiles/dotfiles-secret/ssh/.ssh/config.d);
in
{
  options.ave.ssh.skipConfigD = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ "work" ]; # personal profiles; the work profile overrides
    description = "Files in dotfiles-secret ssh config.d that are not linked.";
  };

  # ~/.ssh/config plus every file in config.d, minus skipConfigD
  config.home.file = builtins.listToAttrs (
    [ (link "config") ]
    ++ map (n: link "config.d/${n}") (lib.subtractLists config.ave.ssh.skipConfigD names)
  );
}
