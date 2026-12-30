#!/usr/bin/env python3
"""Close all calendar instances and leave the modal calendar key mode."""
import subprocess


def run(args):
    return subprocess.run(args, text=True, capture_output=True, check=False).stdout.strip()


for line in run(["eww", "active-windows"]).splitlines():
    if ": calendar" in line:
        instance = line.split(":", 1)[0].strip()
        subprocess.run(["eww", "close", instance], check=False)
subprocess.run(["mmsg", "dispatch", "setkeymode,default"], check=False)
