#!/usr/bin/env bash

# Authors: Copyright (C) 2026 Bouteiller [a2n] Alan <a2n.dev@pm.me>
# Created: 2026-12-30
# Licensed MIT

# pick a screen pixel, copy its hex color, and create a matching notification icon
coords=$(slurp -p -f '%x,%y') || exit 0
[[ $coords =~ ^-?[0-9]+,-?[0-9]+$ ]] || exit 0

runtime_dir=${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}
icon_file="$runtime_dir/color-picker-${UID}.png"

# python is only here to generate the icon for the notification
hex=$(grim -g "${coords} 1x1" -t ppm - | python3 -c '
import struct
import sys
import zlib

# Read the binary PPM header, ignoring comments and arbitrary whitespace.
data = sys.stdin.buffer.read()
i = 0
tokens = []
while len(tokens) < 4:
    while i < len(data) and data[i] in b" \t\r\n":
        i += 1
    if i < len(data) and data[i] == ord("#"):
        while i < len(data) and data[i] not in b"\r\n":
            i += 1
        continue
    start = i
    while i < len(data) and data[i] not in b" \t\r\n":
        i += 1
    if start == i:
        raise SystemExit("Invalid PPM screenshot")
    tokens.append(data[start:i])

magic, width, height, maxval = tokens
if magic != b"P6" or int(width) < 1 or int(height) < 1 or int(maxval) != 255:
    raise SystemExit("Unexpected PPM screenshot format")
# Consume the whitespace separating the header from binary pixel data.
if data[i:i + 2] == b"\r\n":
    i += 2
else:
    i += 1
rgb = data[i:i + 3]
if len(rgb) != 3:
    raise SystemExit("Screenshot did not contain a complete pixel")

hex_color = "#" + "".join(f"{channel:02X}" for channel in rgb)
size = 48
scanline = b"\0" + rgb * size
raw = scanline * size

def png_chunk(kind, payload):
    body = kind + payload
    return struct.pack(">I", len(payload)) + body + struct.pack(">I", zlib.crc32(body) & 0xFFFFFFFF)

png = (
    b"\x89PNG\r\n\x1a\n"
    + png_chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
    + png_chunk(b"IDAT", zlib.compress(raw))
    + png_chunk(b"IEND", b"")
)
with open(sys.argv[1], "wb") as icon:
    icon.write(png)
print(hex_color)
' "$icon_file") || exit 1

[[ $hex =~ ^#[[:xdigit:]]{6}$ ]] || exit 1
printf '%s\n' "$hex" | wl-copy
notify-send --app-name="Color Picker" --icon="$icon_file" "$hex"
