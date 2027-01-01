# NES and Super NES

The Nintendo Entertainment System and the Super Nintendo for TRX64U MultiCore on the C64 Ultimate and the Ultimate 64 Elite II (XC7A50T or XC7A100T).

| Core | Folder | Version |
|---|---|---|
| Nintendo Entertainment System | `cores/nes/` | 0.6.0 |
| Super Nintendo | `cores/snes/` | 0.6.0 |

Each core is a large core: its own bitstream, its own `.cor`, its own app. State in the registry: experimental.

- NES: cartridges as `.nes`, game pads over USB or the joystick ports.
- Super NES: cartridges as `.sfc` or `.smc`.

No cartridge image is in this repository or in a `.cor`.

## New in 0.6.0

- **Apps on F6**: the core's menu has the page `Apps` as soon as an application with a page of its own is installed, for example the terminal (`terminal.u2a`). You add one in the File Browser of the host with **A** (MultiCore 0.4.1).
- **A USB stick comes back** after a failed transfer. Before, one failed read or write gave the stick up until a restart ([#575](https://github.com/Jondalar/TRX64U-MultiCore/issues/575)).
- **`SD` is on the screen only while an SD card is in.**
- Built with SDK 0.13.0. The bitstreams are those of 0.5.0.

## New in 0.5.0

For both cores:

- **LEDs of the case**: what `LED 1`, `LED 2` and `LED 3` show is chosen in F8 of the host menu (host 0.4.1).
- **Optical sound**: the sound also comes out of the 3.5 mm audio jack as S/PDIF (48 kHz). You need an optical cable with a 3.5 mm mini-TOSLINK plug.
- **Steadier picture for capture devices**: the vertical sync now starts together with the horizontal one. At a picture change, the pause and the time of the question follow the host's
  `Sync pause` and `Confirm time` (F8, host 0.4.1).
- **Bug report** in the core's F8 writes the report now. Before, it did nothing ([#563](https://github.com/Jondalar/TRX64U-MultiCore/issues/563)).
- Built with SDK 0.11.0.

## New in 0.4.0

- **For both FPGAs**: a release holds one file for a board with the XC7A50T (`nes.cor` or `snes.cor`) and one for a board with the XC7A100T (`nes_100T.cor` or `snes_100T.cor`), with the same version. F8 System of host 0.4.0 shows the board's FPGA. On the card the names are always `nes.cor` and `snes.cor`.
- **`Reset` and `Restart Core`** are the first two rows of F1. `Reset` resets the machine. `Restart Core` starts the core completely new, as from the host's menu: the core and the settings. The files in the media slots stay in. This needs MultiCore 0.4.0; an older host resets the machine. The row `Restart core` in F8 is gone.
- **A web page for the running core**: open the board's address in a browser and enter the PIN of the host's page. The page shows the core's menu, media and settings. The PIN and the access key for scripts are the host's, one for all cores built with this change; host 0.4.0 sets them (F8, tab Network).
- **One MultiCore folder**: the core finds the library of the network drives in the MultiCore folder of host 0.4.0, no longer only in the flash.

## Get it

Install from the host menu (F5 Download) once the core is in the [registry](https://github.com/trx64-mc/registry), or take the `.cor` of a
[release](https://github.com/trx64-mc/nintendo/releases) and copy it to `cores/` on the USB stick or the SD card. `manifest.json` and `SHA256SUMS` beside it give its SHA-256.

## Build

[BUILD.md](BUILD.md). Everything the bitstreams are built from is in this repository.

## Issues and changes

Report problems with these cores in the [issues of TRX64U MultiCore](https://github.com/Jondalar/TRX64U-MultiCore/issues), not in this repository. [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

GPL-3.0 ([LICENSE](LICENSE)). Files copied from elsewhere keep their own notices ([LICENSING.md](LICENSING.md), [PROVENANCE.md](PROVENANCE.md)).
