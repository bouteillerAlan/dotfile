#!/usr/bin/env python3
"""Emit audio route and volume only when PulseAudio-compatible state changes."""
import json
import subprocess
import sys
import time


def command(args):
    result = subprocess.run(args, text=True, capture_output=True)
    return result.stdout.strip() if result.returncode == 0 else ""


def snapshot():
    default = command(["pactl", "get-default-sink"])
    sinks_text = command(["pactl", "--format=json", "list", "sinks"])
    sink = next((item for item in json.loads(sinks_text or "[]") if item.get("name") == default), {})
    props = sink.get("properties", {})
    name = props.get("alsa.long_card_name") or sink.get("description") or default or "No output"
    name = name.split(" at ", 1)[0]
    formats = sink.get("formats") or []
    codec = props.get("api.bluez5.codec") or (formats[0] if formats else "PCM")
    if isinstance(codec, (dict, list)):
        codec = json.dumps(codec, ensure_ascii=False)
    codec = str(codec).upper()
    full = f"󰓃 {name} · {codec}"
    compact = f"󰓃 {codec}"

    volume_raw = command(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
    try:
        volume = round(float(volume_raw.split()[1]) * 100)
    except (IndexError, ValueError):
        volume = 0
    muted = "[MUTED]" in volume_raw
    volume_text = f"vol {volume}%" + (" muted" if muted else "")
    volume_icon = ("󰖁" if muted else "󰕾") + f" {volume}%"
    return {
        "full": full,
        "compact": compact,
        "tooltip": f"Audio output: {name}\nCodec/format: {codec}",
        "volume": volume_text,
        "volume_short": volume_icon,
        "volume_tooltip": f"Output volume: {volume}%" + (" (muted)" if muted else " (right-click to mute)"),
    }


def emit():
    try:
        print(json.dumps(snapshot(), ensure_ascii=False, separators=(",", ":")), flush=True)
    except (OSError, ValueError, json.JSONDecodeError):
        print(json.dumps({"full": "󰓃 no output", "compact": "󰓃", "tooltip": "Audio output unavailable", "volume": "vol --", "volume_short": "󰖁", "volume_tooltip": "Output volume unavailable"}), flush=True)


def main():
    while True:
        try:
            with subprocess.Popen(["pactl", "subscribe"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, bufsize=1) as events:
                emit()
                for line in events.stdout:
                    if any(token in line for token in ("sink", "server", "card")):
                        emit()
        except OSError:
            pass
        time.sleep(2)


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
