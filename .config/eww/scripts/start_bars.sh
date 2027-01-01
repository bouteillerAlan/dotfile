#!/usr/bin/env bash

# Open one responsive bar on every monitor known by Mango.
# Eww's numeric screen order follows the monitors' left-to-right layout order.

sleep 0.2

index=0
while IFS=$'\t' read -r screen_name width height; do
  [ -n "$screen_name" ] || continue
  [ "$width" -gt 0 ] && [ "$height" -gt 0 ] || continue

  if [ "$width" -ge 2200 ]; then
    mode=full
  elif [ "$width" -ge 1500 ]; then
    mode=compact
  else
    mode=minimal
  fi

  eww open bar \
    --id "bar-$screen_name" \
    --screen "$index" \
    --arg "mode=$mode" \
    --arg "screen=$screen_name" \
    --arg "screen_index=$index"

  index=$((index + 1))
done < <(mmsg get all-monitors | jq -r '.monitors | sort_by(.x, .y)[] | [.name, .width, .height] | @tsv')
