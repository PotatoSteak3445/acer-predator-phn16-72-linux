# Acer Predator Helios Neo 16 (PHN16-72) — Linux Compatibility Guide

> Full Linux hardware compatibility setup for the **Acer Predator Helios Neo 16 (PHN16-72)** running **Zorin OS 18.1 (Ubuntu 24.04 base)**, including low-level kernel module work, NVIDIA DKMS fixes, RGB control, and a custom mode-switching script.

---

## System Specs

| Component | Details |
|-----------|---------|
| **Model** | Acer Predator Helios Neo 16 (PHN16-72) |
| **CPU** | Intel Core i5-14500HX |
| **GPU** | NVIDIA GeForce RTX 4050 Laptop GPU |
| **OS** | Zorin OS 18.1 (Ubuntu 24.04 base) |
| **Kernel** | 6.15.11-061511-generic |
| **NVIDIA Driver** | 580.159.03 |

---

## What Was Accomplished

### 1. Kernel Upgrade (6.8 → 6.15.11)
The PHN16-72 requires kernel **6.13+** for full DAMX/Linuwu Sense driver support. The stock Zorin OS kernel (6.8) was insufficient.

- Installed `mainline` kernel manager via PPA
- Upgraded to kernel **6.15.11** from mainline builds
- Manually generated missing `initramfs` for the new kernel
- Updated GRUB to boot into the new kernel by default

### 2. NVIDIA DKMS Fix on Kernel 6.15
The existing NVIDIA drivers (590, 595) failed to build on kernel 6.15 due to a GCC version mismatch:

```
cc: error: unrecognized command-line option '-fmin-function-alignment=16'
```

**Root cause:** Kernel 6.15.11 was compiled with GCC 14, but the system only had GCC 13.

**Fix:**
- Installed `gcc-14` and configured it as the default via `update-alternatives`
- Installed NVIDIA driver **580** from the `graphics-drivers` PPA
- Manually triggered DKMS build for the new kernel
- Configured `nvidia` module to auto-load on boot via `/etc/modules-load.d/`

### 3. RGB Keyboard Control

The PHN16-72's keyboard RGB is controlled through the **EC (Embedded Controller) via WMI/ACPI** — not USB/I2C, meaning standard tools like OpenRGB do not work.

#### Facer Module (JafarAkhondali)
- Patched `facer.c` for kernel 6.8 compatibility:
  - Fixed `linux/unaligned.h` → `asm/unaligned.h` include
  - Resolved `platform_profile_register` symbol mismatch by forcing `#if 1` on stub definitions
- Successfully achieved wave RGB effect on the PHN16-72
- **Limitation:** Rear logo/lightbar not supported (no WMI mapping for this model)

#### DAMX + Linuwu Sense (PXDiv)
- Installed DAMX v0.9.1 with Linuwu Sense driver v25.701
- Confirmed PHN16-72 support via quirk profile (same as PHN16-71)
- Features working: fan control, thermal profiles, battery limiter, RGB wave, per-zone mode
- **Limitation:** Rear logo still not exposed as a controllable feature

#### ACPI Investigation (Logo Control)
Conducted deep ACPI table analysis to find the rear logo WMI command:
- Dumped and decompiled DSDT + all SSDT tables using `iasl`
- Identified WMI GUID: `7A4DDFE7-5B5D-40B4-8595-4408E0CC7F56`
- Located `WMBH` method in `SSDT13` at `\_SB_.PC00.WMID.WMBH`
- Traced `ACER_CAP_TURBO_LED` → `WMID_GUID4` → method ID 2 → `WMAB` in ACPI
- **Conclusion:** Logo flash on turbo button press is a firmware-level EC side effect, not a separately addressable WMI control. No persistent logo control exists without EC firmware modification.
- Filed issue report to DAMX repo with full technical findings

### 4. Kernel Module Recovery
Recovered from a broken kernel module state caused by improper `facer` installation:
- `facer` module left WMI bus in locked state causing shutdown hangs
- Removed blacklist on `acer_wmi`, force-unloaded `facer`, rebuilt module index
- Restored full system stability without data loss

---

## The Predator Toggle Script

A custom bash script to switch between **Gaming Mode** and **Chill Mode** on demand.

### Modes

| Mode | Driver | RGB | Fan Control | Logo |
|------|--------|-----|-------------|------|
| **Gaming** | Linuwu Sense + DAMX | Wave RGB | ✅ Full control | ❌ Off |
| **Chill** | acer_wmi (stock) | Default Blue | ❌ Auto only | ✅ On |

### Usage

```bash
predator gaming   # Switch to gaming mode, opens DAMX
predator chill    # Switch to chill mode (reboot to apply RGB reset)
```

### Installation

1. Clone this repo:
```bash
git clone https://github.com/YellowPotato/acer-predator-phn16-72-linux
cd acer-predator-phn16-72-linux
```

2. Copy the script to your PATH:
```bash
sudo cp predator-toggle.sh /usr/local/bin/predator
sudo chmod +x /usr/local/bin/predator
```

3. Edit the script and set your username in the facer path if needed.

### Prerequisites

- DAMX installed via remote setup script
- `facer` module compiled (see [JafarAkhondali's repo](https://github.com/JafarAkhondali/acer-predator-turbo-and-rgb-keyboard-linux-module))
- Kernel 6.13+
- NVIDIA driver 580+

---

## Known Limitations

| Feature | Status | Notes |
|---------|--------|-------|
| Wave RGB (keyboard) | ✅ Working | Via DAMX/Linuwu Sense |
| Static RGB (keyboard) | ✅ Working | Via facer or DAMX |
| Fan Control | ✅ Working | Via DAMX |
| Thermal Profiles | ✅ Working | Via DAMX |
| Battery Limiter | ✅ Working | Via DAMX |
| Rear Logo/Lightbar | ❌ Not supported | EC firmware level, no WMI mapping |
| OpenRGB | ❌ Not compatible | Keyboard uses WMI/ACPI, not USB/I2C |

---

## References

- [DAMX — Div Acer Manager Max](https://github.com/PXDiv/Div-Acer-Manager-Max)
- [Linuwu Sense Drivers](https://github.com/0x7375646F/Linuwu-Sense)
- [JafarAkhondali — facer module](https://github.com/JafarAkhondali/acer-predator-turbo-and-rgb-keyboard-linux-module)
- [DAMX Compatibility List](https://github.com/PXDiv/Div-Acer-Manager-Max/blob/main/Compatibility.md)

---

## Contributing

If you have a PHN16-72 and figure out the rear logo WMI command, please open an issue or PR — it would complete the Linux experience for this model!

---

*Built and documented by [Kristoforus Nahak Trome](https://github.com/YellowPotato) — because Linux on gaming laptops should just work.*
