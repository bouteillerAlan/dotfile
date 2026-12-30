#!/usr/bin/env bash

if ! command -v pacman >/dev/null 2>&1; then
  echo "Error: pacman is required (this script targets Arch Linux)." >&2
  exit 1
fi

read -rp "Do you want to install pacman package [Yn]:" pacyn
pacyn=${pacyn:-Y}
if [ "$pacyn" = Y ] || [ "$pacyn" = y ]; then
  sudo pacman -S --needed \
    ghostty ghostty-terminfo mangowm neovim wl-clipboard mailcap awww \
    tree greetd greetd-tuigreet

  sudo pacman -S --needed \
    easyeffects keepassxc nextcloud-client atool zip dolphin \
    xdg-desktop-portal-wlr ksshaskpass kwallet dunst libnotify \
    network-manager-applet fuzzel font-manager zsh zoxide eza wtype satty \
    swayidle kleopatra gtklock gtklock-playerctl-module \
    gtklock-powerbar-module gtklock-userinfo-module tree-sitter \
    qt6-declarative codebook-lsp jq btop ruff tree-sitter-cli fzf \
    docker docker-buildx docker-compose dockerfile-language-server \
    docker-machine net-tools pacman-contrib cmake ddcutil ddcui bluez-obex dprint
fi

if ! command -v yay >/dev/null 2>&1; then
  echo "Error: yay is needed for AUR packages; install yay, then rerun." >&2
  exit 1
fi

read -rp "Do you want to install aur (yay) package [Yn]:" auryn
auryn=${auryn:-Y}
if [ "$auryn" = Y ] || [ "$auryn" = y ]; then
  yay -S --needed \
    eww floorp-bin bemoji-git wleave wayfreeze waycal \
    groovy-language-server-git bluetuith
fi


read -rp "Do you want to install go [Yn]:" goyn
goyn=${goyn:-Y}
if [ "$goyn" = Y ] || [ "$goyn" = y ]; then
  read -rp "Enter the go version you want ot install [1.27.5]:" gov
  gov=${gov:-1.27.5}
  wget -P "${HOME}/Downloads" "https://go.dev/dl/go${gov}.linux-amd64.tar.gz"

  read -rp "Do you want to clean the older go version if any exist (this is strongly recommanded) [Yn]:" yn
  yn=${yn:-y}
  case "$yn" in
    [yY]) sudo rm -rf /usr/local/go ;;
    *) echo "possible go directory not removed" ;;
  esac
  sudo tar -C /usr/local -xzf "${HOME}/Downloads/go${gov}.linux-amd64.tar.gz"
  # since its my script i know for a fact that my .zshrc has already exported all that
  echo "You should add: export PATH=\$PATH:/usr/local/go/bin to you *rc file."
  echo "You can also add this one for using tool installed with go install: export PATH=\"\$PATH:\$\(go env GOPATH\)/bin\""
  source "$HOME/.bashrc"
fi

read -rp "Do you want to install go packages [Yn]:" gopackyn
gopackyn=${gopackyn:-Y}
if [ "$gopackyn" = Y ] || [ "$gopackyn" = y ]; then
  if command -v go >/dev/null 2>&1; then
    go install \
      github.com/sqls-server/sqls@latest \
      golang.org/x/tools/gopls@latest \
      github.com/nametake/golangci-lint-langserver@latest \
      github.com/golangci/golangci-lint/cmd/golangci-lint@latest
  else
    echo "Skipping Go tools: install Go, then rerun the go install commands from this script." >&2
  fi
fi

read -rp "Do you want to install pi [Yn]:" piyn
piyn=${piyn:-Y}
if [ "$piyn" = Y ] || [ "$piyn" = y ]; then
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL https://pi.dev/install.sh | sh
  else
    echo "Skipping Pi setup: curl is not installed." >&2
  fi
fi

read -rp "Do you want to run post-install docker steps [Yn]:" dockyn
dockyn=${dockyn:-Y}
if [ "$dockyn" = Y ] || [ "$dockyn" = y ]; then
  sudo groupadd docker
  sudo usermod -aG docker $USER
  newgrp docker
  docker run hello-world
fi

read -rp "Do you want to clone miel [Ssh/https/no]:" miel
miel=${miel:-S}
case "$miel" in
  [sS]) git clone git@github.com:bouteillerAlan/miel.git "$HOME/.config" ;;
  [hH]) git clone https://github.com/bouteillerAlan/miel.git "$HOME/.config" ;;
  *) echo "skipping miel installation" ;;
esac

read -rp "Do you want to clone dotfile [Ssh/https/no]:" dot
dot=${dot:-S}
dotfiles_dir="$HOME/Documents/projects/dotfile"
mkdir -p "$(dirname "$dotfiles_dir")"
case "$dot" in
  [sS]) git clone git@github.com:bouteillerAlan/dotfile.git "$dotfiles_dir" ;;
  [hH]) git clone https://github.com/bouteillerAlan/dotfile.git "$dotfiles_dir" ;;
  *) echo "skipping dot file" ;;
esac

read -rp "Do you want to copy dotfile [Yes/no]:" dotcopy
dotcopy=${dotcopy:-Y}
if [ "$dotcopy" = Y ] || [ "$dotcopy" = y ]; then
  if [ ! -d "$dotfiles_dir" ]; then
    echo "Dotfiles directory not found: $dotfiles_dir" >&2
  else
    mkdir -p "$HOME/.config"
    cp -r "$dotfiles_dir/.config/." "$HOME/.config/"

    if [[ -f "$dotfiles_dir/.zshrc" ]]; then
      cp -r "$dotfiles_dir/.zshrc" "$HOME/.zshrc"
    fi

    if [[ -f "$dotfiles_dir/.gitconfig" ]]; then
      cp -r "$dotfiles_dir/.gitconfig" "$HOME/.gitconfig"
    fi

    if [ -d "$dotfiles_dir/greetd" ]; then
      sudo mkdir -p /etc/greetd
      sudo cp -r "$dotfiles_dir/greetd/." /etc/greetd/
    fi

    if { command -v pi >/dev/null 2>&1 || [ -x "$HOME/.local/bin/pi" ]; } && [ -d "$dotfiles_dir/.pi" ]; then
      mkdir -p "$HOME/.pi"
      cp -r "$dotfiles_dir/.pi/." "$HOME/.pi/"
    fi
  fi
fi
