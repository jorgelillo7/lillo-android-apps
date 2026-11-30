#!/usr/bin/env python3
"""Generates an illustration with Gemini's image models, for game art and store graphics.

Usage:
    .venv/bin/python scripts/gemini_image.py OUT.png "prompt" [--ref IMG ...] [--model M]
        [--aspect 1:1|3:4|4:3|9:16|16:9] [--transparent [--key green|magenta]]

Writes OUT.png and OUT.prompt.txt (the model, the prompt and the references, so an image can be
made again or varied). Reference images steer the style and the characters: pass an approved
image to keep a set consistent. --transparent asks for a flat chroma background and keys it out to
alpha: green by default, magenta (--key magenta) for subjects that are green themselves.

The API key never touches a file: it comes from GEMINI_API_KEY when set, else it is read into
memory from Secret Manager (secret LILLO_GEMINI_SECRET, default "be-water-secrets" in project
LILLO_GEMINI_PROJECT, default "be-water-app", field "gemini_api_key_paid"), which needs
`gcloud auth login`. Image generation is billed per image.
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import subprocess
import sys
import urllib.request
from pathlib import Path

API = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
DEFAULT_MODEL = "gemini-3-pro-image"


def api_key() -> str:
    """The Gemini key, from the environment or Secret Manager; never written anywhere."""
    if os.environ.get("GEMINI_API_KEY"):
        return os.environ["GEMINI_API_KEY"]
    secret = os.environ.get("LILLO_GEMINI_SECRET", "be-water-secrets")
    project = os.environ.get("LILLO_GEMINI_PROJECT", "be-water-app")
    raw = subprocess.run(
        ["gcloud", "secrets", "versions", "access", "latest", f"--secret={secret}", f"--project={project}"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    return json.loads(raw)["gemini_api_key_paid"]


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
    if args.transparent:
        prompt += f" Isolated on a perfectly flat, uniform {KEYS[args.key]} background, no shadow on the background, no other {args.key} anywhere."
    data = generate(prompt, args.ref, args.model, args.aspect)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    from io import BytesIO

    from PIL import Image

    Image.open(BytesIO(data)).save(args.out)
    if args.transparent:
        key_out(args.out, args.key)
    record = [f"model: {args.model}", f"aspect: {args.aspect or 'default'}", f"transparent: {args.transparent} ({args.key})"]
    record += [f"ref: {ref}" for ref in args.ref]
    record += ["", args.prompt]
    args.out.with_suffix(".prompt.txt").write_text("\n".join(record) + "\n")
    print(args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
