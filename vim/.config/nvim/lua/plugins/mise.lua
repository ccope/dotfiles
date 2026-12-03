-- LSP servers, formatters, linters and debuggers come from mise instead of
-- mason.nvim: see mise/.config/mise/config.toml for the global toolset, and
-- lua/config/mise.lua for how they get onto $PATH.
--
-- With mason-lspconfig disabled, LazyVim calls vim.lsp.enable() for every
-- configured server and resolves its command from $PATH. With mason disabled,
-- rustaceanvim and the clangd extra find `codelldb` on $PATH, and nvim-dap-go
-- and nvim-dap-python use `dlv` and `debugpy-adapter` from $PATH.
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  { "jay-babu/mason-nvim-dap.nvim", enabled = false },
}
