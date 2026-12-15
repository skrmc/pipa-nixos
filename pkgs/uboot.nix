{
  pkgsCross,
  android-tools,
  gzip,
  xxd,
}:
(pkgsCross.aarch64-multiplatform.buildUBoot {
  defconfig = "qcom_defconfig";
  postConfigure = ''
    make qcom-phone.config
    scripts/config --set-str DEFAULT_DEVICE_TREE qcom/sm8250-xiaomi-pipa
    make olddefconfig
  '';
  filesToInstall = [
    "u-boot.dtb"
    ".config"
    "u-boot-nodtb.bin"
  ];
  postInstall = ''
    ${gzip}/bin/gzip -9nc u-boot-nodtb.bin > u-boot-pipa.bin
    cat u-boot.dtb >> u-boot-pipa.bin
    ${android-tools}/bin/mkbootimg --kernel u-boot-pipa.bin --pagesize 4096 \
      --output "$out/u-boot-pipa.img"
  '';
}).overrideAttrs
  (old: {
    nativeBuildInputs = old.nativeBuildInputs ++ [ xxd ];
  })
