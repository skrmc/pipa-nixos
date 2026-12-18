{
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./bluetooth.nix
    ./sound.nix
  ];

  nixpkgs.overlays = [
    (import ../pkgs)
  ];

  boot = {
    initrd = {
      # Let the PMIC RTC set the clock before stage 2 restores the saved time.
      kernelModules = ["rtc-pm8xxx"];

      availableKernelModules = [
        "panel_novatek_nt36532"
        "msm"
        "nanosic_803"
        "usbhid"
        "pinctrl_sm8250"
        "ufs_qcom"
        "ufshcd_core"
        "ufshcd_pltfrm"
        "icc_osm_l3"
        "phy_qcom_qmp_ufs"
        "phy_qcom_qmp_pcie"
        "g_serial"
      ];

      extraFirmwarePaths = [
        "novatek/nt36532_tianma.bin"
        "novatek/nt36532_csot.bin"
        "qcom/a650_sqe.fw"
        "qcom/a650_gmu.bin"
        "qcom/sm8250/xiaomi/pipa/a650_zap.mbn"
      ];

      includeDefaultModules = false;
      allowMissingModules = true;
    };

    kernelParams = [
      "console=ttyGS0,115200n8"
      "fbcon=rotate:1"
      "rootwait"
    ];

    kernelPackages = lib.mkDefault (pkgs.linuxPackagesFor pkgs.pipa-kernel);
  };

  hardware = {
    bluetooth.enable = lib.mkDefault true;

    firmware = [
      pkgs.pipa-firmware
    ];

    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        libva
        libva-utils
      ];
    };

    enableRedistributableFirmware = lib.mkDefault true;
    deviceTree.name = lib.mkDefault "qcom/sm8250-xiaomi-pipa.dtb";
  };

  services.pipewire.enable = lib.mkDefault true;
  powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";

  environment.variables = {
    SYSTEMD_RELAX_ESP_CHECKS = "1";
  };

  security.sudo.extraConfig = ''
    Defaults env_keep += "SYSTEMD_RELAX_ESP_CHECKS"
  '';
}
