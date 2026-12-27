# notification
dunst &
notify-send "Mango" "Starting"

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

# lock after 60s of inactivity
# and before system sleeps or hibernates
swayidle -w timeout 60 'gtklock -d' before-sleep 'gtklock -d' &

# bar
eww open bar-edp1 --screen 0

# wallpaper
sleep 1 # just in case
awww img --transition-type wipe --transition-step 90 --transition-fps 60 --transition-angle 30 /home/a2n/Nextcloud/photos/wallpaper/best/tyler-lastovich-ddLiNMqWAOM-unsplash.jpg

# soft
easyeffects -w &
keepassxc &
nextcloud &
