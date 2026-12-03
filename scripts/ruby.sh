#!/bin/bash
# Ruby from rbenv, for doing (https://github.com/ttscoff/doing): rbenv and
# ruby-build, then, if rbenv has no global version yet or $RUBY_VERSION asks
# for one, that version or the newest stable Ruby, built from source, as
# rbenv's global version. Then the doing gem, and the doing package, which
# links its config as ~/.config/doing/config.yml. (doing 2.x moves a
# ~/.doingrc there itself, which breaks a stow link.) .profile and .bashrc
# load rbenv, so nothing here edits shell files. Later versions:
# `git -C ~/.rbenv/plugins/ruby-build pull && rbenv install -l`.
set -euo pipefail
# shellcheck source-path=SCRIPTDIR source=lib.sh
source "$(dirname -- "$(readlink -f -- "$0")")/lib.sh"

# Ruby's build dependencies (ruby-build's wiki)
apt_install \
	autoconf build-essential ca-certificates curl git libffi-dev libgmp-dev \
	libreadline-dev libssl-dev libyaml-dev zlib1g-dev

export RBENV_ROOT=$HOME/.rbenv
if [[ ! -d $RBENV_ROOT ]]; then
	log "installing rbenv"
	git clone --quiet --depth 1 https://github.com/rbenv/rbenv.git "$RBENV_ROOT"
fi
if [[ ! -d $RBENV_ROOT/plugins/ruby-build ]]; then
	git clone --quiet --depth 1 https://github.com/rbenv/ruby-build.git "$RBENV_ROOT/plugins/ruby-build"
fi
PATH=$RBENV_ROOT/shims:$RBENV_ROOT/bin:$PATH

current=$(rbenv global)
if [[ $current != system && -z ${RUBY_VERSION-} ]]; then
	log "ruby: rbenv's global version is $current already (RUBY_VERSION=X.Y.Z installs another)"
else
	version=${RUBY_VERSION:-$(rbenv install --list 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | tail -n1)}
	[[ -n $version ]] || die "couldn't find a Ruby version to install"
	if rbenv versions --bare | grep -qxF "$version"; then
		log "ruby: $version already installed"
	else
		log "building Ruby $version (takes a few minutes)"
		rbenv install "$version"
	fi
	rbenv global "$version"
fi

if rbenv exec gem list --installed --exact doing &>/dev/null; then
	log "doing: already installed"
else
	log "installing the doing gem"
	rbenv exec gem install --no-document doing
	rbenv rehash
fi

"$SCRIPTS/stow.sh" doing
