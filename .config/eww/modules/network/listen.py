#!/usr/bin/env python3
"""Follow NetworkManager changes without periodically rescanning Wi-Fi."""
import json
import subprocess
import time


def run(args):
    result = subprocess.run(args, text=True, capture_output=True)
    return result.stdout.strip() if result.returncode == 0 else ""


def snapshot():
    wifi = run(["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi"])
    ssid = ""
    for line in wifi.splitlines():
        if line.startswith("yes:"):
            ssid = line[4:].replace(r"\:", ":")
            break
    if ssid:
        full = f"󰖩 {ssid}"
        return {"full": full, "compact": "󰖩", "tooltip": f"Network: Wi-Fi · {ssid}"}

    ethernet = run(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "dev"])
    for line in ethernet.splitlines():
        parts = line.split(":")
        if len(parts) >= 3 and parts[1] == "ethernet" and parts[2] == "connected":
            device = parts[0]
            return {"full": f"󰈀 {device}", "compact": "󰈀", "tooltip": f"Network: Ethernet · {device}"}

    return {"full": "󰌙 off", "compact": "󰌙", "tooltip": "Network disconnected"}


def emit():
    print(json.dumps(snapshot(), ensure_ascii=False, separators=(",", ":")), flush=True)


def main():
    while True:
        try:
            with subprocess.Popen(["nmcli", "monitor"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, bufsize=1) as events:
                emit()
                for _line in events.stdout:
                    emit()
        except OSError:
            pass
        time.sleep(3)


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
