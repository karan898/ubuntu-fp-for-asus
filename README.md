# ELAN 04f3:3128 on ASUS VivoBook X415JA

Experimental Linux work for the ASUS VivoBook X415JA/X415JAB fingerprint reader:

- SPI sensor ACPI ID: `ELAN7001`
- Companion HID ID: `04f3:3128`
- Fingerprint stack: `fprintd` with a local libfprint fork

## Current status

The GPIO reset change allows enrollment to complete. Verification still returns
`verify-no-match`; fprintd has also logged `No enough keypoints found`. The
reader is therefore detected and captures swipes, but matching is not reliable
yet. This repository is a debugging snapshot, not a claim of working login
authentication.

The X415JA DSDT maps reset to `INT3455:00` GPIO offset 239. ASUS's Windows
driver configuration selects GPIO reset, and its reset routine writes 0 then
`0xff`, followed by a 20 ms delay. The Linux path uses a 1 ms low pulse and a
20 ms settling delay. The active-low interpretation and pulse duration are
inferred from that Windows routine and still need hardware validation.

The 0x3128 entry uses the branch's original image preparation (2x resize and
partial-image marking). The profile, reset behavior, and matching settings are
specific to this laptop and need further validation.

## Build

This snapshot is based on `goodix-fp-linux-dev/libfprint`, branch `sigfm`, at
commit `07306bbc9256942595e31fb0f407b364ffa24d07`.

On Ubuntu, install the libfprint build dependencies first. At minimum this
build needs Meson, Ninja, a C/C++ compiler, GLib development files, GUSB,
GUdev, JSON-GLib, and OpenCV development files. Then run:

```bash
./build.sh
```

The runtime library is staged under `stage/opt/libfprint-elan3128`; build
outputs and staged binaries are excluded from Git.

## Install and remove

```bash
./install.sh
sudo reboot
```

The install script places the experimental library under `/opt`, grants
fprintd access to `/dev/gpiochip0`, and sets the SPI buffer size. It does not
edit PAM settings or delete enrolled fingerprints. Keep password
authentication available; do not rely on fingerprint login until
`fprintd-verify` succeeds consistently.

To remove the experimental library and its system configuration:

```bash
./uninstall.sh
sudo reboot
```

The source is preserved under `libfprint/`; the original upstream license and
copyright files are included there. No fingerprint templates, captured
fingerprint images, system logs, ACPI dumps, Windows driver binaries, or
personal home-directory paths are included.
