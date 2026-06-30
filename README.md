# M8 Headless on the Anbernic RG351V

Maintained fork of [jasonporritt/rg351_m8c](https://github.com/jasonporritt/rg351_m8c), focused on an Anbernic RG351V running ArkOS and a USB-connected Teensy 4.1.

This fork updates the host client from a 2022 `m8c` snapshot to **m8c 2.2.3**. Current m8c requires SDL3; because ArkOS does not package it, the included setup builds a private SDL 3.2.30 under the M8 port directory. Final RG351V ArkOS also has CMake 3.13.4, so setup installs a private CMake 3.31.8 first. It does not replace system CMake or SDL2, so EmulationStation and other ports are unaffected.

## Hardware

- Anbernic RG351V with ArkOS
- Teensy 4.1 (a Teensy 4.0 is not compatible)
- A suitable microSD card in the Teensy
- A data-capable USB-C-to-micro-USB cable or adapter
- Wi-Fi adapter for the one-time setup/build

The Teensy should be connected to the RG351V's OTG/data USB-C port. Do not use the charge-only port.

## 1. Flash the Teensy

Follow Dirtywave's [official headless setup guide](https://github.com/DirtyWave/M8Docs/blob/main/docs/M8HeadlessSetup.md). Download the newest stable `.hex` in [M8HeadlessFirmware/Releases](https://github.com/DirtyWave/M8HeadlessFirmware/tree/main/Releases) and flash it with TyUploader.

Firmware is intentionally not bundled here. Dirtywave remains the authoritative source, and the newest file can change independently of this project.

## 2. Install on the RG351V

1. Install and update ArkOS.
2. Copy the `M8` directory from this repository to `/roms/ports/M8` on the ArkOS card.
3. Boot the RG351V and connect it to Wi-Fi.
4. Under **Ports > M8 > SETUP**, run `SETUP`, then `_setup_build_tools`, then `_build_m8c` in that order.
5. Reboot. Connect the powered Teensy to the RG351V OTG port and launch `M8`.

Building SDL3 on the RG351V takes several minutes. Build output is shown on the device console. The normal `M8` launcher uses the powersave governor; use `M8_PERFORMANCE` if audio crackles.

## Controls

Current m8c defaults map the RG351V controls through SDL's gamepad layer:

| M8 action | RG351V/SDL action |
| --- | --- |
| Direction | D-pad |
| Shift/Select | Select/Back |
| Play/Start | Start |
| Option | East face button |
| Edit | South face button |
| Reset display | Left stick click |
| Quit | Right stick click |

ArkOS controller identifiers can differ between images. If buttons are wrong, run the tools in `Ports > M8 > SETUP > GAMEPAD-CONFIG`, or disconnect the Teensy and hold Select for about two seconds to open m8c's controller settings.

## Audio

The standard launchers retain the original, proven ArkOS audio loopback:

- `M8` / `M8_PERFORMANCE`: ALSA loopback
- `M8_PULSE` / `M8_PULSE_PERFORMANCE`: PulseAudio loopback (run `SETUP_PULSE` first)

Disable Wi-Fi after installation if it introduces bus noise. See [advanced_audio.md](advanced_audio.md) for device-level troubleshooting.

## Updating this fork

The `M8/_m8c` submodule is pinned deliberately so releases remain reproducible. To update it, test the new m8c tag on a real RG351V before changing the pin. A current client matters because the serial/display protocol and USB handling continue to evolve with M8 firmware.

## Upstream projects

- [Dirtywave M8 Headless firmware](https://github.com/DirtyWave/M8HeadlessFirmware)
- [laamaa/m8c](https://github.com/laamaa/m8c)
- [Original RG351 integration](https://github.com/jasonporritt/rg351_m8c)

`m8c` is MIT-licensed. Dirtywave firmware is distributed separately under its own terms.
