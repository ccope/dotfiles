#!/bin/bash
# Link packages (top-level directories) of this repo into ~ with GNU stow.
# Files in the way, such as the ~/.bashrc and ~/.profile a new Ubuntu account
# starts with, are moved to ~/.dotfiles-backup/<time>/ first. Links that
# already point into this checkout stay.
#
#   scripts/stow.sh                 # the default packages
#   scripts/stow.sh alacritty ssh   # just these
#
# Not linked by default: alacritty and doing (the desktop and ruby steps link
# them), ssh (a template ~/.ssh/config), x and gpu (machine-specific).
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

default=(terminal git tmux powerline vim mise shuck)
(($#)) && packages=("$@") || packages=("${default[@]}")
for pkg in "${packages[@]}"; do
	[[ $pkg != scripts && -d $DOTFILES/$pkg ]] || die "no package named $pkg in $DOTFILES"
done

apt_install stow

# With these as real directories, stow links what goes inside them instead of
# linking the directories themselves into one package, where programs that
# write to ~/.config would then write into this repo.
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share"

backup=$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)

# move_aside PACKAGE: move whatever stands where PACKAGE's links go to $backup
move_aside() {
	local rel target
	while IFS= read -r -d '' rel; do
		target=$HOME/$rel
		[[ -e $target || -L $target ]] || continue
		# Already linked from here, itself or through a linked directory
		[[ $(readlink -f -- "$target") == "$DOTFILES"/* ]] && continue
		# A real directory where the package has one: stow links inside it
		[[ -d $target && ! -L $target && -d $DOTFILES/$1/$rel ]] && continue
		mkdir -p -- "$(dirname -- "$backup/$rel")"
		mv -- "$target" "$backup/$rel"
		log "moved ~/$rel to $backup/$rel"
	done < <(cd "$DOTFILES/$1" && find . -mindepth 1 ! -name .stow-local-ignore -printf '%P\0')
}

for pkg in "${packages[@]}"; do
	move_aside "$pkg"
done
log "stow: ${packages[*]}"
stow --dir="$DOTFILES" --target="$HOME" --restow "${packages[@]}"
