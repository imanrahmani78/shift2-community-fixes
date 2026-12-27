# Shift 2 `.bff` pack format

Notes for the PC version. All numbers are little-endian.

## Header

| Offset | Size | Meaning |
|---|---|---|
| `0x000` | 4 | ` KAP` |
| `0x008` | 4 | Number of files |
| `0x018` | text | Pack name |
| `0x118` | 4 | Size of the file list (42 bytes per file) |
| `0x120` | 4 | Size of the name block (includes `0x308` fixed bytes) |
| `0x130` | | File list starts |

## File list entry (42 bytes)

| Offset | Size | Meaning |
|---|---|---|
| 0 | 8 | Hash (left unchanged by this tool) |
| 8 | 8 | Position of the data in the pack, aligned to 2048 |
| 16 | 4 | Packed size |
| 20 | 4 | Unpacked size |
| 32 | 1 | Compression: 0 = stored, 2 = LZX in Xbox (XMem) framing |
| 34 | 4 | Inverted standard CRC-32 of the packed data |
| 38 | 4 | File extension |

## Names

The name records start at `0x438 + file list size`, 16 bytes each, beginning with an 8-byte position. The names follow
as one length byte plus text.

## LZX framing

Each chunk unpacks to 32 KB. It starts with a big-endian 16-bit packed size. If the first byte is `FF`, a big-endian
16-bit unpacked size and 16-bit packed size follow instead. The window is 128 KB.

## `TOCFiles`

`DirPaks.toc`, `GuiPaks.toc` and `VehicleLiveries.toc` hold copies of some packs' headers and file lists. When such a
pack changes, its copy must change too. `IGPHASEHUD.bff` is in `DirPaks.toc` and the `GUI*.bff` packs are in `GuiPaks.toc`; `MenuTextures.bff` and `IGPHASEFX.bff`
are not in any of them.

## How this tool writes packs

Changed files are stored uncompressed (type 0), which the original packs also use for some files. All other data is
copied unchanged, in the original order, with new positions.
