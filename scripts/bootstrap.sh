#!/bin/bash
# Set up a new machine with these dotfiles and the programs they configure.
# Each step is its own script in this directory and can be run on its own;
# they all skip what is already done, so running this again is safe.
#
#   scripts/bootstrap.sh                   # the default steps
#   scripts/bootstrap.sh default desktop   # and the desktop step
#   scripts/bootstrap.sh mise neovim       # just these
#
# Default steps, in order:
#   packages   apt packages: stow, git, a C toolchain, tmux, en_US.UTF-8, ...
#   stow       link the default packages into ~ (existing files are moved
#              to ~/.dotfiles-backup/<time>/)
#   rust       rustup and stable Rust
#   go         gvm and the newest Go
#   python     pyenv and the newest CPython, uv and pipx
#   mise       mise and its global tools: LSP servers, formatters, linters,
#              debuggers and the shell's command-line tools
#   neovim     the latest Neovim release, then the plugins in lazy-lock.json
#   powerline  powerline for the bash prompt and tmux
# Optional steps:
#   desktop    Alacritty, its config and the SauceCodePro Nerd Font
#   ruby       rbenv, the newest Ruby and the doing gem, with its config
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

default=(packages stow rust go python mise neovim powerline)
optional=(desktop ruby)

usage() {
	sed -n '2,/^set -euo/{/^set -euo/d;s/^# \{0,1\}//;p}' "$0"
	exit "${1:-0}"
}

steps=()
add() {
	local s
	for s in "${steps[@]}"; do [[ $s == "$1" ]] && return; done
	steps+=("$1")
}
(($#)) || set -- default
for arg; do
	case $arg in
	-h | --help) usage ;;
	default) for s in "${default[@]}"; do add "$s"; done ;;
	*)
		[[ " ${default[*]} ${optional[*]} " == *" $arg "* ]] || {
			echo "unknown step: $arg" >&2
			usage 1
		}
		add "$arg"
		;;
	esac
done

for s in "${steps[@]}"; do
	log "step: $s"
	"$SCRIPTS/$s.sh"
done

log "done. Start a new login shell (or log out and back in) to pick up PATH changes:"
echo "  exec bash -l" >&2
