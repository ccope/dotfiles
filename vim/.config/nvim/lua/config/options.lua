-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Python type checking/LSP from ty (Rust, installed by mise) instead of pyright
vim.g.lazyvim_python_lsp = "ty"

local opt = vim.opt
opt.guifont = "SauceCodePro Nerd Font Mono:h10"
opt.mouse = ""
