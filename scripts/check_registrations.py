"""Every app folder is registered everywhere the repo lists apps, and no list names a gone one.

    python3 scripts/check_registrations.py

An app is a folder matched by one of KINDS below: a Compose app or a web wrapper under `apps/`, or
an engine game under `engine/`. A new kind of app (another engine, a third folder) is one more
entry there; a folder is of the first kind whose marker it holds. For each app it checks:

- its own files (README, OPERATIONS, DESIGN, release notes, smoke test, store listing);
- each of its Gradle modules is included in `settings.gradle.kts`;
- it is a choice of the Release workflow's `app` input;
- the root README, `docs/README.md`, `CLAUDE.md` and `openspec/project.md` mention it, and it
  has a folder of specs.

And the other way: every `apps:`/`engine:` include and every Release choice is an app folder.
Exits 1 naming each miss. Stdlib only.
"""

import re
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


@dataclass(frozen=True)
class Kind:
    """One kind of app: where its folders live and what each must hold."""

    name: str
    folder: str
    marker: str
    """A file whose presence makes a folder under `folder` an app of this kind."""
    files: tuple[str, ...]
    """Paths each app must have, relative to its folder."""
    modules: tuple[str, ...]
    """Subfolders that are Gradle modules, when they exist (each needs its include)."""
    required_modules: tuple[str, ...]


KINDS = (
    # A Trusted Web Activity over a page that lives elsewhere: it has no rules of its own, so no
    # domain module, and no start-up of its own for a baseline profile to speed up.
    Kind(
        name="web wrapper",
        folder="apps",
        marker="app/src/main/res/values/web_page.xml",
        files=(
            "README.md",
            "OPERATIONS.md",
            "DESIGN.md",
            "release-notes.md",
            "tools/smoke_test.sh",
            "app/build.gradle.kts",
            "app/proguard-rules.pro",
            "app/src/main/play/listings/en-US/title.txt",
            "app/src/main/play/listings/es-ES/title.txt",
            "app/src/main/play/release-notes/en-US/default.txt",
            "app/src/main/play/release-notes/es-ES/default.txt",
        ),
        modules=("app",),
        required_modules=("app",),
    ),
    Kind(
        name="Compose app",
        folder="apps",
        marker="app/build.gradle.kts",
        files=(
            "README.md",
            "OPERATIONS.md",
            "DESIGN.md",
            "release-notes.md",
            "tools/smoke_test.sh",
            "app/proguard-rules.pro",
            "app/src/main/play/listings/en-US/title.txt",
            "app/src/main/play/listings/es-ES/title.txt",
            "app/src/main/play/release-notes/en-US/default.txt",
            "app/src/main/play/release-notes/es-ES/default.txt",
        ),
        modules=("app", "domain", "baselineprofile"),
        required_modules=("app", "domain", "baselineprofile"),
    ),
    Kind(
        name="engine game",
        folder="engine",
        marker="export_presets.cfg",
        files=(
            "README.md",
            "OPERATIONS.md",
            "DESIGN.md",
            "release-notes.md",
            "project.godot",
            "tools/smoke_test.sh",
            "play/build.gradle.kts",
            "play/src/main/play/listings/en-US/title.txt",
            "play/src/main/play/listings/es-ES/title.txt",
            "play/src/main/play/release-notes/en-US/default.txt",
            "play/src/main/play/release-notes/es-ES/default.txt",
        ),
        modules=("play",),
        required_modules=("play",),
    ),
)

INCLUDE = re.compile(r'^\s*include\(\s*"(:[^"]+)"\s*\)', re.M)


def apps() -> dict[str, tuple[Kind, Path]]:
    """`{name: (kind, folder)}` for every app folder in the repo."""
    found: dict[str, tuple[Kind, Path]] = {}
    for kind in KINDS:
        for marker in sorted((ROOT / kind.folder).glob(f"*/{kind.marker}")):
            folder = ROOT / kind.folder / marker.relative_to(ROOT / kind.folder).parts[0]
            found.setdefault(folder.name, (kind, folder))
    return found


def release_choices() -> list[str]:
    """The Release workflow's `app` options."""
    text = (ROOT / ".github/workflows/release.yml").read_text()
    match = re.search(r"\n\s+app:\n(?:.*\n)*?\s+options:\s*\[([^\]]*)\]", text)
    if not match:
        sys.exit("release.yml: no `app` input with an options list")
    return [o.strip() for o in match.group(1).split(",") if o.strip()]


def problems() -> list[str]:
    found = apps()
    out: list[str] = []
    includes = set(INCLUDE.findall((ROOT / "settings.gradle.kts").read_text()))
    choices = release_choices()
    docs = {
        "README.md": (ROOT / "README.md").read_text(),
        "docs/README.md": (ROOT / "docs/README.md").read_text(),
        "CLAUDE.md": (ROOT / "CLAUDE.md").read_text(),
        "openspec/project.md": (ROOT / "openspec/project.md").read_text(),
    }

    for name, (kind, folder) in sorted(found.items()):
        where = f"{kind.folder}/{name}"
        for rel in kind.files:
            if not (folder / rel).exists():
                out.append(f"{where}: missing {rel}")
        for module in kind.modules:
            path = f":{kind.folder}:{name}:{module}"
            exists = (folder / module / "build.gradle.kts").exists()
            if module in kind.required_modules and not exists:
                out.append(f"{where}: missing the {module}/ module")
            if exists and path not in includes:
                out.append(f'settings.gradle.kts: no include("{path}")')
        if name not in choices:
            out.append(f".github/workflows/release.yml: {name} is not an `app` choice")
        if f"`{where}`" not in docs["README.md"] and f"`{where}/`" not in docs["README.md"]:
            out.append(f"README.md: no row naming `{where}`")
        if f"../{where}/" not in docs["docs/README.md"]:
            out.append(f"docs/README.md: no link into ../{where}/")
        if f"`{name}`" not in docs["CLAUDE.md"]:
            out.append(f"CLAUDE.md: `{name}` is not in the apps list")
        if f"| `{name}`" not in docs["openspec/project.md"]:
            out.append(f"openspec/project.md: no row for `{name}`")
        if not (ROOT / "openspec/specs" / name).is_dir():
            out.append(f"openspec/specs/{name}/: missing")

    for choice in choices:
        if choice not in found:
            out.append(f".github/workflows/release.yml: `app` choice {choice} has no app folder")
    for path in sorted(includes):
        parts = path.strip(":").split(":")
        if any(parts[0] == kind.folder for kind in KINDS) and parts[1] not in found:
            out.append(f'settings.gradle.kts: include("{path}") names no app folder')
    return out


def main() -> int:
    found = problems()
    for line in found:
        print(line)
    if found:
        print(f"\n{len(found)} registration(s) missing: docs/adding-a-new-app.md lists each place.")
        return 1
    print(f"{len(apps())} apps, each registered everywhere.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
