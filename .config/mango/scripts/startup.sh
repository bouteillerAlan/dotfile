#!/usr/bin/env bash

# Authors: Copyright (C) 2026 Bouteiller [a2n] Alan <a2n.dev@pm.me>
# Created: 2026-12-30
# Licensed MIT

# notification
dunst &
notify-send "A2N" "Arch is warming-up"

# clipboard history
wl-paste --type text --watch cliphist store &
wl-paste --type image --watch cliphist store &

# wallpaper daemon
awww-daemon --no-cache &

# screen scharing
/usr/lib/xdg-desktop-portal-wlr &

# launch keyring and wallet
kwalletd6 &
if [ -x /usr/lib/polkit-kde-authentication-agent-1 ]; then
  /usr/lib/polkit-kde-authentication-agent-1 &
else
  printf '%s\n' 'Mango startup: polkit-kde-agent is not installed; no graphical polkit authentication agent was started.' >&2
fi

# lock after 120s of inactivity
# and before system sleeps or hibernates
swayidle -w timeout 120 '/home/a2n/.config/miel/gtklock/lock.sh -d' before-sleep '/home/a2n/.config/miel/gtklock/lock.sh -d' &

# menu bar
eww daemon
/home/a2n/.config/eww/scripts/start_bars.sh

# wallpaper
awww img --transition-type wipe \
  --transition-step 90 \
  --transition-fps 60 \
  --transition-angle 30 \
  /home/a2n/Nextcloud/photos/wallpaper/best/tyler-lastovich-ddLiNMqWAOM-unsplash.jpg

# soft
easyeffects -w &
keepassxc &
nextcloud &
notify-send "A2N" "Ready to roll"
