-- Make mise-managed tools visible to neovim (replaces mason.nvim's PATH setup).
--
-- A shell with `mise activate` (.bashrc) already has every tool on $PATH. If
-- nvim was started from somewhere else (a desktop launcher, a non-interactive
-- shell), prepend the shims, like mason prepended its bin dir. Shims pick the
-- version from the nearest mise.toml, falling back to the global
-- ~/.config/mise/config.toml.
if vim.env.MISE_SHELL then
  return
end

local data_home = vim.env.XDG_DATA_HOME or vim.fs.joinpath(vim.env.HOME, ".local", "share")
local shims = vim.fs.joinpath(vim.env.MISE_DATA_DIR or vim.fs.joinpath(data_home, "mise"), "shims")
if vim.fn.isdirectory(shims) == 0 then
  return
end

local path = vim.env.PATH or ""
if not vim.tbl_contains(vim.split(path, ":", { plain = true }), shims) then
  vim.env.PATH = shims .. ":" .. path
end
