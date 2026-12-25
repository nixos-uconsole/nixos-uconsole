# Compute Module Configuration
#
# Kernel parameters and initrd modules for CM4 and CM5.
# Audio params are CM4-only (BCM2835 audio driver doesn't exist on CM5/BCM2712).
#
# Requires `isCM4` to be passed via specialArgs or direct import.

{
  lib,
  isCM4,
  ...
}:
{
  boot.kernelParams = [
    "8250.nr_uarts=1" # Number of 8250 UARTs to register
    "console=tty1"
  ]
  # BCM2835 audio driver settings (CM4 only)
  ++ lib.optionals isCM4 [
    "snd_bcm2835.enable_hdmi=1"
    "snd_bcm2835.enable_headphones=1"
  ];

  # Without these the panel and keyboard are dead in the initrd, so a LUKS
  # passphrase cannot be typed on the device. CM4 only: untested on CM5.
  boot.initrd = lib.mkIf isCM4 {
    # The overlay switches the PMIC's I2C bus to "brcm,bcm2708-i2c". Until the
    # PMIC probes, the panel has no supply and the keyboard has no power.
    kernelModules = [ "i2c_bcm2708" ];
    # HDMI0's DDC bus. vc4 defers, and the DSI panel with it, until it appears.
    availableKernelModules = [ "i2c_brcmstb" ];
  };
}
