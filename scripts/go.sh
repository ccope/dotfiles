#!/bin/bash
# Go from gvm: gvm itself, then, if gvm has no default Go yet or $GO_VERSION
# (e.g. go1.25.5) asks for one, that version or the newest release, from its
# binary download, as gvm's default. mise builds its go: tools (gopls,
# goimports, dlv) with it. .bashrc loads gvm, so its installer doesn't edit
# any shell files. Later versions:
# `gvm install goX.Y.Z -B && gvm use goX.Y.Z --default`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

# gvm checks for binutils, bison, gcc and make even for binary installs
apt_install bison build-essential ca-certificates curl git tar

if [[ ! -s $HOME/.gvm/scripts/gvm ]]; then
	log "installing gvm"
	curl -fsSL https://raw.githubusercontent.com/moovweb/gvm/master/binscripts/gvm-installer |
		GVM_NO_UPDATE_PROFILE=1 bash
fi
use_gvm

default=$(sed -n 's/^export gvm_go_name; gvm_go_name="\(.*\)"$/\1/p' "$GVM_ROOT/environments/default" 2>/dev/null || true)
if [[ -n $default && -z ${GO_VERSION-} ]]; then
	log "go: gvm's default is $default already (GO_VERSION=goX.Y.Z installs another)"
	exit 0
fi

version=${GO_VERSION:-$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -n1)}
[[ $version == go1.* ]] || die "not a Go version: '$version'"

if [[ -d $GVM_ROOT/gos/$version ]]; then
	log "go: $version already installed"
else
	log "installing $version"
	set +eu # gvm again
	gvm install "$version" --binary
	status=$?
	set -eu
	((status == 0)) || die "gvm install $version failed (see $GVM_ROOT/logs)"
fi

set +eu
gvm use "$version" --default
status=$?
set -eu
((status == 0)) || die "gvm use $version failed"
