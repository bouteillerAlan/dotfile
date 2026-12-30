#!/usr/bin/env python3
"""Classify Mango monitor widths and reconcile responsive Eww bar instances."""
import fcntl
import hashlib
import json
import os
import subprocess
from pathlib import Path

CACHE = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "eww-responsive-bars.json"
LOCK = CACHE.with_suffix(".lock")
MODE_FULL = 2200
MODE_COMPACT = 1500


def run(args, *, check=True):
    return subprocess.run(args, text=True, capture_output=True, check=check).stdout.strip()


def classify_width(width):
    if width >= MODE_FULL:
        return "full"
    if width >= MODE_COMPACT:
        return "compact"
    return "minimal"


def bar_id(name):
    digest = hashlib.blake2s(name.encode(), digest_size=6).hexdigest()
    return f"responsive-bar-{digest}"


def active_bars():
    try:
        lines = run(["eww", "active-windows"], check=False).splitlines()
    except (FileNotFoundError, subprocess.SubprocessError):
        return {}
    result = {}
    for line in lines:
        if ":" in line:
            instance_id, window_name = line.split(":", 1)
            result[instance_id.strip()] = window_name.strip()
    return result


def load_cache():
    try:
        return json.loads(CACHE.read_text())
    except (OSError, json.JSONDecodeError):
        return {}


def save_cache(value):
    temporary = CACHE.with_suffix(".tmp")
    temporary.write_text(json.dumps(value, separators=(",", ":")))
    temporary.replace(CACHE)


def _sync_bars(monitors):
    desired = {}
    # Eww screen indices follow the left-to-right output order on Mango.
    for index, monitor in enumerate(sorted(monitors, key=lambda item: (item["x"], item["y"]))):
        name = monitor["name"]
        width = int(monitor["width"])
        desired[bar_id(name)] = {
            "name": name,
            "screen_index": index,
            "mode": classify_width(width),
        }

    previous = load_cache()
    running = active_bars()
    expected = set(desired)
    running_bars = {instance_id for instance_id, name in running.items() if name == "bar"}
    if previous == desired and running_bars == expected:
        return

    # Close exact instance IDs, then rebuild only for a topology or breakpoint change.
    for instance_id, window_name in running.items():
        if window_name == "bar":
            run(["eww", "close", instance_id], check=False)
    for instance_id, monitor in desired.items():
        run([
            "eww", "open", "bar", "--id", instance_id,
            "--screen", str(monitor["screen_index"]),
            "--arg", f"mode={monitor['mode']}",
            "--arg", f"screen={monitor['name']}",
            "--arg", f"screen_index={monitor['screen_index']}",
        ])
    save_cache(desired)


def sync_bars(monitors):
    CACHE.parent.mkdir(parents=True, exist_ok=True)
    with LOCK.open("w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        _sync_bars(monitors)
