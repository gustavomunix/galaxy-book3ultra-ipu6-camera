# Complete Intel IPU6 (AIQ/libcamhal) camera for the Samsung Galaxy
# Book3 Ultra (NP960XFH, Raptor Lake ipu6ep, OV02C10 on IVSC/IPU6).
#
# One import gives the whole stack:
#   sensor driver (26 MHz) + ipu-bridge rotation quirk
#     [Andycodeman/samsung-galaxy-book-linux-fixes, via the flake input]
#   PSYS kernel driver + AIQ firmware/binaries + icamerasrc relay
#     [nixpkgs hardware.ipu6: intel/ipu6-drivers, intel/ipu6-camera-bins]
#   HAL with the Book3 Ultra OV02C10 fixes
#     [pkgs/ipu6ep-camera-hal-book3ultra.nix; fixes by aphesist]
#   output as a fixed /dev/video50 (v4l2loopback) named
#   "Built-in Front Camera", usable by every V4L2/PipeWire app.
#
# Enabling this restricts the raw IPU6 media nodes (nixpkgs hardware.ipu6
# udev rules), so libcamera's software-ISP (simple) pipeline stops
# enumerating the internal camera: the Intel pipeline replaces it.
# USB cameras keep working through libcamera/PipeWire as usual.
# Remove the import (and rebuild) to go back to the software ISP.
samsungFixes:
{
  lib,
  pkgs,
  ...
}:

let
  halBook3Ultra = import ../pkgs/ipu6ep-camera-hal-book3ultra.nix { inherit pkgs; };
  icamerasrcBook3Ultra = pkgs.gst_all_1.icamerasrc-ipu6ep.override {
    ipu6-camera-hal = halBook3Ultra;
  };
in
{
  imports = [
    "${samsungFixes}/nixos/ov02c10-26mhz-fix.nix"
    "${samsungFixes}/nixos/ipu-bridge-fix.nix"
  ];

  # The board clocks the OV02C10 at 26 MHz (in-tree driver only accepts
  # 19.2 MHz) and mounts it upside down while the firmware reports 0 deg.
  hardware.samsungGalaxyBook.ov02c10ClockFix.enable = true;
  hardware.samsungGalaxyBook.ipuBridgeFix.enable = true;

  # Intel pipeline: PSYS driver, firmware, icamerasrc -> v4l2-relayd.
  hardware.ipu6 = {
    enable = true;
    platform = "ipu6ep"; # Raptor Lake
  };

  services.v4l2-relayd.instances.ipu6 = {
    # Plain value: hardware.ipu6 already sets this with mkDefault.
    cardLabel = "Built-in Front Camera";
    # mkForce: hardware.ipu6 would add the *stock* icamerasrc too, and
    # GStreamer would pick between two identical plugins by path order.
    extraPackages = lib.mkForce [ icamerasrcBook3Ultra ];
    input = {
      width = lib.mkDefault 1920;
      height = lib.mkDefault 1080;
    };
  };
}
