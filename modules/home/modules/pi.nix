# pi coding agent + opt-in Gondolin micro-VM sandbox.
# Prior art: emilyantosch/nix (modules/home-manager/pi), moreauadrien/gondolin-nix-sandbox.
# `pi-sandbox` = pi with the upstream pi-gondolin extension: read/write/edit/bash (and `!`)
# run inside a QEMU VM, cwd mounted at /workspace. Plain `pi` stays unsandboxed.
{
  pkgs,
  systemSettings,
  lib,
  config,
  ...
}:
let
  helpers = import ../helpers.nix { inherit config systemSettings; };
  cfg = config.ave.pi;
  dir = "${config.xdg.dataHome}/pi-gondolin";
  extRev = "b941ae92d3d538bd983bcd2699a5f7c4cbf433aa"; # gondolin main; bump with gondolinVersion
  ext = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/earendil-works/gondolin/${extRev}/host/examples/pi-gondolin.ts";
    hash = "sha256-fPtViAGPlT43BFDXaRb9R+83Qhg5LZ6yo67MRR+87ls=";
  };
  pkgJson = pkgs.writeText "pi-gondolin-package.json" (
    builtins.toJSON {
      name = "pi-gondolin";
      private = true;
      dependencies."@earendil-works/gondolin" = cfg.gondolinVersion;
    }
  );
  # node resolves symlinks to realpath, so the extension must be a real copy next to node_modules.
  install = pkgs.writeShellScript "pi-gondolin-install" ''
    set -eu
    export PATH=${
      lib.makeBinPath [
        pkgs.nodejs
        pkgs.coreutils
        pkgs.gnugrep
      ]
    }:$PATH
    mkdir -p ${dir}
    cd ${dir}
    stamp="${ext} ${pkgJson}"
    if [ "$(cat .stamp 2>/dev/null)" != "$stamp" ] || [ ! -d node_modules ]; then
      install -m644 ${ext} pi-gondolin.ts
      install -m644 ${pkgJson} package.json
      npm install --no-audit --no-fund --ignore-scripts=false && echo "$stamp" > .stamp
    fi
  '';
  sandbox = pkgs.writeShellScriptBin "pi-sandbox" ''
    export PATH=${lib.makeBinPath [ pkgs.qemu ]}:$PATH
    exec pi -e ${dir}/pi-gondolin.ts "$@"
  '';
in
{
  options.ave.pi = {
    enable = lib.mkEnableOption "pi coding agent";
    gondolin.enable = lib.mkEnableOption "Gondolin sandbox (`pi-sandbox`)";
    gondolinVersion = lib.mkOption {
      type = lib.types.str;
      default = "0.14.0";
      description = "@earendil-works/gondolin npm version.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.pi-coding-agent = {
      enable = true;
      context = "";
      extraPackages = with pkgs; [
        nodejs
        bun
        pnpm
      ];
    };

    # PI_CODING_AGENT_DIR=$XDG_CONFIG_HOME/pi/agent; AGENTS.md: rg/fd instead of grep/find
    xdg.configFile = {
      "pi/agent/AGENTS.md".source = helpers.linkSubDir "pi" "agent/AGENTS.md";
      "pi/agent/settings.json".source = helpers.linkSubDir "pi" "agent/settings.json";
    };

    home.packages = lib.optional cfg.gondolin.enable sandbox;

    home.activation.piGondolin = lib.mkIf cfg.gondolin.enable (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run ${install} || echo "pi-gondolin: npm install failed (offline?); retry on next switch" >&2
      ''
    );
  };
}
