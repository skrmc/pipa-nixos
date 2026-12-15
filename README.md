# pipa-nixos: NixOS on Xiaomi Pad 6 (`pipa`)

Standalone NixOS hardware support and module flake for the **Xiaomi Pad 6** (Qualcomm Snapdragon 870 / `sm8250`, codename `pipa`).

---

## 🚀 Usage

### In your NixOS Flake

Add `pipa-nixos` to your `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    pipa-nixos.url = "github:skrmc/pipa-nixos";
    pipa-nixos.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, pipa-nixos, ... }: {
    nixosConfigurations.pipa = nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      modules = [
        pipa-nixos.nixosModules.default
        ./hosts/pipa
      ];
    };
  };
}
```

---

## 🛠️ Flake Outputs

- `nixosModules.hardware` provides the kernel, device tree, firmware, audio and Bluetooth support. Use it to manage storage, A/B slots and the desktop in your own configuration.
- `nixosModules.default` (also `nixosModules.pipa` and `nixosModules.xiaomi-pad-6`) adds the image defaults, including root filesystem resizing and boot slot marking.
- `overlays.default`: Nixpkgs overlay providing `pipa-kernel`, `pipa-firmware`, `pipa-headers`, and `qbootctl-pipa`.
- `packages.aarch64-linux`:
  - `pipa-kernel`: The custom sm8250 pipa kernel.
  - `pipa-firmware`: Xiaomi Pad 6 firmware package.
  - `pipa-headers`: Kernel headers.
  - `qbootctl-pipa`: Qualcomm A/B bootctl tool.

### Audio, Bluetooth and USB

Both modules enable PipeWire and Bluetooth by default. The ALSA UCM profile and WirePlumber rules configure the built-in speakers and microphones. Set `services.pipewire.enable = false;` or `hardware.bluetooth.enable = false;` to opt out of either service.

When the QCA6390 controller requests a public address, a udev-triggered service reads the six factory bytes from `/bluetooth/.bt_nv.bin` on the tablet's original ext4 `persist` partition. It opens the partition read-only without mounting it. Check `journalctl -b -u pipa-bluetooth-address@hci0.service` if the controller stays unconfigured.

The kernel includes drivers for USB mass storage, USB Attached SCSI (UAS) and USB Video Class (UVC) cameras.

### Build U-Boot

On x86_64 Linux, run `nix build .#pipa-uboot` to cross-compile the Android boot image for the Xiaomi Pad 6. The output is `result/u-boot-pipa.img`. This package is independent of normal NixOS system updates.
