#!/usr/bin/env python3
"""Fails when a built APK or bundle answers one link with more than one component.

Usage: scripts/check_link_targets.py <app.apk|app.aab>   (needs ANDROID_HOME: source scripts/env.sh)

Every VIEW intent filter's data (scheme, host, path) must belong to one activity or activity-alias,
else Android puts its "Open with" chooser in front of the link, listing the app once per component.
Each activity-alias must also come after its target activity, or the APK does not install.
Prints each link with the component that answers it.
"""
import os
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ELEMENT = re.compile(r"^(\s*)E: (\S+)")
ATTRIBUTE = re.compile(r'^(\s*)A: http://schemas.android.com/apk/res/android:(\w+)\([^)]*\)=(?:"([^"]*)"|(\S+))')
PATH_ATTRIBUTES = ("path", "pathPrefix", "pathPattern", "pathAdvancedPattern", "pathSuffix")


def aapt2() -> str:
    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if not sdk:
        sys.exit("check_link_targets: ANDROID_HOME is not set (source scripts/env.sh)")
    tools = Path(sdk) / "build-tools"
    found = sorted(tools.glob("*/aapt2"), key=lambda p: [int(n) for n in re.findall(r"\d+", p.parent.name)])
    if not found:
        sys.exit(f"check_link_targets: no aapt2 under {tools} (source scripts/env.sh)")
    return str(found[-1])


def manifest_tree(artifact: Path) -> str:
    with tempfile.TemporaryDirectory() as tmp:
        apk = artifact
        if artifact.suffix == ".aab":
            # The bundle's manifest is protobuf: repack it as a minimal APK so aapt2 can print it.
            apk = Path(tmp) / "manifest.apk"
            with zipfile.ZipFile(artifact) as bundle, zipfile.ZipFile(apk, "w") as out:
                out.writestr("AndroidManifest.xml", bundle.read("base/manifest/AndroidManifest.xml"))
                out.writestr("resources.pb", bundle.read("base/resources.pb"))
        return subprocess.run([aapt2(), "dump", "xmltree", "--file", "AndroidManifest.xml", str(apk)],
                              check=True, capture_output=True, text=True).stdout


def parse(tree: str) -> list[dict]:
    """The xmltree as nested {tag, attrs, children}, by indentation."""
    root = {"tag": "", "attrs": {}, "children": []}
    stack = [(-1, root)]
    for line in tree.splitlines():
        if m := ELEMENT.match(line):
            depth = len(m.group(1))
            while stack[-1][0] >= depth:
                stack.pop()
            node = {"tag": m.group(2), "attrs": {}, "children": []}
            stack[-1][1]["children"].append(node)
            stack.append((depth, node))
        elif m := ATTRIBUTE.match(line):
            stack[-1][1]["attrs"][m.group(2)] = m.group(3) if m.group(3) is not None else m.group(4)
    return root["children"]


def links(component: dict) -> set[str]:
    """The VIEW links a component answers, as scheme://host/path."""
    found = set()
    for intent_filter in (c for c in component["children"] if c["tag"] == "intent-filter"):
        actions = {c["attrs"].get("name") for c in intent_filter["children"] if c["tag"] == "action"}
        if "android.intent.action.VIEW" not in actions:
            continue
        data = [c["attrs"] for c in intent_filter["children"] if c["tag"] == "data"]
        schemes = [d["scheme"] for d in data if "scheme" in d] or [""]
        hosts = [d["host"] for d in data if "host" in d] or [""]
        paths = [f"{k}={d[k]}" for d in data for k in PATH_ATTRIBUTES if k in d] or [""]
        found |= {f"{s}://{h}/{p}" for s in schemes for h in hosts for p in paths}
    return found


def main() -> int:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    nodes = parse(manifest_tree(Path(sys.argv[1])))
    application = next(c for n in nodes for c in n["children"] if c["tag"] == "application")
    problems, answered_by, declared = [], {}, set()
    for component in application["children"]:
        if component["tag"] not in ("activity", "activity-alias"):
            continue
        name = component["attrs"].get("name", "?")
        target = component["attrs"].get("targetActivity")
        if target and target not in declared:
            problems.append(f"{name} comes before its target activity {target}")
        declared.add(name)
        for link in links(component):
            answered_by.setdefault(link, []).append(name)
    for link, components in sorted(answered_by.items()):
        print(f"{link} -> {', '.join(components)}")
        if len(components) > 1:
            problems.append(f"{link} is answered by {len(components)} components: Android shows a chooser")
    for problem in problems:
        print(f"LINK TARGETS: {problem}", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
