#!/usr/bin/env bash

# Authors: Copyright (C) 2026 Bouteiller [a2n] Alan <a2n.dev@pm.me>
# Created: 2026-12-30
# Licensed MIT

declare -A gui_apps=() dispatch=()
declare -a candidates=() kinds=() items=()
shopt -s nullglob

# Load executable basenames referenced by installed desktop launchers.
load_gui_apps() {
  local app
  local -a desktop_files=(
    /usr/share/applications/*.desktop
    /usr/local/share/applications/*.desktop
    "$HOME"/.local/share/applications/*.desktop
  )

  ((${#desktop_files[@]})) || return 0

  while IFS= read -r app; do
    [[ -n $app ]] && gui_apps["$app"]=1
  done < <(
    awk '
      /^[[:space:]]*Exec=/ {
        line = $0
        sub(/^[[:space:]]*Exec=[[:space:]]*/, "", line)
        if (substr(line, 1, 1) == "\"") {
          sub(/^"/, "", line)
          sub(/".*/, "", line)
        } else {
          sub(/[[:space:]].*/, "", line)
        }
        n = split(line, part, "/")
        print part[n]
      }
    ' "${desktop_files[@]}" 2>/dev/null
  )
}

# store cmd name in `candidates`
load_candidates() {
  mapfile -t candidates < <(compgen -c)
  ((${#candidates[@]}))
}

# determine each candidate's shell type and build picker labels
classify_candidates() {
  local i cmd kind tag label

  mapfile -t kinds < <(type -t -- "${candidates[@]}" 2>/dev/null)

  for i in "${!candidates[@]}"; do
    cmd=${candidates[$i]}
    [[ -n $cmd ]] || continue
    kind=${kinds[$i]-unknown}

    case $kind in
      alias) tag=als ;;
      builtin) tag=bti ;;
      function) tag=fcn ;;
      file)
        if [[ ${gui_apps[$cmd]+yes} ]]; then
          tag=gui
        else
          tag=sft
        fi
        ;;
      *) tag=cmd ;;
    esac

    label="$cmd ($tag)"
    items+=("$label")
    dispatch["$label"]=$cmd
  done
}

# show the command picker with our custom list
select_command() {
  printf '%s\n' "${items[@]}" | bemenu \
    -i -l 8 -p 'Run:' \
    --tf '#E6A817' --ff '#E6A817' --nf '#E6A817' \
    --af '#E6A817' --hf '#FFF1CC' \
    --fn 'JetbrainsMonoNL Nerd Font Mono'
}

# launch a selected GUI app directly or prefill it in a Ghostty terminal
launch_command() {
  local cmd quoted
  cmd=${dispatch[$1]-}
  [[ -n $cmd ]] || return 0

  if [[ ${gui_apps[$cmd]+yes} && $(type -t -- "$cmd" 2>/dev/null) == file ]]; then
    # launch desktop applications directly
    command -- "$cmd" >/dev/null 2>&1 &
  else
    # put a shell-escaped command in a new Ghostty, but do not send enter
    if ! command -v ghostty >/dev/null || ! command -v wtype >/dev/null; then
      printf '%s\n' 'finder.sh: ghostty and wtype are required to prefill shell commands' >&2
      return 1
    fi
    printf -v quoted '%q' "$cmd"
    ghostty >/dev/null 2>&1 &
    sleep 0.3
    wtype "$quoted"
  fi
}

# run the finder workflow: load apps, classify commands, prompt, then launch
main() {
  local selected

  load_gui_apps
  load_candidates || return 0
  classify_candidates
  ((${#items[@]})) || return 0

  selected=$(select_command) || return 0
  [[ -n $selected ]] || return 0
  launch_command "$selected"
}

main "$@"
