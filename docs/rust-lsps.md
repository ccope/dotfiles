Rust language servers
===

Neovim's YAML, JSON and shell language servers are Rust programs that mise
builds from the `nvim-build` branch of my forks
([mise/.config/mise/config.toml](../mise/.config/mise/config.toml)), set up in
[lua/plugins/lang.lua](../vim/.config/nvim/lua/plugins/lang.lua). They replaced
yaml-language-server, vscode-json-language-server and bash-language-server,
which all needed Node.

This page lists, for each server, what the fork changes, the bugs found while
testing it, and what the dotfiles do about them. The [TODO](#todo) at the end
covers what's left to report or send upstream. Status as of 2026-12-03.

The forks get rebased onto upstream. To rebuild one afterwards:
```bash
mise install --force cargo:https://github.com/ccope/rlsp   # or jsonvet, shuck
```

rlsp-yaml
====
- Upstream: [chdalski/rlsp](https://github.com/chdalski/rlsp), release
  0.14.0. 0.15.0 is pending in
  [chdalski/rlsp#100](https://github.com/chdalski/rlsp/pull/100).
- Fork: [ccope/rlsp `nvim-build`](https://github.com/ccope/rlsp/tree/nvim-build),
  two commits on upstream main (`c61327a`).
- Upstream takes issues only, not pull requests
  ([CONTRIBUTING.md](https://github.com/chdalski/rlsp/blob/main/CONTRIBUTING.md)),
  so the fork commits can only go up as references in issues.
- In the dotfiles: the `rlsp_yaml` server, with `schemaStore = true`. mise
  builds it with `default-features = false`, which leaves the formatter out,
  so YAML isn't formatted on save.

Fork changes
----
- **Schema redirects** (`1d05af4`).
  - **Problem:** 0.14.0 and main refuse every 3xx response, so a schema
    whose URL redirects never loads, and the only sign is a line in the log.
    That covers json.schemastore.org URLs, including the README's own
    `https://json.schemastore.org/github-workflow` example (301 to
    www.schemastore.org), and about 25 SchemaStore catalog entries served
    from GitHub release downloads (302).
  - **Change:** the fork follows up to 5 redirects. Each target is checked
    like the original URL, a redirect from https to another scheme is
    refused, and the 15 s timeout covers the whole chain.
  - **Known gap:** a relative `$ref` in a redirected schema resolves against
    the original URL instead of the final one.
- **`formatting` cargo feature** (`6906d16`).
  - **Change:** formatting moves behind a default-on feature. A build without
    it neither advertises nor answers document, range or on-type formatting,
    whatever `formatEnable` says.
  - **Why:** on 0.14.0 the formatter changed the data in 12 of the 273
    yaml-test-suite cases and dropped comments in about 30. It:
    - unquoted flow strings containing `,` `]` `{` `}`: `["a, b", c]` became
      `[a, b, c]`;
    - deleted whitespace-only lines inside `|` block scalars;
    - dropped comments on keys, in later documents and modelines, and tags:
      `- ! 12` became `- 12`.
  - **Since then:** unreleased main (0.15.0) keeps the data, comments and
    tags in every one of those cases that was re-checked; the full suite
    wasn't re-run. The gate may not be needed once 0.15.0 is out.
  - **Known gap:** about 75 integration tests that format aren't behind the
    feature, so they fail in a build without it.

Bugs
----
- **A security issue in schema fetching**, which affects 0.14.0, main and the
  fork. It is to be reported privately (the repository has GitHub's private
  vulnerability reporting turned on), so the details stay out of this public
  repo until then.
- **Every GitHub Actions workflow gets a `yaml11Boolean` warning** on its
  `on:` key (0.14.0, main).
- **`rlsp-yaml --version` starts the server** instead of printing the version
  (main).
- **Already fixed on main, not released:** diagnostics took time quadratic in
  line length. A one-line flow list of 200,000 items took 3.7 s on 0.14.0 and
  0.10 s on main.

Limitations
----
- Settings are flat keys only; nothing is read from a `yaml.*` section.
- Schemas only load over http(s), not from local files.
- Noisy default warnings: `flowSeq` and `yaml11Boolean`.

jsonvet
====
- Upstream: [simonvanlierde/jsonvet](https://github.com/simonvanlierde/jsonvet),
  release 4.1.1.
- Fork: [ccope/jsonvet `nvim-build`](https://github.com/ccope/jsonvet/tree/nvim-build),
  two commits on upstream `9fad367`. Upstream main is one commit ahead of that.
- In the dotfiles: the `jsonvet` server runs as
  `jsonvet lsp --schema-catalog`, with
  `schemaHosts = { "schemastore.org", "json-schema.org" }`. It formats on
  save and keeps comments.

Fork changes
----
Upstream's limits here are deliberate choices, and no upstream issue or PR
asks for most of these, so the first step is an issue explaining the use case
(the jsonls-plus-SchemaStore.nvim setup it replaces).

- **SchemaStore in the language server** (`36d59f9`).
  - **`jsonvet lsp --schema-catalog`:** looks each file up in the SchemaStore
    catalog by its path in the workspace folder. 4.1.1 and main refuse the
    flag: `jsonvet lsp` takes only `--stdio`, `--help` and `--version`.
  - **Any public HTTPS host:** upstream fetches only from schemastore.org
    hosts, which excludes 54% of the catalog's JSON entries. Hosts that are,
    or resolve to, loopback, private, link-local or other non-public
    addresses are refused, on every redirect.
  - **Linked schema files:** `$ref`s to other schema files are fetched, up to
    64 of them, and completion and hover use them too. Upstream documents
    external `$ref`s as unsupported, which rules out the schemas for
    `package.json` and `.eslintrc.json`.
  - **Retries:** after a network failure, downloads pause for 60 s, and a
    schema that can't be used is retried after 10 minutes. Upstream
    ([#237](https://github.com/simonvanlierde/jsonvet/pull/237)) stops
    downloading for the rest of the run.
  - **Result:** 12 of 20 common JSON files get a schema, up from 4.
- **`schemaHosts`** (`7e4ef08`).
  - **What it is:** an initialization option listing the hosts whose
    `$schema` URLs, from the file itself, the server follows. The schema
    files those link to must be on the same hosts. Only the editor's
    initialize request can set it, not repository settings.
  - **Upstream:** proposed in
    [simonvanlierde/jsonvet#374](https://github.com/simonvanlierde/jsonvet/issues/374)
    (open).

Bugs and limitations
----
- **Completion, hover and any later diagnostics stop at the first syntax
  error** in a file. Upstream:
  [#364](https://github.com/simonvanlierde/jsonvet/issues/364), with draft PR
  [#387](https://github.com/simonvanlierde/jsonvet/pull/387).
- **Two catalog schemas are refused.**
  - Renovate's schema goes over the 5,000,000-object size limit, which
    counts `$ref` expansions.
  - Vercel's fails jsonvet's meta-schema check, and the log note quotes a
    44 KB subschema. The cause isn't investigated yet.
- **`anyOf` errors are less specific** than jsonls's.

shuck
====
- Upstream: [ewhauser/shuck](https://github.com/ewhauser/shuck), release
  0.2.12.
- Fork: [ccope/shuck `nvim-build`](https://github.com/ccope/shuck/tree/nvim-build),
  one commit on upstream main (`a38852e`).
- In the dotfiles:
  - the `shuck` server, with `server.hover.commandDocs` on;
  - its formatting turned off in `on_attach`, so conform keeps formatting
    shell files with shfmt;
  - the fallback rules in
    [shuck/.config/shuck/shuck.toml](../shuck/.config/shuck/shuck.toml).

Fork changes
----
- **Command documentation on hover** (`5420060`).
  - **What:** an opt-in `server.hover.commandDocs` setting. Hovering a
    command that isn't a shell function shows bash's `help` text for a bash
    builtin in a bash or sh file, and the start of the `man` page for
    anything else. zsh and mksh builtins show nothing, since both texts
    would describe a different command.
  - **Safety:** `bash` and `man` run without a shell, with a timeout and a
    cap on the output read. Results are cached.
  - **Status:** draft PR [ccope/shuck#1](https://github.com/ccope/shuck/pull/1);
    nothing upstream yet.

Formatter bugs (0.2.12)
----
These are why the dotfiles keep shfmt. No upstream issues exist for them.
1. **A multi-line `(( ))` breaks.** The backslash-newline becomes `\ \`,
   which bash rejects at run time ("operand expected"):
   ```bash
   (( a = 1 + \
      2 ))
   ```
2. **A quoted string in an array literal loses its backslash-newline,** and
   the next line is re-indented, which changes the value: `"foo \⏎  bar"`
   (`foo   bar`) comes out as a two-line string with a tab.
   ```bash
   a=("foo \
     bar" baz)
   ```
3. **Comment lines are dropped from an empty case arm** whose comment starts
   on the pattern line. Only `# a` is kept:
   ```bash
   case $1 in
   -*)	# a
   	# b
   	;;
   esac
   ```
4. **It isn't idempotent.**
   - Formatting the output of case 1 again adds another `\ \` every time.
   - Other files settle only after a second pass.
5. **Parse errors go to stdout,** with stderr empty and exit status 2, in
   both stdin and file mode.

Limitations
----
- **The formatter ignores `.editorconfig`.** shuck indents with tabs where
  shfmt follows the file's settings.
- **A `.sh` file without a shebang is parsed as POSIX sh,** so `[[` is a
  parse error. A `per-file-shell` entry in `.shuck.toml` or `--dialect bash`
  overrides it
  ([ewhauser/shuck#1250](https://github.com/ewhauser/shuck/issues/1250)).

nvim-lint's rumdl linter
====
rumdl is a linter, not a language server, but it's the same kind of
workaround.
- **Problem:** rumdl 0.2.52 and later print diagnostics for stdin input on
  stdout, while nvim-lint's `rumdl` linter reads stderr, so it reports
  nothing.
- **Fork:** [ccope/nvim-lint `rumdl-stdout`](https://github.com/ccope/nvim-lint/tree/rumdl-stdout)
  reads stdout for 0.2.52 and later and stderr before that, choosing from
  `rumdl --version`. Draft: [ccope/nvim-lint#1](https://github.com/ccope/nvim-lint/pull/1).
- **Upstream:** nvim-lint takes pull requests on Codeberg, where this one is
  open:
  [mfussenegger/nvim-lint#26](https://codeberg.org/mfussenegger/nvim-lint/pulls/26).
- **In the dotfiles:** the `url`/`branch` override in `lang.lua` and the pin
  in `lazy-lock.json`.

TODO
====
rlsp-yaml (issues only):
- [ ] Report the schema-fetching security issue privately, through the
      repository's Security tab. Do this first.
- [ ] Fix the relative-`$ref` gap in the redirect commit (`1d05af4`), then
      file an issue about redirects that links it.
- [ ] File: `yaml11Boolean` warns on the `on:` key of GitHub Actions
      workflows.
- [ ] File: `rlsp-yaml --version` starts the server.
- [ ] When 0.15.0 is out, re-run the formatter checks on it.
  - If it passes: drop `default-features = false` from the mise config and
    the `6906d16` commit.
  - Otherwise: file what's still broken, and an issue proposing the
    `formatting` feature (gating its integration tests first).

jsonvet:
- [ ] Follow up on [#374](https://github.com/simonvanlierde/jsonvet/issues/374);
      once the maintainer agrees on a shape, open a PR from `7e4ef08`.
- [ ] Open an issue for the catalog in the language server, any public host,
      linked `$ref`s and retries (`36d59f9`). Split it into PRs the way the
      maintainer prefers.
- [ ] Find why Vercel's schema fails the meta-schema check, then file it with
      the Renovate size limit.
- [ ] Rebase `nvim-build` onto upstream main.

shuck:
- [ ] Open an upstream PR, or an issue first, for command documentation on
      hover, from [ccope/shuck#1](https://github.com/ccope/shuck/pull/1).
- [ ] File the formatter bugs 1–5, with the repros above.
- [ ] Once they're fixed, compare its formatting with shfmt again. Then
      decide whether to drop the `on_attach` override and use shuck's
      formatter.

nvim-lint:
- [ ] When [Codeberg #26](https://codeberg.org/mfussenegger/nvim-lint/pulls/26)
      merges, drop the `url`/`branch` override in `lang.lua` and update the
      `lazy-lock.json` pin.

When upstream has everything a fork carries, point mise back at the released
crate and delete the fork's branch.
