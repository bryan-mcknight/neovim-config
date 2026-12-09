return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	cmd = { "ConformInfo", "FormatDisable", "FormatEnable" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format()
			end,
			mode = { "n", "v" },
			desc = "Format file using conform",
		},
	},
	config = function(_, opts)
		require("conform").setup(opts)

		vim.api.nvim_create_user_command("FormatDisable", function(args)
			if args.bang then
				vim.b.disable_autoformat = true
			else
				vim.g.disable_autoformat = true
			end
		end, { desc = "Disable autoformat-on-save (! for just this buffer)", bang = true })

		vim.api.nvim_create_user_command("FormatEnable", function()
			vim.b.disable_autoformat = false
			vim.g.disable_autoformat = false
		end, { desc = "Re-enable autoformat-on-save" })
	end,
	opts = {
		formatters = {
			rubocop = {
				command = "bundle",
				args = { "exec", "rubocop", "--server", "-a", "-f", "quiet", "--stderr", "--stdin", "$FILENAME" },
				cwd = function(self, ctx)
					return vim.fs.root(ctx.dirname, "Gemfile")
				end,
			},
		},

		formatters_by_ft = {
			eruby = { "htmlbeautifier" },
			javascript = { "prettierd" },
			lua = { "stylua" },
			ruby = function(bufnr)
				local lockfile = vim.fs.find("Gemfile.lock", {
					upward = true,
					path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":h"),
				})[1]
				if lockfile then
					for line in io.lines(lockfile) do
						if line:match("^%s+rubocop %(") then
							return { "rubocop" }
						end
					end
				end
				return { "rubyfmt" }
			end,
		},

		format_on_save = function(bufnr)
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return
			end

			local project = require("config.projects").find(vim.api.nvim_buf_get_name(bufnr))
			local ft = vim.bo[bufnr].filetype

			if project and project.format_on_save and vim.tbl_contains(project.format_on_save.ignore_filetypes, ft) then
				return
			end

			return { timeout_ms = 1000, lsp_format = "fallback" }
		end,
	},
}
