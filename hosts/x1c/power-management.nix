{ pkgs, ... }:
{
  powerManagement = {
    enable = true;
    # powertop.enable = true; # auto-tune overrides TLP: resets EPP to balance_performance, min_perf_pct to 50
  };
  programs.zsh.shellAliases = {
    ptop = "sudo powertop";
  };
  environment.systemPackages = with pkgs; [ powertop ];

  # passwordless profile switching for the waybar custom/tlp module; exact args only
  security.sudo.extraRules = [
    {
      groups = [ "wheel" ];
      commands =
        map
          (args: {
            command = "/run/current-system/sw/bin/tlp ${args}";
            options = [ "NOPASSWD" ];
          })
          [
            "power-saver"
            "start"
          ];
    }
  ];

  services = {
    thermald.enable = false; # exits at boot on DYTC ThinkPads: "Thermald can't run on this platform"
    power-profiles-daemon.enable = false;
    tlp = {
      enable = true;
      settings = {
        # Docs
        # https://linrunner.de/tlp/settings/processor.html#cpu-boost-on-ac-bat
        # Unset _xxx keys fall back to TLP defaults.

        # Optional helps save long term battery health
        START_CHARGE_THRESH_BAT0 = 90; # 40 and bellow it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 95; # 80 and above it stops charging

        #------------------------------------------------------------------------------------------
        # Performance (AC)
        CPU_SCALING_GOVERNOR_ON_AC = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";

        #------------------------------------------------------------------------------------------
        # Saver (battery)
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power"; # replace balance_power
        # CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
        PLATFORM_PROFILE_ON_BAT = "low-power"; # DYTC firmware profile; lowers PL1/fan
        WIFI_PWR_ON_BAT = "on";
        RUNTIME_PM_ON_BAT = "auto";
        USB_AUTOSUSPEND = 1;
        DEVICES_TO_DISABLE_ON_BAT_NOT_IN_USE = "bluetooth"; # radio off when no BT device connected
        PCIE_ASPM_ON_BAT = "powersupersave";

        #------------------------------------------------------------------------------------------
        # low power/ power saver (battery)
        # power-saver profile (`tlp power-saver`, waybar custom/tlp toggle).
        CPU_ENERGY_PERF_POLICY_ON_SAV = "power";
        CPU_BOOST_ON_SAV = 0;
        CPU_HWP_DYN_BOOST_ON_SAV = 0;
        PLATFORM_PROFILE_ON_SAV = "low-power";
        PCIE_ASPM_ON_SAV = "powersupersave"; # TLP default here is "default"
        INTEL_GPU_POWER_PROFILE_ON_SAV = "power_saving";

      };
    };
  };
}
