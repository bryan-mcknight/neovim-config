return {
	"stevearc/conform.nvim",
	opts = {

		formatters_by_ft = {
			eruby = { "htmlbeautifier" },
			javascript = { "prettierd" },
			lua = { "stylua" },
			ruby = { "rubocop" },
		},

		format_on_save = function(bufnr)
			local project = require("config.projects").find(vim.api.nvim_buf_get_name(bufnr))
			local ft = vim.bo[bufnr].filetype

			if project and project.format_on_save and vim.tbl_contains(project.format_on_save.ignore_filetypes, ft) then
				return
			end

			-- These options will be passed to conform.format()
			return { timeout_ms = 1000, lsp_format = "fallback" }
		end,
	},
}
