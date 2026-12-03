# Intel IPU6EP camera HAL (libcamhal) with the three Galaxy Book3 Ultra
# OV02C10 fixes, applied declaratively to the nixpkgs package:
#
#  1. libcamhal_profile.xml: list ov02c10-uf-0 — the sensor sits on CSI-2
#     port 0, which Intel's profile does not list, so the HAL never
#     detected it.
#  2. sensors/ov02c10-uf.xml: first <Sensor> uses the OV02C10_1SG204N3
#     tuning instead of 1BG203N3 (looked better on this module).
#  3. sensors/ov02c10-uf.xml: sensor H/V flips on — the sensor is mounted
#     upside down and the HAL ignores the driver's rotation=180
#     (pkgs/ov02c10-flip.py, idempotent).
#
# Fixes 1-3 are from aphesist/galaxy-book3-ultra-ipu6-camera (MIT);
# see NOTICE and README.md for full attribution.
{ pkgs }:

pkgs.ipu6ep-camera-hal.overrideAttrs (old: {
  pname = "ipu6ep-camera-hal-book3ultra";

  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.python3 ];

  postInstall = (old.postInstall or "") + ''
    cfgdir=$out/etc/camera/ipu6ep

    # 1. CSI-2 port 0 in the sensor list.
    sed -i 's/ov02c10-uf-1,ov02c10-uf-2,/ov02c10-uf-0,ov02c10-uf-1,ov02c10-uf-2,/' \
      $cfgdir/libcamhal_profile.xml
    grep -q 'ov02c10-uf-0' $cfgdir/libcamhal_profile.xml

    # 2. 1SG204N3 tuning in the first <Sensor> section only.
    python3 - $cfgdir/sensors/ov02c10-uf.xml <<'PY'
    import sys
    p = sys.argv[1]
    s = open(p).read()
    end = s.index('</Sensor>')
    first = s[:end].replace('OV02C10_1BG203N3_ADL', 'OV02C10_1SG204N3_ADL')
    open(p, 'w').write(first + s[end:])
    PY
    grep -q 'OV02C10_1SG204N3_ADL' $cfgdir/sensors/ov02c10-uf.xml

    # 3. 180-degree flip via the sensor's own H/V flips.
    python3 ${./ov02c10-flip.py} $cfgdir/sensors/ov02c10-uf.xml
    grep -q 'V4L2_CID_VFLIP' $cfgdir/sensors/ov02c10-uf.xml
    grep -q 'V4L2_CID_HFLIP' $cfgdir/sensors/ov02c10-uf.xml
  '';
})
