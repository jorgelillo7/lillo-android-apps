#!/usr/bin/env python3
"""Picks the days capture_store_screenshots.sh moves the emulator's clock to, from the published feed.

    python3 apps/stadium-events/tools/capture_days.py [events.json] [--today YYYY-MM-DD]

Prints five clock settings (MMDDhhmmYYYY, 10:00) on one line: the eve of a match with its day and
kick-off fixed, that match's day, a day with nothing on it or the next, the eve of a match whose day
is not fixed yet, and the eve of a final (of a concert when the feed has no final). Exits 1 naming
what the feed lacks. An answer follows the app's own rule (`Jaleo.on`): a fixed date beats a maybe,
then the biggest event wins. Standard library only.
"""

import argparse
import json
import sys
import urllib.request
from datetime import date, timedelta
from pathlib import Path

FEED_URL = "https://jorgelillo7.github.io/stadium/events.json"
ONE_DAY = timedelta(days=1)
# How far past the first match a quiet day is looked for.
CALM_SEARCH_DAYS = 60


def answer(events: list[dict], day: date) -> dict | None:
    """The event the app answers with on [day], or None on a quiet day."""
    that_day = [e for e in events if day.isoformat() in e["days"]]
    return min(that_day, key=lambda e: (e.get("either", False), e.get("level") != "max"), default=None)


def first_day(events: list[dict], today: date, wanted) -> date | None:
    """The first day after [today] whose answer is a [wanted] event."""
    days = sorted({date.fromisoformat(d) for e in events if wanted(e) for d in e["days"]})
    return next((d for d in days if d > today and wanted(answer(events, d))), None)


def pick(events: list[dict], today: date) -> dict[str, date | None]:
    match = first_day(
        events, today, lambda e: e["kind"] == "match" and not e.get("either") and bool(e.get("time"))
    )
    maybe = first_day(events, today, lambda e: bool(e.get("either")))
    big = first_day(events, today, lambda e: e["kind"] == "final") or first_day(
        events, today, lambda e: e["kind"] == "concert"
    )
    start = match or today
    calm = next(
        (
            day
            for day in (start + ONE_DAY * n for n in range(1, CALM_SEARCH_DAYS))
            if not answer(events, day) and not answer(events, day + ONE_DAY)
        ),
        None,
    )
    return {
        "a match with its day and time fixed": match and match - ONE_DAY,
        "that match's day": match,
        "two quiet days in a row": calm,
        "a match with its day not fixed": maybe and maybe - ONE_DAY,
        "a final or a concert": big and big - ONE_DAY,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("feed", nargs="?", help="a local events.json instead of the published one")
    parser.add_argument("--today", type=date.fromisoformat, default=date.today())
    args = parser.parse_args()
    if args.feed:
        text = Path(args.feed).read_text()
    else:
        with urllib.request.urlopen(FEED_URL, timeout=30) as response:
            text = response.read().decode()
    days = pick(json.loads(text)["events"], args.today)
    missing = [what for what, day in days.items() if day is None]
    if missing:
        print(f"The feed lacks, after {args.today}: {'; '.join(missing)}", file=sys.stderr)
        return 1
    print(*(day.strftime("%m%d1000%Y") for day in days.values()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
