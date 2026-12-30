export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"
source ~/.config/miel/oh-my-zsh/themes/miel.zsh-theme

zstyle ':omz:update' frequency 3

DISABLE_AUTO_TITLE="false"
ENABLE_CORRECTION="false"

plugins=(
	git
	zoxide
	colorize
	docker
	docker-compose
	yarn
	zsh-syntax-highlighting
	zsh-autosuggestions
	dockolor
	poetry
	uv
)

source $ZSH/oh-my-zsh.sh
eval "$(fzf --zsh)"

# docker buildkit
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Set up neovim as the default editor.
export EDITOR="$(which nvim)"
export VISUAL="$EDITOR"

alias mip='ip -br addr'

# todo: workaround when the pc is wakeup after a sleep
alias show='eww reload & awww img --transition-type wipe --transition-step 90 --transition-fps 60 --transition-angle 30 /home/a2n/Nextcloud/photos/wallpaper/best/tyler-lastovich-ddLiNMqWAOM-unsplash.jpg'

alias :r="source ~/.zshrc"
alias reload="source ~/.zshrc"
alias :t="tmux"
alias :h="herdr"
alias :q="exit"
alias :c="claude"

alias gdh="git diff HEAD"
alias nv="nvim"
alias ls="eza -la --icons=always --git"
alias brain="echo 'duf -- for disk, eza -- for ls, zoxide -- for cd, ripgrep -- for grep, tldr -- for man, glances or bpytop -- for ressource monitor, gping -- for ping, screenfetch -- for info, lolcat and figlet -- for fun' | lolcat"
alias batt="cat /sys/class/power_supply/BAT0/capacity"

alias dstart="sudo systemctl start docker"
alias dsa='command docker ps -q | xargs -r -n 1 docker stop'

unalias dsq 2>/dev/null
function dsq() {
  local containers container answer
  containers=$(command docker ps --format '{{.Names}}') || return
  [[ -n "$containers" ]] || return 0

  for container in "${(@f)containers}"; do
    while true; do
      read -r "answer?Stop ${container}? [Y/n] " </dev/tty || return 1
      case "$answer" in
        y|Y|'') command docker stop "$container"; break ;;
        n|N) break ;;
        *) print 'Please answer y or n' ;;
      esac
    done
  done
}

alias worktree="echo 'git worktree add -b my-branch /home/a2n/Documents/project-worktree'"

function gtree() {
  if (( $# != 2 )); then
    print -u2 'Usage: gtree <-b new-branch> <target-path>'
    print -u2 'Usage: gtree <target-path> <existing-branch>'
    return 1
  fi
  git worktree add "$1" "$2"
}

# devcontainer
export PATH="$HOME/.devcontainers/bin:$PATH"

# go
export PATH="$PATH:/usr/local/go/bin"
export PATH="$PATH:$HOME/go/bin"

# android
export ANDROID_HOME="$HOME/Android/Sdk"
# for emulator
export PATH="$PATH:$HOME/Android/Sdk/emulator/"
# for adb
export PATH="$PATH:$HOME/Android/Sdk/platform-tools/"

# force editor for sudo user
export SUDO_EDITOR="nvim -u /home/a2n/.config/nvim"

# SDKMAN_DIR
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# pulumi
export PATH=$PATH:/home/a2n/.pulumi/bin

# force the terminal to use floorp
export BROWSER=floorp

# mise en place
eval "$(/home/a2n/.local/bin/mise activate zsh)"

