# ELAN 04f3:3128 on ASUS VivoBook X415JA

Experimental Linux work for the ASUS VivoBook X415JA/X415JAB fingerprint reader:

- SPI sensor ACPI ID: `ELAN7001`
- Companion HID ID: `04f3:3128`
- Fingerprint stack: `fprintd` with a local libfprint fork

## Current status

The first profile used swipe capture and enrolled successfully, but verification
returned `verify-no-match` and logs included `No enough keypoints found`. This
reader reports as a swipe device in the base driver, but community work for the
same `04f3:3128` hardware treats its 80x80 sensor as a press sensor. The current
candidate switches it to full-frame press capture and adjusts the SIGFM matcher.
It builds locally, but has not yet been installed and verified on this X415JA.

After installing this candidate, delete the old enrollment and enroll the finger
again: its capture format changed. Keep password authentication available and
do not rely on fingerprint login until both correct-finger matches and
wrong-finger rejection have been checked on this laptop.

The X415JA DSDT maps reset to `INT3455:00` GPIO offset 239. ASUS's Windows
driver configuration selects GPIO reset, and its reset routine writes 0 then
`0xff`, followed by a 20 ms delay. The Linux path uses a 1 ms low pulse and a
20 ms settling delay. The active-low interpretation and pulse duration are
inferred from that Windows routine and still need hardware validation.

For `0x3128`, the candidate captures one full frame per press, smooths the
native-size image, and uses 20 enrollment samples. It keeps the GPIO reset pulse
identified for the X415JA. The press-capture and matcher changes are adapted
from community work for the same hardware ID; rotation and matching still need
validation on this laptop.

## Build

This snapshot is based on `goodix-fp-linux-dev/libfprint`, branch `sigfm`, at
commit `07306bbc9256942595e31fb0f407b364ffa24d07`.

On Ubuntu, install the libfprint build dependencies first:

```bash
sudo apt install meson ninja-build build-essential libglib2.0-dev libgusb-dev \
  libgudev-1.0-dev libudev-dev libjson-glib-dev libopencv-dev doctest-dev
```

Then run:

```bash
./build.sh
```

The runtime library is staged under `stage/opt/libfprint-elan3128`; build
outputs and staged binaries are excluded from Git. Source changes for the
X415JA and press-mode profile are in `libfprint/`.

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

To replace the previous experimental build, first run `./uninstall.sh`, then
run `./install.sh` again. To remove the
experimental library and its system configuration later:

```bash
./uninstall.sh
sudo reboot
```

The source is preserved under `libfprint/`; the original upstream license and
copyright files are included there. The matching changes are adapted from
[OmiChrome's ASUS VivoBook fingerprint project](https://github.com/OmiChrome/asus-vivobook-fingerprint-linux),
which targets the same `04f3:3128` device. No captured fingerprint images,
system logs, ACPI dumps, Windows driver binaries, or personal home-directory
paths are included.

## Desktop and PAM authentication

After a successful `fprintd-verify`, enable the distro-managed PAM profile:

```bash
sudo pam-auth-update --enable fprintd
```

On Ubuntu, GDM login and `sudo` include the shared `common-auth` stack, so this
enables fingerprint prompts for both while preserving password fallback. GNOME
Settings can manage enrollments under **System → Users → Fingerprint Login**.

`fprintd` is a local biometric matcher; it does not itself implement FIDO2 or
WebAuthn passkeys. Browser passkeys require a separate authenticator that stores
cryptographic credentials and asks fprintd to approve their use.
