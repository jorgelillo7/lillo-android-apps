#!/usr/bin/env python3
"""Generates an illustration with Gemini's image models, for game art and store graphics.

Usage:
    .venv/bin/python scripts/gemini_image.py OUT.png "prompt" [--ref IMG ...] [--model M]
        [--aspect 1:1|3:4|4:3|9:16|16:9] [--transparent [--key green|magenta]]

Writes OUT.png and OUT.prompt.txt (the model, the prompt and the references, so an image can be
made again or varied). Reference images steer the style and the characters: pass an approved
image to keep a set consistent. --transparent asks for a flat chroma background and keys it out to
alpha: green by default, magenta (--key magenta) for subjects that are green themselves.

The default model, gemini-nano-banana-3, goes through the Interactions API: with --transparent it
returns a real alpha channel (nothing is keyed out, so --key is ignored), and its token use, which
is what it is billed by, is printed and written to OUT.prompt.txt. --model gemini-3-pro-image
uses the older generateContent model, which keys a chroma background out instead. Wrappers do not
forward --model: set LILLO_GEMINI_IMAGE_MODEL=gemini-3-pro-image to run any of them on the older
model, e.g. to redraw one piece of a set first drawn with it.

The API key never touches a file: it comes from GEMINI_API_KEY when set, else from this Mac's
Keychain (service LILLO_GEMINI_KEYCHAIN, default "lillo-gemini-android"). That key belongs to the
Android project (lilloapps-play-publishing), with a daily cap per image model, so Android's
Gemini spend is billed and metered apart from the other repos. gemini-3-pro-image is billed per
image; gemini-nano-banana-3 by tokens.
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

API = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
INTERACTIONS = "https://generativelanguage.googleapis.com/v1beta/interactions"
INTERACTIONS_REVISION = "2026-05-20"
DEFAULT_MODEL = os.environ.get("LILLO_GEMINI_IMAGE_MODEL", "gemini-nano-banana-3")
# Models served by the Interactions API, with native transparent output.
NATIVE_ALPHA = ("gemini-nano-banana-3",)


def api_key() -> str:
    """The Gemini key, from the environment or the Keychain; never written anywhere."""
    if os.environ.get("GEMINI_API_KEY"):
        return os.environ["GEMINI_API_KEY"]
    service = os.environ.get("LILLO_GEMINI_KEYCHAIN", "lillo-gemini-android")
    return subprocess.run(
        ["security", "find-generic-password", "-s", service, "-w"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()


def generate(prompt: str, refs: list[Path], model: str, aspect: str | None) -> bytes:
    """The first image Gemini returns for `prompt` and the reference images, as PNG/JPEG bytes."""
    parts: list[dict] = [{"text": prompt}]
    for ref in refs:
        mime = "image/png" if ref.suffix.lower() == ".png" else "image/jpeg"
        parts.append({"inline_data": {"mime_type": mime, "data": base64.b64encode(ref.read_bytes()).decode()}})
    config: dict = {"responseModalities": ["IMAGE"]}
    if aspect:
        config["imageConfig"] = {"aspectRatio": aspect}
    body = json.dumps({"contents": [{"parts": parts}], "generationConfig": config}).encode()
    request = urllib.request.Request(
        API.format(model=model),
        data=body,
        headers={"Content-Type": "application/json", "x-goog-api-key": api_key()},
    )
    with urllib.request.urlopen(request, timeout=300) as response:
        answer = json.load(response)
    for candidate in answer.get("candidates", []):
        for part in candidate.get("content", {}).get("parts", []):
            data = part.get("inline_data") or part.get("inlineData")
            if data:
                return base64.b64decode(data["data"])
    raise SystemExit(f"No image in the answer: {json.dumps(answer)[:500]}")


def _image_in(node) -> str | None:
    """The first base64 image found anywhere in an Interactions answer."""
    if isinstance(node, dict):
        if node.get("type") == "image" and isinstance(node.get("data"), str):
            return node["data"]
        node = list(node.values())
    if isinstance(node, list):
        for child in node:
            found = _image_in(child)
            if found:
                return found
    return None


def generate_native(prompt: str, refs: list[Path], model: str, aspect: str | None, transparent: bool) -> tuple[bytes, dict]:
    """The image a NATIVE_ALPHA model returns, with alpha when `transparent`, and the answer's token usage."""
    parts: list[dict] = [{"type": "text", "text": prompt}]
    for ref in refs:
        mime = "image/png" if ref.suffix.lower() == ".png" else "image/jpeg"
        parts.append({"type": "image", "mime_type": mime, "data": base64.b64encode(ref.read_bytes()).decode()})
    form: dict = {"type": "image", "mime_type": "image/png"}
    if transparent:
        form["background"] = "transparent"
    if aspect:
        form["aspect_ratio"] = aspect
    request = urllib.request.Request(
        INTERACTIONS,
        data=json.dumps({"model": model, "input": parts, "response_format": form}).encode(),
        headers={"Content-Type": "application/json", "x-goog-api-key": api_key(), "Api-Revision": INTERACTIONS_REVISION},
    )
    try:
        with urllib.request.urlopen(request, timeout=300) as response:
            answer = json.load(response)
    except urllib.error.HTTPError as error:
        raise SystemExit(f"HTTP {error.code}: {error.read().decode()[:500]}")
    data = _image_in(answer)
    if not data:
        raise SystemExit(f"No image in the answer: {json.dumps(answer)[:500]}")
    return base64.b64decode(data), answer.get("usage", {})


