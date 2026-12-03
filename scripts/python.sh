#!/bin/bash
# Python from pyenv: pyenv itself, then, if pyenv has no global version yet or
# $PYTHON_VERSION (e.g. 3.13) asks for one, that version or the newest CPython,
# built from source, as pyenv's global version. Plus the tools that install
# Python programs: uv (mise's pipx: backend uses it) and pipx (powerline).
# .profile and .bashrc load pyenv, so nothing here edits shell files. Later
# versions: `git -C ~/.pyenv pull && pyenv install 3`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

# CPython's build dependencies (pyenv's wiki, plus zstd for 3.14's
# compression.zstd), and pipx
apt_install \
	build-essential ca-certificates curl git libbz2-dev libffi-dev \
	libgdbm-dev liblzma-dev libncurses-dev libreadline-dev libsqlite3-dev \
	libssl-dev libxml2-dev libxmlsec1-dev libzstd-dev pipx tk-dev uuid-dev \
	xz-utils zlib1g-dev

export PYENV_ROOT=$HOME/.pyenv
if [[ ! -d $PYENV_ROOT ]]; then
	log "installing pyenv"
	git clone --quiet --depth 1 https://github.com/pyenv/pyenv.git "$PYENV_ROOT"
fi
PATH=$PYENV_ROOT/bin:$PATH

current=$(pyenv global | paste -sd' ')
if [[ $current != system && -z ${PYTHON_VERSION-} ]]; then
	log "python: pyenv's global version is $current already (PYTHON_VERSION=3.X installs another)"
else
	version=$(pyenv latest --known "${PYTHON_VERSION:-3}")
	if pyenv versions --bare | grep -qxF "$version"; then
		log "python: $version already installed"
	else
		log "building Python $version (takes a few minutes)"
		pyenv install "$version"
	fi
	pyenv global "$version"
fi

if [[ ! -x $HOME/.local/bin/uv ]] && ! have uv; then
	log "installing uv"
	curl -fsSL https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
fi
