#!/usr/bin/env python3
"""Move the native Eww calendar by month or reset its view to today."""
import calendar
import datetime as dt
import json
import subprocess
import sys


def get_int(name):
    result = subprocess.run(["eww", "get", name], text=True, capture_output=True, check=True)
    return int(result.stdout.strip())


def main(action):
    today = dt.date.today()
    if action == "today":
        year, month = today.year, today.month
    else:
        month = get_int("calendar_month")
        year = get_int("calendar_year")
        offset = -1 if action == "prev" else 1
        year, month0 = divmod(year * 12 + month - 1 + offset, 12)
        month = month0 + 1

    title = dt.date(year, month, 1).strftime("%B %Y")
    subprocess.run([
        "eww", "update",
        f"calendar_month={month}",
        f"calendar_year={year}",
        f"calendar_title={json.dumps(title)}",
    ], check=True)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "today")
