"""What an engine game declares and nothing uses: functions, constants and texts.

    python3 scripts/engine_unused.py engine/<game>

Prints three lists: functions and constants nothing names, those only the tests name, and
the text keys of `game/texts.gd` no code asks for. A hint, not a verdict: names are matched
as words, so a name shared by two scripts counts as used. A function or a text key counts as
used when the code builds its name from a prefix or a suffix.
Always exits 0: read each one before deleting it. Stdlib only.
"""

import re
import sys
from collections import Counter
from pathlib import Path

ENGINE_CALLS = {
    "_ready", "_process", "_physics_process", "_init", "_initialize", "_draw", "_input",
    "_gui_input", "_unhandled_input", "_notification", "_enter_tree", "_exit_tree", "_to_string",
}  # fmt: skip
DECLARED = re.compile(r"^(?:static )?func (\w+)\(|^const ([A-Z0-9_]+)\b", re.M)


def scripts_of(project: Path) -> dict[str, str]:
    """`{path in the project: source}` of the game's scripts, without the shared core or the export."""
    paths = (p.relative_to(project) for p in project.rglob("*.gd"))
    own = (p for p in paths if not {"addons", "android", ".godot"} & set(p.parts))
    return {p.as_posix(): (project / p).read_text(encoding="utf-8") for p in own}


def composed(code: str) -> tuple[tuple[str, ...], tuple[str, ...]]:
    """The prefixes and suffixes the code builds names with: `"map_" + id`, `"%s_short"`."""
    prefixes = tuple(re.findall(r'"([a-z0-9_]*[a-z0-9]_)(?:"|%[sd])', code))
    suffixes = tuple(re.findall(r'"(?:%[sd])?(_[a-z0-9_]*[a-z0-9])"', code))
    return prefixes, suffixes


def unused_names(scripts: dict[str, str]) -> tuple[list[str], list[str]]:
    """Functions and constants named only where they are declared: (nowhere else, tests only)."""
    game = {p: s for p, s in scripts.items() if not p.startswith("tests/")}
    code = "\n".join(game.values())
    named = Counter(re.findall(r"\w+", code))
    prefixes, suffixes = composed(code)
    in_tests = set(
        re.findall(r"\w+", "\n".join(s for p, s in scripts.items() if p not in game))
    )
    nowhere, tests_only = [], []
    for path, source in game.items():
        if path.startswith("tools/") or path.endswith("staging.gd"):
            continue
        for match in DECLARED.finditer(source):
            name = match[1] or match[2]
            if name in ENGINE_CALLS or named[name] > 1:
                continue
            if name.startswith(prefixes) or name.endswith(suffixes):
                continue
            line = source.count("\n", 0, match.start()) + 1
            (tests_only if name in in_tests else nowhere).append(f"{path}:{line} {name}")
    return sorted(nowhere), sorted(tests_only)


def unused_texts(scripts: dict[str, str]) -> list[str]:
    """Spanish text keys no code names, whole or by a part it composes."""
    texts = scripts.get("game/texts.gd", "")
    start, end = texts.find('"es": {'), texts.find('"en": {')
    if start < 0:
        return []
    spanish = texts[start : end if end > start else None]
    keys = set(re.findall(r'(?:^|[\s,{])"([a-z0-9_]+)":\s*(?:"|\[)', spanish))
    code = "\n".join(s for p, s in scripts.items() if not p.startswith("tests/"))
    whole = set(re.findall(r'"([a-z0-9_]+)"(?!\s*:\s*["\[])', code))
    prefixes, suffixes = composed(code)

    def used(key: str) -> bool:
        base = re.sub(r"_\d+$", "", key)
        return (
            key in whole
            or base in whole
            or key.startswith(prefixes)
            or key.endswith(suffixes)
            or base.endswith(suffixes)
        )

    return sorted(k for k in keys if not used(k))


def main() -> None:
    if len(sys.argv) != 2 or not (Path(sys.argv[1]) / "project.godot").is_file():
        sys.exit("usage: python3 scripts/engine_unused.py engine/<game>")
    scripts = scripts_of(Path(sys.argv[1]))
    nowhere, tests_only = unused_names(scripts)
    for title, found in (
        ("Named nowhere else", nowhere),
        ("Named only in the tests", tests_only),
        ("Texts no code asks for", unused_texts(scripts)),
    ):
        print(f"{title}: {len(found)}")
        for item in found:
            print(f"  {item}")


if __name__ == "__main__":
    main()
