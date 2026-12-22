#!/usr/bin/env python3
"""Android vitals of every app on Google Play, as Markdown tables.

Reads the Play Developer Reporting API with the same service account as play_status.py: the
user-perceived crash, ANR, low-memory-kill, slow-start and slow-frame rates over the last 28 days,
next to Google's bad-behaviour thresholds. Apps with too few users get no data from Google ("—").
A second table has the two memory metrics Play acts on from 15 February 2027 (anonymous RSS + swap,
and bitmaps: the 90th percentile by the app's state and the phone's RAM, the highest day of the last 7). `--devices` also lists, per app, the phone models with the most slow frames: where a "it lags on
my phone" report can be checked.

  .venv/bin/python scripts/play_vitals.py [--devices]
"""

import sys
from datetime import date, timedelta

import requests

from play_status import credentials, repo_apps

API = "https://playdeveloperreporting.googleapis.com/v1beta1/apps/"
SCOPE = ["https://www.googleapis.com/auth/playdeveloperreporting"]

# (column, metric set, metric, Google's overall bad-behaviour threshold or None, extra dimensions)
METRICS = [
    ("Crashes", "crashRateMetricSet", "userPerceivedCrashRate28dUserWeighted", 0.0109, []),
    ("ANRs", "anrRateMetricSet", "userPerceivedAnrRate28dUserWeighted", 0.0047, []),
    ("Low-memory kills", "lmkRateMetricSet", "userPerceivedLmkRate28dUserWeighted", None, []),
    ("Slow cold starts", "slowStartRateMetricSet", "slowStartRate28dUserWeighted", None, ["startType"]),
    ("Slow frames (<30 fps)", "slowRenderingRateMetricSet", "slowRenderingRate30Fps28dUserWeighted", None, []),
]
SLOW_FRAMES = METRICS[-1]

# (column, metric set, metric). Play judges the daily 90th percentile over a rolling 7 days, per app state
# and, for RSS + swap, per RAM tier: https://support.google.com/googleplay/android-developer/answer/18852573
MEMORY = [
    ("RSS + swap, P90", "anonRssAndSwapMemoryUsageMetricSet", "anonRssAndSwapMemoryUsageP90"),
    ("Bitmaps, P90", "bitmapMemoryUsageMetricSet", "bitmapMemoryUsageP90"),
]
MEMORY_DIMENSIONS = ["appState", "deviceRamBucket"]
MEMORY_DAYS = 7
WORST_DEVICES = 8


def latest_day(session, package, metric_set):
    """Last full day with data: the API's daily freshness is an exclusive end."""
    info = session.get(API + package + "/" + metric_set).json()
    for freshness in info.get("freshnessInfo", {}).get("freshnesses", []):
        if freshness["aggregationPeriod"] == "DAILY":
            end = freshness["latestEndTime"]
            return date(end["year"], end["month"], end["day"]) - timedelta(days=1)
    return None


def query(session, package, metric_set, metric, dimensions, days=1):
    """{dimension values or "": value} of [metric]: the highest daily one of the last [days] days of data.

    One day is enough for a 28-day metric, which carries its own window.
    """
    last = latest_day(session, package, metric_set)
    if last is None:
        return {}
    day = last - timedelta(days=days - 1)
    end = last + timedelta(days=1)
    tz = {"id": "America/Los_Angeles"}
    body = {
        "timelineSpec": {
            "aggregationPeriod": "DAILY",
            "startTime": {"year": day.year, "month": day.month, "day": day.day, "timeZone": tz},
            "endTime": {"year": end.year, "month": end.month, "day": end.day, "timeZone": tz},
        },
        "metrics": [metric],
        "dimensions": dimensions,
    }
    response = session.post(API + package + "/" + metric_set + ":query", json=body)
    response.raise_for_status()
    rates = {}
    for row in response.json().get("rows", []):
        key = "/".join(d.get("stringValue") or d.get("int64Value", "") for d in row.get("dimensions", []))
        for value in row.get("metrics", []):
            if "decimalValue" in value:
                rate = float(value["decimalValue"]["value"])
                rates[key] = max(rate, rates.get(key, rate))
    return rates


def cell(rates, threshold):
    if not rates:
        return "—"
    parts = []
    for key, rate in sorted(rates.items()):
        text = f"{rate:.2%}"
        if threshold is not None:
            text += " ⚠️" if rate >= threshold else " ✅"
        parts.append(f"{key.lower()} {text}" if key else text)
    return ", ".join(parts)


def memory_cell(values):
    """The figures as Google gives them: the API's reference states no unit, so none is assumed here."""
    return ", ".join(f"{key.lower()} {value:g}" for key, value in sorted(values.items())) or "—"


def print_memory(session):
    print("\n| App | " + " | ".join(column for column, *_ in MEMORY) + " |")
    print("|---|" + "---|" * len(MEMORY))
    for folder, package, _, _ in repo_apps():
        cells = []
        for _, metric_set, metric in MEMORY:
            try:
                cells.append(memory_cell(query(session, package, metric_set, metric, MEMORY_DIMENSIONS, MEMORY_DAYS)))
            except requests.HTTPError as error:
                cells.append(f"error {error.response.status_code}")
        print(f"| {folder} | " + " | ".join(cells) + " |")
    print()
    print(f"Memory by app state / phone RAM (MB), the highest day of the last {MEMORY_DAYS} with data at Google; "
          "— = no figures on any of them. From 15 Feb 2027 Play limits RSS + swap on a 4 GB phone to 2 GB "
          "(games 2.25 GB) in the foreground and 1 GB (games 2 GB) in the background, with more on bigger phones, "
          "and bitmaps to 200 MB in the background and 400 MB cached.")


def worst_devices(session, package):
    """The phone models with the highest share of sessions under 30 fps, worst first."""
    _, metric_set, metric, _, _ = SLOW_FRAMES
    rates = query(session, package, metric_set, metric, ["deviceModel"])
    return sorted(rates.items(), key=lambda item: -item[1])[:WORST_DEVICES]


def main():
    devices = "--devices" in sys.argv[1:]
    session = requests.Session()
    session.headers["Authorization"] = "Bearer " + credentials(SCOPE).token
    print("| App | " + " | ".join(column for column, *_ in METRICS) + " |")
    print("|---|" + "---|" * len(METRICS))
    for folder, package, _, _ in repo_apps():
        cells = []
        for _, metric_set, metric, threshold, dimensions in METRICS:
            try:
                cells.append(cell(query(session, package, metric_set, metric, dimensions), threshold))
            except requests.HTTPError as error:
                cells.append(f"error {error.response.status_code}")
        print(f"| {folder} | " + " | ".join(cells) + " |")
    print()
    print("User-perceived rates over the last 28 days. Thresholds (overall): crashes 1.09 %, ANRs 0.47 %. "
          "— = not enough users for Google to report, or not on Play.")
    print_memory(session)
    if not devices:
        return
    for folder, package, _, _ in repo_apps():
        try:
            worst = worst_devices(session, package)
        except requests.HTTPError as error:
            print(f"\n{folder}: error {error.response.status_code}")
            continue
        print(f"\n{folder}: " + (", ".join(f"{model} {rate:.0%}" for model, rate in worst) or "no device data"))


if __name__ == "__main__":
    main()
