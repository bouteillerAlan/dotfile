#!/usr/bin/env python3
"""Event-driven Mango monitor/tag watcher for the responsive Eww bars."""
import json
import queue
import subprocess
import sys
import threading
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from auto_resize import sync_bars

EVENTS = queue.Queue()
LAST_PUBLISHED = None


def query_json(*args):
    result = subprocess.run(["mmsg", *args], text=True, capture_output=True, check=True)
    return json.loads(result.stdout)


def snapshot():
    raw_monitors = query_json("get", "all-monitors").get("monitors", [])
    tags = query_json("get", "all-tags").get("all_tags", [])
    monitors = {
        item["name"]: {
            "active": bool(item.get("active", True)),
            "width": int(item.get("width", 0)),
            "height": int(item.get("height", 0)),
            "scale": float(item.get("scale", 1)),
            "x": int(item.get("x", 0)),
            "y": int(item.get("y", 0)),
            "layout_symbol": item.get("layout_symbol", "?"),
        }
        for item in raw_monitors
    }
    active_tags = {}
    for monitor in tags:
        active = next((tag["index"] for tag in monitor.get("tags", []) if tag.get("is_active")), 1)
        active_tags[monitor["monitor"]] = active
    return {"monitors": monitors, "tags": active_tags}


def watch(command):
    while True:
        try:
            with subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, bufsize=1) as process:
                for _line in process.stdout:
                    EVENTS.put(time.monotonic())
        except (OSError, subprocess.SubprocessError):
            pass
        time.sleep(2)


def publish_and_reconcile():
    global LAST_PUBLISHED
    state = snapshot()
    enabled = [
        {"name": name, **monitor} for name, monitor in state["monitors"].items()
        if monitor["width"] > 0 and monitor["height"] > 0
    ]
    sync_bars(enabled)
    payload = json.dumps(state, ensure_ascii=False, separators=(",", ":"))
    if payload != LAST_PUBLISHED:
        # Eww parses the JSON line into a Yuck object for per-monitor field access.
        print(payload, flush=True)
        LAST_PUBLISHED = payload


def main():
    if "--once" in sys.argv:
        state = snapshot()
        enabled = [
            {"name": name, **monitor} for name, monitor in state["monitors"].items()
            if monitor["width"] > 0 and monitor["height"] > 0
        ]
        sync_bars(enabled)
        return

    publish_and_reconcile()
    for command in (["mmsg", "watch", "all-monitors"], ["mmsg", "watch", "all-tags"]):
        threading.Thread(target=watch, args=(command,), daemon=True).start()

    while True:
        EVENTS.get()
        # Coalesce a burst of compositor events into one state query/reconcile.
        deadline = time.monotonic() + 0.20
        while True:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                break
            try:
                EVENTS.get(timeout=remaining)
                deadline = time.monotonic() + 0.20
            except queue.Empty:
                break
        try:
            publish_and_reconcile()
        except (OSError, subprocess.SubprocessError, json.JSONDecodeError):
            # Retry on the next compositor event; don't spin or poll while disconnected.
            continue


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
