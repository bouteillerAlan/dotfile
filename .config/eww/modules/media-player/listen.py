#!/usr/bin/env python3
"""Follow MPRIS changes and publish the currently playing track."""
import json
import subprocess
import sys
import time

FORMAT = "{{status}}\t{{playerName}}\t{{artist}}\t{{title}}\t{{album}}"
EMPTY = {"display": "", "tooltip": "No track currently playing"}


def emit(value):
    print(json.dumps(value, ensure_ascii=False, separators=(",", ":")), flush=True)


def main():
    while True:
        try:
            with subprocess.Popen(
                ["playerctl", "-a", "--follow", "metadata", "--format", FORMAT],
                stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, bufsize=1,
            ) as stream:
                emit(EMPTY)
                for raw in stream.stdout:
                    fields = raw.rstrip("\n").split("\t", 4)
                    if len(fields) < 5:
                        continue
                    status, player, artist, title, album = fields
                    if status.lower() != "playing" or not (artist or title):
                        emit(EMPTY)
                        continue
                    display = " — ".join(part for part in (artist, title) if part)
                    details = [f"Now playing ({player})", display]
                    if album:
                        details.append(f"Album: {album}")
                    emit({"display": f" {display}", "tooltip": "\n".join(details)})
        except OSError:
            emit(EMPTY)
        time.sleep(2)


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
