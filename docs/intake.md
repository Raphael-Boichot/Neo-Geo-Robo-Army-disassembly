# Intake of Robo Army

Written by `tools/intake.py`. SHA-1 of every input: `roms.sha1` (`make roms-check`). The dumps match the list of MAME (W).

## MVS cartridge (MAME `roboarmy`)

| ROM | Size | SHA-1 |
|---|---|---|
| `032-p1.p1` | 512 KB | `23163e3da2f07e830a7f4a02aea1cb01a54ccbf3` |
| `032-s1.s1` | 128 KB | `93bae4697dc403fce19422752a514326ccf66a91` |
| `032-m1.m1` | 128 KB | `8aed30e26d7e2c70dbce5de752df416091066f7b` |
| `032-v1.v1` | 1024 KB | `4479e9308cdc906b9e03b985303f4ebedd00512f` |
| `032-v2.v2` | 1024 KB | `b34885201116d2b3bbdee15ec7b5961cf5c069e1` |
| `032-c1.c1` | 1024 KB | `deea59c0892f05dc7db98cb57b3eb83688dc57f0` |
| `032-c2.c2` | 1024 KB | `2c0162a8e971e5e57933e4ae16040bf824ffdefe` |
| `032-c3.c3` | 512 KB | `b11f866dd70ba0ed9123424508355cb948b19bdc` |
| `032-c4.c4` | 512 KB | `5c3d610d492f91564423873b3b434dcda700373f` |

- Header: NGH `$0032`, backup RAM at `$10E000`, soft DIPs Japan `$000406`, USA `$0005A6`, Europe `$0005A6`.
- Entries: USER $0007C0, PLAYER_START $000A30, DEMO_END $000A3C, COIN_SOUND $000A36.
- The program is used up to `$072FEF`, then filled with `$FF`.
- Sound driver: Ver 2.0a by MAKOTO.03/04/05 to SK.

## To check

- nothing
