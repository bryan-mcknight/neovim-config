return {
	"neovim/nvim-lspconfig",
	dependencies = {
		-- Useful status updates for LSP.
		{ "j-hui/fidget.nvim", opts = {} },
		-- Allows extra capabilities provided by blink.cmp
		"saghen/blink.cmp",
	},
	config = function()
		-- Keymaps and buffer-local behavior on LSP attach
		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
			callback = function(event)
				local map = function(keys, func, desc, mode)
					mode = mode or "n"
					vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
				end
				map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
				map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })
				map("grr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")
				map("gri", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")
				map("grd", require("telescope.builtin").lsp_definitions, "[G]oto [D]efinition")
				map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
				map("gO", require("telescope.builtin").lsp_document_symbols, "Open Document Symbols")
				map("gW", require("telescope.builtin").lsp_dynamic_workspace_symbols, "Open Workspace Symbols")
				map("grt", require("telescope.builtin").lsp_type_definitions, "[G]oto [T]ype Definition")

				---@param client vim.lsp.Client
				---@param method vim.lsp.protocol.Method
				---@param bufnr? integer
				---@return boolean
				local function client_supports_method(client, method, bufnr)
					return client:supports_method(method, bufnr)
				end

				local client = vim.lsp.get_client_by_id(event.data.client_id)
				if
					client
					and client_supports_method(
						client,
						vim.lsp.protocol.Methods.textDocument_documentHighlight,
						event.buf
					)
				then
					local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						buffer = event.buf,
						group = highlight_augroup,
						callback = vim.lsp.buf.document_highlight,
					})
					vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
						buffer = event.buf,
						group = highlight_augroup,
						callback = vim.lsp.buf.clear_references,
					})
					vim.api.nvim_create_autocmd("LspDetach", {
						group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
						callback = function(event2)
							vim.lsp.buf.clear_references()
							vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
						end,
					})
				end

				if
					client
					and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf)
				then
					map("<leader>th", function()
						vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
					end, "[T]oggle Inlay [H]ints")
				end
			end,
		})

		-- Diagnostics UI
		vim.diagnostic.config({
			severity_sort = true,
			float = { border = "rounded", source = "if_many" },
			underline = { severity = vim.diagnostic.severity.ERROR },
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = "󰅚 ",
					[vim.diagnostic.severity.WARN] = "󰀪 ",
					[vim.diagnostic.severity.INFO] = "󰋽 ",
					[vim.diagnostic.severity.HINT] = "󰌶 ",
				},
			},
			virtual_text = {
				source = "if_many",
				spacing = 2,
				format = function(diagnostic)
					local diagnostic_message = {
						[vim.diagnostic.severity.ERROR] = diagnostic.message,
						[vim.diagnostic.severity.WARN] = diagnostic.message,
						[vim.diagnostic.severity.INFO] = diagnostic.message,
						[vim.diagnostic.severity.HINT] = diagnostic.message,
					}
					return diagnostic_message[diagnostic.severity]
				end,
			},
		})

		-- Capabilities applied to every server
		vim.lsp.config("*", {
			capabilities = require("blink.cmp").get_lsp_capabilities(),
		})

		-- Per-server overrides on top of nvim-lspconfig's defaults.
		-- Only list servers here that need settings different from the defaults.
		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					diagnostics = { globals = { "vim" } },
					workspace = { checkThirdParty = false },
				},
			},
		})

		-- Resolve version-sensitive servers through mise, picking the right
		-- runtime version per project from config.projects instead of a
		-- .mise.toml file in the project root.
		local projects = require("config.projects")

		local function mise_cmd(tool, ...)
			local extra_args = { ... }
			return function(dispatchers, config)
				local project = projects.find(config.root_dir or "")
				-- `mise exec` (not `mise which` + raw exec) so PATH itself
				-- carries mise's ruby/node bin dir. ruby_lsp in particular
				-- re-execs itself as `bundle exec ruby-lsp` internally,
				-- which does a bare PATH lookup for `bundle` -- without
				-- this, that lookup falls through to the system Ruby.
				local cmd = { "mise", "exec", "--", tool }
				for _, arg in ipairs(extra_args) do
					table.insert(cmd, arg)
				end
				return vim.lsp.rpc.start(cmd, dispatchers, {
					cwd = config.root_dir,
					env = projects.mise_env(project),
				})
			end
		end

		vim.lsp.config("ruby_lsp", { cmd = mise_cmd("ruby-lsp") })
		vim.lsp.config("tailwindcss", { cmd = mise_cmd("tailwindcss-language-server", "--stdio") })
		vim.lsp.config("elixirls", { cmd = mise_cmd("elixir-ls") })

		-- typescript-language-server doesn't bundle `typescript` and mise
		-- installs each npm tool in its own isolated directory, so it can't
		-- find it on its own; point tsserver.path at mise's npm:typescript
		-- install via initializationOptions (there's no CLI flag for this).
		-- Pinned below 7.x: TS 7 is the new native (Go) compiler and no
		-- longer ships lib/tsserver.js, which typescript-language-server
		-- requires.
		local typescript_lib = vim.fn.system("mise where npm:typescript"):gsub("%s+$", "") .. "/node_modules/typescript/lib"
		vim.lsp.config("ts_ls", {
			cmd = mise_cmd("typescript-language-server", "--stdio"),
			init_options = {
				tsserver = { path = typescript_lib },
				-- Without a jsconfig/tsconfig restricting the project,
				-- tsserver otherwise suggests every exported symbol from
				-- every JS file in the project (e.g. every Stimulus
				-- controller) for any bare identifier completion.
				preferences = { includeCompletionsForModuleExports = false },
			},
		})

		-- vim.lsp.config() only defines a server; mason-lspconfig auto-enables
		-- Mason-managed servers, but these aren't Mason-managed, so they need
		-- an explicit enable or they never attach to any buffer.
		vim.lsp.enable({ "ruby_lsp", "tailwindcss", "ts_ls", "elixirls" })
	end,
}
