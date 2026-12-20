{ ... }:
{
  powerManagement.enable = true;
  services.tuned.enable = true;
  hardware.bluetooth.enable = true;
  services.upower.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";
  };
  systemd.tmpfiles.rules = [
    "w /sys/class/power_supply/BAT0/charge_control_end_threshold - - - - 95"
    "w /sys/class/power_supply/BAT0/charge_control_start_threshold - - - - 90"
  ];
  systemd.sleep.settings.Sleep.HibernateDelaySec = "30min";

  boot.resumeDevice = "/dev/disk/by-uuid/629066f5-060d-4a7f-a09d-1768c0c0fc41";
  security.pam.services.hyprlock = { };
}
