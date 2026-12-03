dotfiles
===

My personal dotfiles

General Setup
====
```
git clone git@github.com:ccope/dotfiles.git ~/.dotfiles && cd ~/.dotfiles
./scripts/stow.sh
```
 - Scripts assume Ubuntu 16.04+
 - Scripts will install dependencies required for corresponding stowed configs or language tools
 - stow [folder] to symlink contents to ~/. Beware it doesn't overwrite existing files by default
 - Run language scripts (especially python) before running neovim for the first time

Neovim tooling
====
LSP servers, formatters, linters and debuggers come from [mise](https://mise.jdx.dev)
rather than mason.nvim. `mise/.config/mise/config.toml` is the global fallback
toolset; a project's own `mise.toml` overrides it. `shuck/.config/shuck/shuck.toml`
is the fallback rule set for shuck, the shell language server.
```
stow mise shuck && ./scripts/mise.sh   # install mise + the global tools
mise upgrade                           # update them
```

TODO
====
 - Make a non-root version of scripts
 - Add more gates around language plugins in vimrc
 - Add neovim gates to language scripts