KEYS = {"green": "pure chroma green (#00FF00)", "magenta": "pure magenta (#FF00FF)"}


def key_out(path: Path, key: str) -> None:
    """Turns the flat chroma background asked for with --transparent into alpha, softening the edge."""
    from PIL import Image

    image = Image.open(path).convert("RGBA")
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, _ = pixels[x, y]
            strength = g - max(r, b) if key == "green" else min(r, b) - g
            if strength > 60:
                pixels[x, y] = (r, g, b, 0)
            elif strength > 25:
                if key == "green":
                    pixels[x, y] = (r, min(g, max(r, b) + 10), b, int(255 * (60 - strength) / 35))
                else:
                    pixels[x, y] = (min(r, g + 10), g, min(b, g + 10), int(255 * (60 - strength) / 35))
    image.save(path)


def recorded(ref: Path) -> str:
    """A reference as the prompt file names it: its path inside the repository it is in (a
    worktree counts), or its file name alone when it is outside one. Never a path of this machine."""
    whole = ref.resolve()
    for folder in whole.parents:
        if (folder / ".git").exists():
            return whole.relative_to(folder).as_posix()
    return whole.name


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("out", type=Path)
    parser.add_argument("prompt")
    parser.add_argument("--ref", type=Path, action="append", default=[])
    parser.add_argument("--model", default=DEFAULT_MODEL)
    parser.add_argument("--aspect")
    parser.add_argument("--transparent", action="store_true")
    parser.add_argument("--key", choices=sorted(KEYS), default="green")
    args = parser.parse_args()
    prompt = args.prompt
    native = args.model in NATIVE_ALPHA
    usage: dict = {}
    if native:
        data, usage = generate_native(prompt, args.ref, args.model, args.aspect, args.transparent)
    elif args.transparent:
        prompt += f" Isolated on a perfectly flat, uniform {KEYS[args.key]} background, no shadow on the background, no other {args.key} anywhere."
    if not native:
        data = generate(prompt, args.ref, args.model, args.aspect)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    from io import BytesIO

    from PIL import Image

    Image.open(BytesIO(data)).save(args.out)
    if args.transparent and not native:
        key_out(args.out, args.key)
    how = "native alpha" if native else args.key
    record = [f"model: {args.model}", f"aspect: {args.aspect or 'default'}", f"transparent: {args.transparent} ({how})"]
    if usage:
        tokens = f"tokens: {usage.get('total_output_tokens', '?')} image, {usage.get('total_thought_tokens', '?')} thought, {usage.get('total_input_tokens', '?')} input"
        record.append(tokens)
        print(tokens)
    record += [f"ref: {recorded(ref)}" for ref in args.ref]
    record += ["", args.prompt]
    args.out.with_suffix(".prompt.txt").write_text("\n".join(record) + "\n")
    print(args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
