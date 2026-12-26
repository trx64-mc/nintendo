# NES and Super NES

The Nintendo Entertainment System and the Super Nintendo for TRX64U MultiCore on the C64 Ultimate and the Ultimate 64 Elite II (XC7A50T).

| Core | Folder | Version |
|---|---|---|
| Nintendo Entertainment System | `cores/nes/` | 0.3.0 |
| Super Nintendo | `cores/snes/` | 0.3.0 |

Each core is a large core: its own bitstream, its own `.cor`, its own app. State in the registry: experimental.

- NES: cartridges as `.nes`, game pads over USB or the joystick ports.
- Super NES: cartridges as `.sfc` or `.smc`.

No cartridge image is in this repository or in a `.cor`.

## Get it

Install from the host menu (F5 Download) once the core is in the [registry](https://github.com/trx64-mc/registry), or take the `.cor` of a
[release](https://github.com/trx64-mc/nintendo/releases) and copy it to `cores/` on the USB stick or the SD card. `manifest.json` and `SHA256SUMS` beside it give its SHA-256.

## Build

[BUILD.md](BUILD.md). Everything the bitstreams are built from is in this repository.

## Issues and changes

Report problems with these cores in the [issues of TRX64U MultiCore](https://github.com/Jondalar/TRX64U-MultiCore/issues), not in this repository. [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

GPL-3.0 ([LICENSE](LICENSE)). Files copied from elsewhere keep their own notices ([LICENSING.md](LICENSING.md), [PROVENANCE.md](PROVENANCE.md)).
