#!/bin/bash
# Workstation extras: Alacritty and its config, and the Nerd Font it and
# Neovim's guifont use (SauceCodePro Nerd Font Mono), which also has the
# glyphs for LazyVim's icons and powerline. Set the same font in any other
# terminal you use.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

apt_install alacritty ca-certificates curl fontconfig xz-utils

if fc-list | grep -q 'SauceCodePro Nerd Font Mono'; then
	log "font: SauceCodePro Nerd Font already installed"
else
	tag=$(github_latest ryanoasis/nerd-fonts)
	dir=$HOME/.local/share/fonts/SauceCodePro-NerdFont
	log "installing SauceCodePro Nerd Font $tag in $dir"
	mkdir -p "$dir"
	curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/$tag/SourceCodePro.tar.xz" |
		tar -xJ -C "$dir"
	fc-cache -f "$dir"
fi

"$SCRIPTS/stow.sh" alacritty
