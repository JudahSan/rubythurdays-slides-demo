#!/usr/bin/env python3
"""Generate the top-down player dragon (32x32, two wing frames) as PNGs.

Kenney's Pixel Shmup has no dragon, so this draws one in the same style:
dark outline, flat colours, symmetric. Only the left half is drawn here; it is
mirrored for the right. Edit the grids and rerun:

    python3 tools/dragon_sprite.py

Writes mygame/sprites/bango/dragon-0.png and dragon-1.png. No dependencies.
"""
import os
import struct
import zlib

PALETTE = {
    ".": None,
    "o": (43, 34, 66),     # outline
    "b": (196, 72, 140),   # body
    "l": (246, 170, 196),  # belly stripe
    "w": (128, 62, 168),   # wing membrane
    "d": (82, 44, 120),    # wing bone
    "e": (255, 224, 102),  # eye
    "h": (236, 226, 210),  # horn
}

# Left half, 16 columns; column 15 sits next to the centre line.
BODY_TOP = [  # rows 0-9: snout at the top (the dragon flies up the screen)
    "................",
    "................",
    "..............oo",
    ".............obb",
    "............obbb",
    "............oebb",
    "...........hobbb",
    "..........hhoobb",
    ".............obb",
    ".............obb",
]

BODY_BOTTOM = [  # rows 21-31: tail with a spade tip
    ".............obb",
    ".............obb",
    "..............ob",
    "..............ob",
    "..............ob",
    "..............ob",
    ".............oob",
    "............obbb",
    ".............obb",
    "..............oo",
    "................",
]

WINGS_DOWN = [  # rows 10-20: wings spread wide
    "oo..........obbb",
    "odo........obbbl",
    "odwoo.....oobbbl",
    "odwwwoooooodbbbl",
    ".odwwwwwwwwdbbbl",
    ".odwwwwwwwwobbbl",
    "..odwwowwwwobbbl",
    "..odwo.owwwobbbl",
    "...oo...owwobbbl",
    ".........ooobbbl",
    "............obbl",
]

WINGS_UP = [  # rows 10-20: upstroke, wings foreshortened
    "....oo......obbb",
    "....odo....obbbl",
    "....odwoo..obbbl",
    "....odwwwoodbbbl",
    ".....odwwwwdbbbl",
    ".....odwwwwobbbl",
    "......odwowobbbl",
    "......odo.oobbbl",
    ".......o...obbbl",
    "...........obbbl",
    "............obbl",
]


def frame(wings):
    rows = BODY_TOP + wings + BODY_BOTTOM
    assert len(rows) == 32 and all(len(r) == 16 for r in rows), "grid must be 32 rows of 16"
    return [r + r[::-1] for r in rows]


def write_png(path, rows):
    raw = b""
    for row in rows:
        raw += b"\x00"
        for ch in row:
            c = PALETTE[ch]
            raw += bytes(c + (255,)) if c else b"\x00\x00\x00\x00"
    w, h = len(rows[0]), len(rows)

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


if __name__ == "__main__":
    out = os.path.join(os.path.dirname(__file__), "..", "mygame", "sprites", "bango")
    os.makedirs(out, exist_ok=True)
    for i, wings in enumerate([WINGS_DOWN, WINGS_UP]):
        write_png(os.path.join(out, f"dragon-{i}.png"), frame(wings))
    print("wrote", os.path.normpath(out))
