#!/bin/bash
# Powerline for the bash prompt and the tmux status line, installed with pipx
# into ~/.local/share/pipx/venvs/powerline-status, where .bashrc and
# .tmux.conf look for its bindings. Installed from the develop branch: PyPI
# stops at 2.7 (2018), and the last tagged release, 2.8.4, crashes on Python
# 3.14, the python3 of Ubuntu 26.04 (powerline/powerline#2285, fixed on
# develop by #2271). An install that can't start is replaced. Update (from the
# develop branch again) with `pipx reinstall powerline-status`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

source=git+https://github.com/powerline/powerline.git@develop

# a C compiler builds powerline's fast client
apt_install build-essential git pipx
use_managers

if ! pipx list --short 2>/dev/null | grep -q '^powerline-status '; then
	log "installing powerline"
	pipx install "$source"
elif ! powerline-daemon --help &>/dev/null; then
	log "powerline-daemon doesn't start; reinstalling powerline from $source"
	pipx install --force "$source"
else
	log "powerline: already installed"
fi
