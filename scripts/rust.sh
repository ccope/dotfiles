#!/bin/bash
# Rust from rustup, with the stable toolchain as the default. mise builds its
# cargo: tools (shuck, rlsp-yaml, jsonvet) with it. .profile puts ~/.cargo/bin
# on PATH, so rustup doesn't edit any shell files. Update with `rustup update`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

apt_install build-essential ca-certificates curl libssl-dev pkg-config

rustup=$HOME/.cargo/bin/rustup
if [[ ! -x $rustup ]]; then
	log "installing rustup and stable Rust"
	curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs |
		sh -s -- -y --no-modify-path --default-toolchain stable
elif ! "$rustup" show active-toolchain &>/dev/null; then
	"$rustup" default stable
else
	log "rust: $("$rustup" show active-toolchain | cut -d' ' -f1) already installed"
fi
