#!/bin/bash
# Neovim's latest release from GitHub (Ubuntu's package is too old for
# LazyVim), unpacked in ~/.local/opt and linked as ~/.local/bin/nvim. Then the
# plugins, at the commits in lazy-lock.json. Needs the stow step (for
# ~/.config/nvim); run the mise step first so the language servers are there
# when it first starts.
#
#   scripts/neovim.sh             # install if nvim is missing or too old
#   scripts/neovim.sh --upgrade   # replace it with the latest release
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

min=0.11.2 # LazyVim's minimum
upgrade=''
case ${1-} in
--upgrade) upgrade=1 ;;
'') ;;
*) die "usage: $0 [--upgrade]" ;;
esac

# nvim-treesitter builds parsers with a C compiler and mise's tree-sitter CLI
apt_install build-essential ca-certificates curl git tar
use_managers

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

current=''
if have nvim; then
	current=$(nvim --version | sed -n '1s/^NVIM v\([0-9.]*\).*/\1/p')
fi
if [[ -n $current && -z $upgrade && $(printf '%s\n' "$min" "$current" | sort -V | head -n1) == "$min" ]]; then
	log "neovim: $current already installed ($(command -v nvim))"
else
	case $(uname -m) in
	x86_64) arch=x86_64 ;;
	aarch64 | arm64) arch=arm64 ;;
	*) die "no Neovim release for $(uname -m)" ;;
	esac
	tag=$(github_latest neovim/neovim)
	dest=$HOME/.local/opt/nvim-$tag
	log "installing Neovim $tag in $dest"
	curl -fsSL "https://github.com/neovim/neovim/releases/download/$tag/nvim-linux-$arch.tar.gz" |
		tar -xz -C "$tmp"
	mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
	rm -rf "$dest"
	mv "$tmp/nvim-linux-$arch" "$dest"
	ln -sfn "$dest/bin/nvim" "$HOME/.local/bin/nvim"
	hash -r
	[[ $(command -v nvim) == "$HOME/.local/bin/nvim" ]] ||
		warn "$(command -v nvim) comes before ~/.local/bin/nvim on PATH"
fi

[[ -e $HOME/.config/nvim/init.lua ]] || die "no ~/.config/nvim; run scripts/stow.sh first"
log "installing the plugins in lazy-lock.json"
lock=$HOME/.config/nvim/lazy-lock.json
cp "$lock" "$tmp/lazy-lock.json"
nvim --headless '+Lazy! restore' +qa
if ! cmp -s "$lock" "$tmp/lazy-lock.json"; then
	# The first start sometimes leaves a plugin it installed at its branch's
	# latest commit and records that in the lockfile (a link into this repo).
	# Put the lockfile back and check the pinned commits out again.
	cat "$tmp/lazy-lock.json" >"$lock"
	nvim --headless '+Lazy! restore' +qa
	cmp -s "$lock" "$tmp/lazy-lock.json" ||
		warn "lazy.nvim changed lazy-lock.json; see git -C $DOTFILES diff"
fi
