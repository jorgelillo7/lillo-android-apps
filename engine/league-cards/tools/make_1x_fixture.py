"""Writes tests/fixtures/league-1x.preferences_pb: a League Cards 1.x save as Android's DataStore
writes it (a protobuf PreferenceMap with the JSON under "state"), the JSON being the one 1.x's
StoredStateTest pins as what the released app wrote. Also league-1x-corrupt.preferences_pb.

Usage (repo root): python3 engine/league-cards/tools/make_1x_fixture.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REPO = ROOT.parent.parent
TEST = REPO / "apps/league-cards/app/src/test/kotlin/com/jorgelillo/leaguecards/data/StoredStateTest.kt"


def varint(n: int) -> bytes:
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        out.append(b | (0x80 if n else 0))
        if not n:
            return bytes(out)


def field(number: int, payload: bytes) -> bytes:
    return varint(number << 3 | 2) + varint(len(payload)) + payload


def main() -> None:
    state = re.search(r'val stored = """(.*?)"""', TEST.read_text(), re.S).group(1).strip()
    value = field(5, state.encode())                           # Value.string
    entry = field(1, b"state") + field(2, value)                # map entry: key, value
    other = field(1, b"theme") + field(2, field(5, b"dark"))    # another preference, to skip
    out = ROOT / "tests/fixtures"
    out.mkdir(parents=True, exist_ok=True)
    (out / "league-1x.preferences_pb").write_bytes(field(1, other) + field(1, entry))
    (out / "league-1x-corrupt.preferences_pb").write_bytes(field(1, entry)[:40] + b"\xff\xff\xff")


if __name__ == "__main__":
    main()
