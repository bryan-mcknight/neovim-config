# AGENTS.md

Neovim config built on lazy.nvim, shared across Omarchy (Arch), macOS and Debian machines. This
file is the contract for any agent changing it. Read it before editing anything.

## Layout

- `init.lua`: entry point. Only requires `config.lazy`.
- `lua/config/lazy.lua`: bootstraps lazy.nvim, loads `options` and `keymaps`, imports every spec
  under `lua/plugins/`, then applies the saved colorscheme.
- `lua/config/options.lua`: editor options and plugin-independent autocmds.
- `lua/config/keymaps.lua`: keymaps that belong to no plugin. Plugin keymaps live in that plugin's
  spec (see below).
- `lua/config/colorscheme.lua`: applies `colorscheme.txt` at startup and rewrites it on every
  `:colorscheme` change. `colorscheme.txt` is tracked on purpose so the theme follows Bryan across
  machines; commit its changes like any other file.
- `lua/config/projects/`: per-project overrides, one file per project. `init.lua` there
  auto-discovers every file.
- `lua/plugins/<plugin>.lua`: one file per plugin, returning a lazy.nvim spec. A file may also hold
  plugins that exist only to extend it (e.g. `mason.lua` holds mason, mason-lspconfig and
  mason-tool-installer).
- `scripts/setup.sh`: idempotent machine setup and health check (see Machine setup).
- `lazy-lock.json`: exact plugin commits. Always committed.

## Style

- Tabs, double-quoted strings. Match existing files; don't reformat code you aren't changing.
- No comments in plugin specs. Comments are only for non-obvious plumbing (the mise and
  project-override code has some; keep that standard). Never paste a plugin README's example
  comments into a spec.

## Writing a plugin spec

- Configure through `opts`. Use a `config` function only when setup needs more than `setup(opts)`;
  it then takes `(_, opts)` and calls `require("<plugin>").setup(opts)` itself, because defining
  `config` makes lazy.nvim skip its own `setup(opts)` call.
- Put keymaps in the spec's `keys` table so they show in which-key and lazy-load the plugin. Only
  buffer-local maps (LSP attach, gitsigns `on_attach`) are set in code.
- Give every plugin a load trigger (`event`, `cmd`, `keys`, `ft`) unless it must run at startup.
  Startup plugins say so with `lazy = false`, plus `priority = 1000` if they must load first (e.g.
  snacks for the dashboard).
- Highlight overrides go in a `ColorScheme` autocmd so they survive a theme change.
- When typing `opts` with `---@type <plugin>.Config`, put `---@module "<module>"` above it.
  lazydev only feeds lua_ls a plugin's types when the file requires or names that module;
  without it the type shows as undefined.
- Before adding a plugin, check it is maintained and not already covered by an installed one (snacks
  and nvim 0.12 built-ins cover a lot). Read the installed README
  (`~/.local/share/nvim/lazy/<plugin>/README.md`) for its current API instead of writing from
  memory.
- Avoid private APIs (`vim.*._foo`, `require("plugin.internal...")`) when a public one exists.

## Plugin versions

`lazy-lock.json` is the source of truth. Update plugins with `:Lazy update`, check nothing broke
(see Verifying a change), and commit the lock file together with any config the update needed.
`scripts/setup.sh` runs `:Lazy! restore`, so every machine runs exactly the locked commits.

## Adding an LSP server

Pick the install path deliberately:

- **Mason** (`ensure_installed` in `lua/plugins/mason.lua`) when the server doesn't depend on the
  project's language runtime version (`jsonls`, `marksman`, `dockerls`, `lua_ls`). mason-lspconfig
  enables everything Mason installs; no `vim.lsp.enable` call is needed.
- **mise** when the server must run on the project's own runtime version (Ruby, Elixir, the
  Node-coupled Tailwind and TypeScript servers). Add `vim.lsp.config("<server>", { cmd =
  mise_cmd("<binary>", ...) })` in `lua/plugins/nvim-lspconfig.lua`, add the server to the
  `vim.lsp.enable({...})` call there (mise servers aren't Mason-managed, so nothing else enables
  them), and add its mise tool to `REQUIRED_MISE_TOOLS` in `scripts/setup.sh`.

