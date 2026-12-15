{
  config,
  lib,
  pkgs,
  ...
}: let
  persistDevice = "dev-disk-by\\x2dpartlabel-persist.device";
in lib.mkIf config.hardware.bluetooth.enable {
  # The controller needs the factory address after its firmware is loaded.
  # Only handle the built-in UART controller, leaving USB adapters alone.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="bluetooth", ENV{DEVTYPE}=="host", DRIVERS=="hci_uart_qca", ENV{SYSTEMD_WANTS}+="pipa-bluetooth-address@%k.service"
  '';
  systemd.services."pipa-bluetooth-address@" = {
    description = "Initialize the Xiaomi Pad 6 Bluetooth address on %i";
    requires = [ persistDevice ];
    after = [ persistDevice ];
    before = [ "bluetooth.service" ];
    path = [
      config.hardware.bluetooth.package
      pkgs.e2fsprogs.bin
    ];
    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = 25;
    };
    scriptArgs = "%i";
    script = ''
      set -euo pipefail
      export LC_ALL=C
      # The initial udev event can arrive before the controller is ready.
      for attempt in {1..20}; do
        if btmgmt -i "$1" config | grep -q 'missing options:.*public-address'; then
          # debugfs opens ext4 read-only. Xiaomi stores six bytes in display order.
          raw=$(debugfs -R 'cat /bluetooth/.bt_nv.bin' /dev/disk/by-partlabel/persist | od -An -v -tx1)
          [[ "$raw" =~ ^([[:space:]][[:xdigit:]]{2}){6}$ ]]
          read -r -a bytes <<< "$raw"
          address=$(IFS=:; echo "''${bytes[*]}")
          [[ "$address" != 00:00:00:00:00:00 && $((16#''${bytes[0]} & 1)) == 0 ]]
          btmgmt -i "$1" public-addr "$address" >/dev/null
        fi
        if btmgmt -i "$1" info | grep -q 'current settings:'; then
          exit 0
        fi
        sleep 0.5
      done
      echo "Bluetooth controller $1 is still unconfigured" >&2
      exit 1
    '';
  };
}
