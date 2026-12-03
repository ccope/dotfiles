#!/bin/bash
# Install mise and the global toolset in mise/.config/mise/config.toml: the LSP
# servers, formatters, linters and debuggers neovim uses (replaces mason.nvim).
# Run `stow mise` first so ~/.config/mise/config.toml is in place.

# go: tools are built with `go install` using gvm's default go, but only
# interactive shells load gvm (.bashrc). Load it before `set -u`, which gvm's
# scripts don't tolerate.
if [[ -s "$HOME/.gvm/scripts/gvm" ]]; then
	# shellcheck disable=SC1091
	source "$HOME/.gvm/scripts/gvm"
fi

set -euo pipefail

if ! command -v mise &>/dev/null; then
	curl -fsSL https://mise.run | sh # installs ~/.local/bin/mise
	export PATH="$HOME/.local/bin:$PATH"
fi

if ! command -v go &>/dev/null; then
	echo "warning: no go on PATH (gvm use <version> --default?); go: tools will fail to install" >&2
fi

if ! command -v cargo &>/dev/null; then
	echo "warning: no cargo on PATH (rustup?); cargo: tools (rlsp-yaml, jsonvet, shuck) will fail to install" >&2
fi

mise install
