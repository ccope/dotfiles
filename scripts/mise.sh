#!/bin/bash
# Install mise and the global toolset in mise/.config/mise/config.toml: the LSP
# servers, formatters, linters and debuggers neovim uses (replaces mason.nvim)
# and the command-line tools the shell config uses. Needs the stow step (for
# ~/.config/mise/config.toml), and the rust, go and python steps for the
# cargo:, go: and pipx: tools. Update with `mise upgrade`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

apt_install ca-certificates curl git
use_managers

[[ -e $HOME/.config/mise/config.toml ]] ||
	die "no ~/.config/mise/config.toml; run scripts/stow.sh first"

if ! have mise; then
	log "installing mise"
	curl -fsSL https://mise.run | sh # installs ~/.local/bin/mise
fi

have cargo || warn "no cargo (scripts/rust.sh); cargo: tools (shuck, rlsp-yaml, jsonvet) will fail to install"
have go || warn "no go (scripts/go.sh); go: tools (gopls, goimports, dlv) will fail to install"
have uv || have pipx || warn "no uv or pipx (scripts/python.sh); pipx: tools (debugpy, sqlfluff) will fail to install"

log "mise install (the cargo: tools build from source, which takes a while)"
mise install
