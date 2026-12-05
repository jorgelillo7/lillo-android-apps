#!/usr/bin/env python3
"""Fail when an app's App Link path on jorgelillo7.github.io could catch another page.

    python3 scripts/check_app_links.py

Every app verifies the whole domain in /.well-known/assetlinks.json, so Android hands an app
every link whose path starts with its `pathPrefix`. A prefix without the closing slash ("/p")
also takes /privacy/<app>/ and opens the game instead of the policy. Each prefix must be one
folder ending in "/", and no two apps may share one. Reads the Kotlin apps' manifests and the
engine games' Android export plugins (`WEB_PATH`).
"""

import re
import sys
from pathlib import Path

HOST = "jorgelillo7.github.io"
ROOT = Path(__file__).resolve().parent.parent
FOLDER = re.compile(r"^/[a-z0-9-]+/$")


def manifest_prefixes(path: Path) -> list[str]:
    """The pathPrefix values of the intent filters that name HOST.

    A filter on HOST with no pathPrefix, or with any other path attribute, would take more than
    one folder, so it is reported as the prefix "(none)" or the attribute itself, which fail.
    """
    found = []
    for block in re.findall(r"<intent-filter.*?</intent-filter>", path.read_text(), re.S):
        if HOST not in block:
            continue
        prefixes = re.findall(r'android:pathPrefix="([^"]*)"', block)
        others = re.findall(r'android:(path|pathPattern|pathAdvancedPattern|pathSuffix)="', block)
        found += prefixes + [f"({name})" for name in others]
        if not prefixes and not others:
            found.append("(none)")
    return found


def engine_prefixes(path: Path) -> list[str]:
    """The WEB_PATH of an engine game's Android export plugin."""
    return re.findall(r'const WEB_PATH\s*:?=\s*"([^"]*)"', path.read_text())


def main() -> int:
    owners: dict[str, list[str]] = {}
    for manifest in sorted(ROOT.glob("apps/*/app/src/main/AndroidManifest.xml")):
        for prefix in manifest_prefixes(manifest):
            owners.setdefault(prefix, []).append(manifest.relative_to(ROOT).parts[1])
    for plugin in sorted(ROOT.glob("engine/*/addons/*/android_export.gd")):
        for prefix in engine_prefixes(plugin):
            owners.setdefault(prefix, []).append(plugin.relative_to(ROOT).parts[1])

    errors = [f"{prefix!r} ({', '.join(apps)}): must be one folder ending in '/'"
              for prefix, apps in owners.items() if not FOLDER.match(prefix)]
    errors += [f"{prefix!r} is claimed by {', '.join(apps)}"
               for prefix, apps in owners.items() if len(apps) > 1]
    for error in errors:
        print(f"App Link path {error}", file=sys.stderr)
    if not errors:
        print(f"App Links: {len(owners)} paths, each its own folder")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
