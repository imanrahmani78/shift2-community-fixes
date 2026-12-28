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

The packed data ends with five zero bytes. A single LZX block may run across chunks, but each chunk starts on a new 16-bit word.

## Group list

At the position in `0x124` (length in `0x128`): 16 bytes, of which bytes 8-11 are the number of groups, then 16 bytes per
group: first file (4), number of files (4), size in the pack from its first to its last byte (8). Many packs have one.
The game reads these packs through a 16 MB buffer and uses the sizes to decide whether a group has arrived completely.
If a size is too small, the game checks a half-read file, treats it as damaged and waits forever. A group must fit in the buffer.
## `TOCFiles`

`DirPaks.toc`, `GuiPaks.toc` and `VehicleLiveries.toc` hold copies of some packs' headers and file lists. When such a
pack changes, its copy must change too. `IGPHASEHUD.bff` is in `DirPaks.toc` and the `GUI*.bff` packs are in `GuiPaks.toc`; `MenuTextures.bff` and `IGPHASEFX.bff`
are not in any of them.

## How this tool writes packs

Changed files are stored uncompressed (type 0), or compressed like the originals if their group would not fit in the 16 MB buffer. Group sizes are updated. The original packs also store some files uncompressed. All other data is
copied unchanged, in the original order, with new positions.
