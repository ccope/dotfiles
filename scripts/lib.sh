# shellcheck shell=bash
# Helpers shared by the setup scripts. Source it, don't run it.

# This checkout, with symlinks resolved, so it compares equal to `readlink -f`
DOTFILES=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
# shellcheck disable=SC2034 # used by the scripts that source this
SCRIPTS=$DOTFILES/scripts

if [[ -t 2 ]]; then
	_bold=$'\e[1m' _reset=$'\e[0m'
else
	_bold='' _reset=''
fi

log() { printf '%s==> %s%s\n' "$_bold" "$*" "$_reset" >&2; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() {
	printf 'error: %s\n' "$*" >&2
	exit 1
}
have() { command -v "$1" &>/dev/null; }

# as_root COMMAND...: run a command as root, with sudo unless we already are.
as_root() {
	if ((EUID == 0)); then
		"$@"
	else
		sudo "$@"
	fi
}

# apt_install PACKAGE...: install whichever of the packages are missing. Needs
# root or sudo only when something is missing, so a machine whose admin has
# installed them already needs neither.
_apt_updated=''
apt_install() {
	local missing=() pkg
	for pkg; do
		[[ $(dpkg-query -W -f='${db:Status-Status}' "$pkg" 2>/dev/null) == installed ]] ||
			missing+=("$pkg")
	done
	((${#missing[@]})) || return 0
	have apt-get || die "no apt-get here; install these some other way: ${missing[*]}"
	((EUID == 0)) || have sudo || die "not root and no sudo; ask an admin to install: ${missing[*]}"
	log "apt: installing ${missing[*]}"
	if [[ -z $_apt_updated ]]; then
		as_root apt-get update -qq
		_apt_updated=1
	fi
	as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${missing[@]}"
}

# github_latest OWNER/REPO: the tag of the repository's latest release, read
# from the redirect of /releases/latest (no API call, so no rate limit).
github_latest() {
	local url
	url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest") ||
		die "can't reach github.com/$1"
	[[ $url == */releases/tag/* ]] || die "github.com/$1 has no releases"
	printf '%s\n' "${url##*/}"
}

# use_managers: put the version managers' tools on PATH the way a login shell
# with these dotfiles does (.profile, .bashrc), for steps that run before one.
use_managers() {
	PATH=$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.pyenv/shims:$HOME/.pyenv/bin:$HOME/.rbenv/shims:$HOME/.rbenv/bin:$PATH
	export PATH
	[[ -s $HOME/.gvm/scripts/gvm ]] && use_gvm
	return 0
}

# use_gvm: load gvm and its default Go. gvm's scripts stop under `set -e` or
# `set -u`, so both are off while it loads.
use_gvm() {
	local opts=$-
	set +eu
	# shellcheck disable=SC1091
	source "$HOME/.gvm/scripts/gvm"
	if [[ $opts == *e* ]]; then set -e; fi
	if [[ $opts == *u* ]]; then set -u; fi
}
