# NES and Super NES

The Nintendo Entertainment System and the Super Nintendo for TRX64U MultiCore on the C64 Ultimate and the Ultimate 64 Elite II (XC7A50T or XC7A100T).

| Core | Folder | Version |
|---|---|---|
| Nintendo Entertainment System | `cores/nes/` | 0.4.0 |
| Super Nintendo | `cores/snes/` | 0.4.0 |

Each core is a large core: its own bitstream, its own `.cor`, its own app. State in the registry: experimental.

- NES: cartridges as `.nes`, game pads over USB or the joystick ports.
- Super NES: cartridges as `.sfc` or `.smc`.

No cartridge image is in this repository or in a `.cor`.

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
