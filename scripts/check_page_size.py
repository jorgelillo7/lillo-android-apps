#!/usr/bin/env python3
"""Fails when a bundle or APK carries a 64-bit native library that does not support 16 KB pages.

Google Play refuses updates without 16 KB page support from 1 February 2027 (apps targeting
API 35+). Every `.so` under an arm64-v8a or x86_64 lib folder must have each LOAD segment aligned
to at least 16384 bytes. Prints one line per library; exits 1 naming the ones that fail. A bundle
with no 64-bit libraries passes.

  python3 scripts/check_page_size.py <app.aab|app.apk>
"""

import struct
import sys
import zipfile

PAGE = 16384
ABIS = ("arm64-v8a", "x86_64")
PT_LOAD = 1


def load_alignments(elf: bytes) -> list[int]:
    """The p_align of every PT_LOAD segment of a little-endian ELF64 file."""
    if elf[:4] != b"\x7fELF" or elf[4] != 2 or elf[5] != 1:
        raise ValueError("not a little-endian ELF64 file")
    phoff, = struct.unpack_from("<Q", elf, 0x20)
    phentsize, phnum = struct.unpack_from("<HH", elf, 0x36)
    aligns = []
    for i in range(phnum):
        base = phoff + i * phentsize
        p_type, = struct.unpack_from("<I", elf, base)
        if p_type == PT_LOAD:
            p_align, = struct.unpack_from("<Q", elf, base + 0x30)
            aligns.append(p_align)
    return aligns


def main(path: str) -> int:
    failing = []
    with zipfile.ZipFile(path) as archive:
        libs = [n for n in archive.namelist()
                if n.endswith(".so") and any(f"lib/{abi}/" in n for abi in ABIS)]
        for name in sorted(libs):
            aligns = load_alignments(archive.read(name))
            ok = bool(aligns) and min(aligns) >= PAGE
            print(f"{'ok  ' if ok else 'FAIL'} {name} (LOAD align {min(aligns) if aligns else 'none'})")
            if not ok:
                failing.append(name)
    if not libs:
        print("no 64-bit native libraries")
    if failing:
        print(f"{len(failing)} librar{'y' if len(failing) == 1 else 'ies'} without 16 KB page support: "
              "Play refuses the update from 1 Feb 2027 (docs/publishing-on-google-play.md)")
        return 1
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    sys.exit(main(sys.argv[1]))
