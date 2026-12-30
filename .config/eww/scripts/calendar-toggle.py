#!/usr/bin/env python3
"""Toggle the calendar and activate its modal Mango key mode while open."""
import subprocess
import sys

CONFIG = "/home/a2n/.config/eww"


def run(args, check=True):
    return subprocess.run(args, text=True, capture_output=True, check=check).stdout.strip()


def active_calendars():
    lines = run(["eww", "active-windows"], check=False).splitlines()
    return [line.split(":", 1)[0].strip() for line in lines if ": calendar" in line]


def main(screen, screen_index):
    opened = active_calendars()
    if opened:
        for instance in opened:
            run(["eww", "close", instance], check=False)
        run(["mmsg", "dispatch", "setkeymode,default"], check=False)
        return

    run(["python3", "-B", f"{CONFIG}/scripts/calendar-nav.py", "today"])
    run([
        "eww", "open", "calendar",
        "--screen", screen_index,
        "--id", f"calendar-{screen_index}",
        "--arg", f"screen={screen}",
        "--arg", f"screen_index={screen_index}",
    ])
    run(["mmsg", "dispatch", "setkeymode,calendar"])


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("usage: calendar-toggle.py SCREEN_NAME SCREEN_INDEX")
    main(sys.argv[1], sys.argv[2])