Default to Mason; move a server to mise only after hitting a real version mismatch. Never install
the same server through both: Mason's `bin` directory is first on nvim's PATH and silently shadows
the mise copy, including inside the server's own subprocesses. When moving a server off Mason,
uninstall it there (`:MasonUninstall <name>`); removing it from `ensure_installed` doesn't.

Formatters follow the same rule: conform's formatters come from Mason unless they must come from the
project's bundle (e.g. `rubocop`, `htmlbeautifier` via the project's Ruby). `rubocop` runs via
`bundle exec` against the project's own Gemfile — it reads project-specific `.rubocop.yml`
plugins (rubocop-rails, rubocop-rspec, etc.) that only exist in that bundle, so it can't be
Mason-managed. `lua/plugins/conform.lua`'s `ruby` formatter checks `Gemfile.lock` for a `rubocop`
line and falls back to Mason's standalone `rubyfmt` when the project doesn't have it, so ruby
files still get some formatting either way instead of silently getting none.

### mise-wrapped servers

`mise_cmd` starts the server through `mise exec` with `cwd` set to the buffer's `root_dir`, so mise
picks the runtime version from that project's idiomatic version file.

- Never add a `.mise.toml` to a project to make this work. The version comes from the file the
  project already has (`.ruby-version`, the `ruby` line in `Gemfile`, `.nvmrc`), which mise reads
  once `scripts/setup.sh` has enabled idiomatic version files.
- `ruby_lsp` is the exception to "add a mise tool": ruby-lsp must be installed into each project's
  own Ruby (it re-execs inside that project's bundle), so its launcher runs `gem install ruby-lsp`
  into that Ruby on first use. Don't add `gem:ruby-lsp` to mise; mise's gem backend isolates
  `GEM_HOME` and can't see the project's gems.

### Per-project overrides

Add `lua/config/projects/<name>.lua` only when a project needs something mise can't infer. It
returns `{ match = "<lua pattern on full buffer path>", format_on_save = {...}?, mise = {...}? }`:

- `format_on_save.ignore_filetypes`: filetypes conform must not format in that project.
- `mise = { <tool> = "<version>" }`: only for a project with no idiomatic version file at all.
  Never add it "just in case".

## Machine setup

`bash scripts/setup.sh` turns a fresh Omarchy, macOS or Debian machine into a working setup, and is
safe to re-run. In order, it:

1. Installs missing system packages (pacman, Homebrew, or apt). Debian stable's neovim and
   tree-sitter-cli are too old, so Debian gets those two from mise instead.
2. Enables mise idiomatic version files and installs the global mise tools.
3. Restores plugins to `lazy-lock.json`, installs Mason tools, and installs treesitter parsers.
4. Runs the check below.

`bash scripts/setup.sh --check` changes nothing. It verifies the commands, versions, mise settings
and tools, that plugins match the lock file, that Mason tools and treesitter parsers are installed,
and that nvim starts without messages. It prints `FAIL: ...` lines and exits non-zero on problems.

Any new machine requirement goes into `scripts/setup.sh` (install step and check), never into a
manual step or a doc. Plugin-level tooling still belongs in the plugin specs (Mason
`ensure_installed`, the treesitter `parsers` list); the script reads those lists from the specs.

## Verifying a change

Run these from the repo root before reporting a change as done:

- `bash scripts/setup.sh --check`: must pass.
- For a plugin change, exercise the behavior headlessly (`nvim --headless <file> -c "lua ..."`),
  and run `:checkhealth <plugin>` where the plugin provides one.
- For an LSP change, open a real file from an affected project headlessly, wait for
  `vim.lsp.get_clients({ name = "<server>" })[1].initialized`, and read new lines in
  `~/.local/state/nvim/lsp.log`.

Config changes need a full nvim restart; `:source $MYVIMRC` doesn't reload already-required plugin
modules.
