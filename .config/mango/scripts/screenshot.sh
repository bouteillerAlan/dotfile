#!/usr/bin/env sh

screenshotDir="$HOME/Pictures/Screenshots"
screenshotFile="$screenshotDir/$(date +%Y%m%d-%H%M%S).png"

mkdir -p "$screenshotDir"

case "${1:-freeze-region}" in
    freeze-region)
        fifoPath=$(mktemp -u)
        mkfifo "$fifoPath"

        wayfreeze --after-freeze-timeout 100 --after-freeze-cmd "echo > $fifoPath" &
        freezePid=$!

        read -r < "$fifoPath"
        regionGeometry=$(slurp -d)

        kill "$freezePid" 2>/dev/null
        rm -f "$fifoPath"

        [ -n "$regionGeometry" ] || exit 1

        grim -g "$regionGeometry" "$screenshotFile"
        ;;

    annotate)
        grim "$screenshotFile" &&
            satty --filename "$screenshotFile" \
                --output-filename "$screenshotFile" \
                --actions-on-enter save-to-file \
                --early-exit
        ;;

    *)
        echo "Usage: $0 [freeze-region|annotate]" >&2
        exit 1
        ;;
esac

[ -f "$screenshotFile" ] &&
    notify-send "Grim" "Saved: $screenshotFile"
