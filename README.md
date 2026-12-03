dotfiles
===

My personal dotfiles: bash, tmux, git, Neovim (LazyVim) and Alacritty, plus
the scripts that set up a machine for them. The scripts target Ubuntu 24.04
and later.

New machine
====
```bash
sudo apt install -y git
git clone https://github.com/ccope/dotfiles.git ~/.dotfiles
~/.dotfiles/scripts/bootstrap.sh
```
On a workstation, add the desktop step (Alacritty and its font):
`~/.dotfiles/scripts/bootstrap.sh default desktop`. When it's done, start a
new login shell (`exec bash -l`) or log out and back in.

A first run takes a while, mostly building Python and the three Rust language
servers from source. Every step skips what's already done, so it's safe to run
again after a failure or on a machine that's partly set up, and each step is
also a script of its own (`scripts/<step>.sh`).

Only the apt packages need root, through sudo, and only the ones that are
missing. Without sudo, the run stops and lists the packages to ask an admin
for.

Once SSH keys are set up, switch the clone to SSH:
`git -C ~/.dotfiles remote set-url origin git@github.com:ccope/dotfiles.git`.

Steps
----
| Step | Installs | Update later with |
|---|---|---|
| `packages` | apt: stow, git, build-essential, tmux, bc, bash-completion, git-quick-stats, man-db and more; the en_US.UTF-8 locale | `apt upgrade` |
| `stow` | links the default packages (below) into `~` | run it again |
| `rust` | rustup and stable Rust (`~/.cargo`, `~/.rustup`) | `rustup update` |
| `go` | gvm and the newest Go release (`~/.gvm`) | `gvm install goX.Y.Z -B && gvm use goX.Y.Z --default` |
| `python` | pyenv and the newest CPython (`~/.pyenv`), uv (`~/.local/bin`), pipx (apt) | `git -C ~/.pyenv pull && pyenv install 3` |
| `mise` | mise (`~/.local/bin`) and the tools in its global config | `mise upgrade`, `mise self-update` |
| `neovim` | the latest Neovim release (`~/.local/opt`, linked as `~/.local/bin/nvim`), then the plugins pinned in `lazy-lock.json` | `scripts/neovim.sh --upgrade`, `:Lazy sync` |
| `powerline` | powerline for the prompt and tmux, from its develop branch, with pipx | `pipx reinstall powerline-status` |
| `desktop` (optional) | Alacritty (apt), the SauceCodePro Nerd Font, the `alacritty` package | run it again |
| `ruby` (optional) | rbenv and ruby-build, the newest Ruby (`~/.rbenv`), the doing gem, the `doing` package | `git -C ~/.rbenv/plugins/ruby-build pull`, `rbenv install` |

The `go`, `python` and `ruby` steps install a language only when its manager
has no default version yet, so they leave a machine's existing versions
alone. `GO_VERSION`, `PYTHON_VERSION` and `RUBY_VERSION` install a given
version anyway and make it the default, e.g. `GO_VERSION=go1.24.6
scripts/go.sh`.

Version managers
----
Language runtimes come from one manager per language, which the shell config
already loads: rustup (`.profile` puts `~/.cargo/bin` on PATH), gvm
(`.bashrc`), pyenv and rbenv (`.profile` and `.bashrc`). So the steps that
install them keep the installers from editing any shell files. mise installs
tools, not runtimes, and builds its `cargo:`, `go:` and `pipx:` tools with
these. Nothing needs Node any more (`.bashrc` still loads nvm if it's there).

Packages
====
`scripts/stow.sh [package...]` links a package's files into `~`, moving
anything in the way to `~/.dotfiles-backup/<time>/` first. The links point
into the checkout, so editing `~/.bashrc` edits the repo.

| Package | Links | Linked by |
|---|---|---|
| `terminal` | `.bashrc`, `.profile`, `.bash_aliases`, `.inputrc` | `stow` step |
| `git` | `.gitconfig`, `.gitignore` | `stow` step |
| `tmux` | `.tmux.conf`, `is_tty.sh` | `stow` step |
| `powerline` | `.config/powerline`, `.ipython` | `stow` step |
| `vim` | `.config/nvim` | `stow` step |
| `mise` | `.config/mise` | `stow` step |
| `shuck` | `.config/shuck` | `stow` step |
| `alacritty` | `.config/alacritty` | `desktop` step |
| `doing` | `.config/doing/config.yml` | `ruby` step |
| `ssh` | `.ssh/config`, a template with placeholder hosts | by hand |
| `x` | `xinitrc` | by hand |
| `gpu` | `.drirc`, options for the i965 driver | by hand |

Neovim tooling
====
LSP servers, formatters, linters and debuggers come from [mise](https://mise.jdx.dev)
rather than mason.nvim. `mise/.config/mise/config.toml` is the global fallback
toolset; a project's own `mise.toml` overrides it. `shuck/.config/shuck/shuck.toml`
is the fallback rule set for shuck, the shell language server.

The YAML, JSON and shell servers (rlsp-yaml, jsonvet, shuck) are built from
branches of my forks that carry fixes and features upstream doesn't have yet.
[docs/rust-lsps.md](docs/rust-lsps.md) lists what each fork changes, the bugs
found along the way, and what's left to report or send upstream.

TODO
====
 - The upstream reports and pull requests listed in
   [docs/rust-lsps.md](docs/rust-lsps.md#todo)
