#!/bin/bash
# The apt packages everything else needs: stow and git for the dotfiles, a C
# toolchain for the Rust, Go, Python and tree-sitter builds, and what the shell
# config uses (bash-completion, tmux and the bc its config calls,
# git-quick-stats, man pages for shuck's hover). Also generates the
# en_US.UTF-8 locale that .bashrc sets LC_ALL to.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

apt_install \
	bash-completion bc build-essential ca-certificates curl file git \
	git-quick-stats less locales man-db pkg-config stow tar tmux unzip xz-utils

if ! locale -a 2>/dev/null | grep -qix 'en_US\.utf-\{0,1\}8'; then
	log "generating the en_US.UTF-8 locale"
	as_root locale-gen en_US.UTF-8
fi
