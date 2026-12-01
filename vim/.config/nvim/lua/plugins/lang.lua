-- Overrides of LazyVim's language extras that swap their Node-based tools for
-- native binaries installed by mise (mise/.config/mise/config.toml). Python's
-- switch from pyright to ty is `vim.g.lazyvim_python_lsp` in config/options.lua.
return {
  -- docker: Docker's docker-language-server (Go) handles Dockerfile and Compose
  -- files, replacing the docker extra's two Node servers.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        dockerls = { enabled = false },
        docker_compose_language_service = { enabled = false },
        docker_language_server = {},
      },
    },
  },

  -- markdown: rumdl (Rust) instead of markdownlint-cli2 for linting and fixes.
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft.markdown = { "rumdl" }
      -- rumdl >= 0.2.52 prints diagnostics for stdin input on stdout, but
      -- nvim-lint's rumdl definition still reads stderr.
      opts.linters.rumdl = { stream = "stdout" }
    end,
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      -- Like the extra's markdownlint-cli2 setup: only let rumdl rewrite the
      -- buffer when it has reported something to fix.
      opts.formatters.rumdl = {
        condition = function(_, ctx)
          return #vim.tbl_filter(function(d)
            return d.source == "rumdl"
          end, vim.diagnostic.get(ctx.buf)) > 0
        end,
      }
      for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
        opts.formatters_by_ft[ft] = { "prettier", "rumdl", "markdown-toc" }
      end
    end,
  },
}
