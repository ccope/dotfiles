-- Overrides of LazyVim's language extras that swap their Node-based tools for
-- native binaries installed by mise (mise/.config/mise/config.toml). Python's
-- switch from pyright to ty is `vim.g.lazyvim_python_lsp` in config/options.lua.
return {
  -- bash: shuck (Rust) instead of the util.dot extra's bash-language-server
  -- and the shellcheck it ran. shuck has its own checks (and honours
  -- `# shellcheck disable=` comments), quick fixes, completion, hover,
  -- go-to-definition and rename. conform still formats with shfmt. mise
  -- builds it from the nvim-build branch of ccope/shuck, whose hover also
  -- shows bash's `help` for builtins and man pages for other commands.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = { enabled = false },
        shuck = {
          cmd = { "shuck", "server" },
          filetypes = { "sh", "bash", "zsh", "ksh" },
          root_markers = { ".shuck.toml", "shuck.toml", ".git" },
          init_options = { server = { hover = { commandDocs = true } } },
          -- shuck 0.2's formatter can change what a script does: it breaks
          -- `(( ... ))` split over lines, rewrites strings in array literals
          -- and drops comments in empty case arms. Without this, LazyVim
          -- would format zsh buffers with it on save (conform's shfmt only
          -- covers `sh`, which is also what bash files get).
          on_attach = function(client)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },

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

  -- yaml: rlsp-yaml (Rust) instead of the yaml extra's yaml-language-server.
  -- The extra is off in lazyvim.json: all it added was yamlls fed with
  -- SchemaStore.nvim's map, and rlsp-yaml's built-in SchemaStore lookup reads
  -- the same catalog, fetched live. mise builds it from the nvim-build branch
  -- of ccope/rlsp, which follows schema redirects, without the formatter, so
  -- YAML is not formatted on save (see mise/.config/mise/config.toml).
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rlsp_yaml = {
          cmd = { "rlsp-yaml" },
          filetypes = { "yaml", "yaml.docker-compose", "yaml.gitlab", "yaml.helm-values" },
          root_markers = { ".git" },
          init_options = { schemaStore = true },
        },
      },
    },
  },

  -- json: jsonvet (Rust) instead of the json extra's jsonls with SchemaStore.nvim.
  -- The extra is off in lazyvim.json, so this adds back its json5 parser. mise
  -- builds it from the nvim-build branch of ccope/jsonvet, whose
  -- `lsp --schema-catalog` takes a file's schema from SchemaStore's catalog by
  -- name, from any public HTTPS host and with the schema files it links to
  -- (see mise/.config/mise/config.toml). It checks, formats on save (keeping
  -- comments), and completes and describes schema properties.
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "json5" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jsonvet = {
          cmd = { "jsonvet", "lsp", "--schema-catalog" },
          filetypes = { "json", "jsonc", "json5", "jsonl" },
          root_markers = { "jsonvet.toml", ".git" },
          init_options = {
            -- A file's own `$schema` URL is followed only on these hosts (and
            -- their subdomains), as is every schema file it links to; other
            -- hosts get a note in :LspLog and the catalog applies instead.
            schemaHosts = { "schemastore.org", "json-schema.org" },
          },
        },
      },
    },
  },

  -- markdown: rumdl (Rust) instead of markdownlint-cli2 for linting and fixes.
  {
    "mfussenegger/nvim-lint",
    optional = true,
    -- rumdl >= 0.2.52 prints diagnostics for stdin input on stdout, but
    -- upstream's rumdl linter still reads stderr. Track the fork's fix (also
    -- pinned in lazy-lock.json) until it lands upstream, then drop these two.
    url = "https://github.com/ccope/nvim-lint.git",
    branch = "rumdl-stdout",
    opts = function(_, opts)
      opts.linters_by_ft.markdown = { "rumdl" }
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
      -- No markdown-toc (Node): marksman's code actions create and update a
      -- table of contents. prettier only runs where a project installs it.
      for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
        opts.formatters_by_ft[ft] = { "prettier", "rumdl" }
      end
    end,
  },
}
