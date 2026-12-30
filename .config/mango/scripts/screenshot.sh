#!/usr/bin/env bash

# Authors: Copyright (C) 2026 Bouteiller [a2n] Alan <a2n.dev@pm.me>
# Created: 2026-12-30
# Licensed MIT

screenshotDir="$HOME/Pictures/Screenshots"
screenshotFile="$screenshotDir/$(date +%Y%m%d-%H%M%S).png"

mkdir -p "$screenshotDir"

# freeze the frame and allow the user to capture a region
capture_frozen_region() {
    fifoPath=$(mktemp -u)
    mkfifo "$fifoPath"

    wayfreeze --after-freeze-timeout 100 --after-freeze-cmd "echo > $fifoPath" &
    freezePid=$!

    read -r < "$fifoPath"
    regionGeometry=$(slurp -d)

    kill "$freezePid" 2>/dev/null
    rm -f "$fifoPath"

    [ -n "$regionGeometry" ] || return 1
    grim -g "$regionGeometry" "$screenshotFile"
}

# freeze & region + annotate
annotate_capture() {
  capture_frozen_region &&
    satty --filename "$screenshotFile" \
    --output-filename "$screenshotFile" \
    --actions-on-enter save-to-file \
    --early-exit
}

case "${1:-freeze-region}" in
    freeze-region) capture_frozen_region ;;
    annotate) annotate_capture ;;
    *)
        echo "Usage: $0 [freeze-region|annotate]" >&2
        exit 1
        ;;
esac

[ -f "$screenshotFile" ] && notify-send "Grim" "Saved: $screenshotFile"
