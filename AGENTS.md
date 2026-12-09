# AGENTS.md

Neovim config (lazy.nvim). Conventions for agents working on this repo across machines.

## Structure

- `init.lua` — entry point, just requires `config.lazy`.
- `lua/config/` — core editor config (`options.lua`, `keymaps.lua`), plus `lazy.lua` (bootstraps lazy.nvim and loads `lua/plugins/`).
- `lua/plugins/*.lua` — one file per plugin, each returning a lazy.nvim plugin spec table.
- `lua/config/projects/*.lua` — one file per project with special-cased settings (see below). `init.lua` in that directory auto-discovers every file.
- `scripts/setup.sh` — idempotent one-time machine setup (see below). Run with `bash scripts/setup.sh`, no execute bit required.

## Style

- Tabs for indentation, double-quoted strings — match the existing files, don't reformat untouched code.
- No code comments except where genuinely non-obvious (mise/project-override plumbing already has some — keep that standard, don't add comments to straightforward lazy.nvim specs).

## Adding a new LSP

Before adding any server, decide its install path — don't default to either one:

- **Mason** (`mason.lua`'s `ensure_installed`) when the server's correctness doesn't depend on a per-project runtime version (e.g. `jsonls`, `marksman`, `dockerls`, `docker_compose_language_service`). `mason-lspconfig` auto-enables anything Mason installs — no extra `vim.lsp.enable` call needed.
- **mise** (`mise_cmd` pattern below) when the server's behavior genuinely depends on the project's language runtime version (Ruby, Elixir/Erlang, Node-coupled tools like Tailwind/TS). mise-wrapped servers are **not** Mason-managed, so they must be added to `vim.lsp.enable({...})` in `nvim-lspconfig.lua` by hand — `vim.lsp.config()` alone only defines the server, it never attaches to a buffer on its own.

When in doubt, default to Mason — it's less wiring, and only move a server to mise once you actually hit a version-mismatch problem.

## LSP + mise

Version-sensitive LSP servers (currently `ruby_lsp`, `tailwindcss`) are **not** installed or pinned via Mason. They're configured in `lua/plugins/nvim-lspconfig.lua` with a `cmd` function (`mise_cmd`) that shells out through `mise which <tool>`, so the binary and its runtime version are resolved by mise at spawn time, scoped to that buffer's `root_dir`.

Rules that follow from this:

- **Never add a `.mise.toml` (or similar) to a project directory to make this work.** The version should come from whatever idiomatic file already exists for that language (`.ruby-version`, `Gemfile`'s `ruby "x.x.x"` line, `.nvmrc`, etc.) — mise reads those directly from `cwd` once the relevant setting is enabled (see `scripts/setup.sh`).
- A project only needs a file under `lua/config/projects/` when it needs something mise can't infer: `format_on_save.ignore_filetypes` (conform.nvim won't format those filetypes in that project), or an explicit `mise = { tool = "version" }` fallback for a project with no idiomatic version file at all. Don't add a `mise` table "just in case" — only when the project genuinely has no other version source.
- Adding a new per-project override: create `lua/config/projects/<name>.lua` returning `{ match = "<lua pattern on full buffer path>", format_on_save = {...}?, mise = {...}? }`.
- Adding a new mise-wrapped LSP server: add a `vim.lsp.config("<server>", { cmd = mise_cmd("<binary>", ...) })` call in `nvim-lspconfig.lua`, add it to the `vim.lsp.enable({...})` call right after, and add the corresponding mise tool (e.g. `gem:foo`, `npm:@scope/foo`) to `REQUIRED_MISE_TOOLS` in `scripts/setup.sh`.

## Machine setup

Any one-time setup a fresh machine needs must be codified in `scripts/setup.sh`, not written down as a manual step. The script is idempotent:

- `bash scripts/setup.sh` — applies whatever's missing (enables required mise idiomatic-version-file settings, installs required global mise-backed LSP tools).
- `bash scripts/setup.sh --check` — verifies the machine is configured correctly without changing anything; exits non-zero and prints `FAIL: ...` lines if not.

Mason still handles plugin-managed tooling that isn't version-sensitive per project (e.g. `lua_ls`) via `mason-tool-installer`'s `ensure_installed`, which is already self-installing on `:Lazy sync` / startup — no separate script step needed for those.
