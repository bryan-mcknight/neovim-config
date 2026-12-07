return {
	{
		"mason-org/mason.nvim",
		opts = {},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {},
		config = function(_, opts)
			require("mason-lspconfig").setup(opts)
			vim.lsp.config("ruby_lsp", {
				cmd = { "sh", "-c", 'exec "$(mise which ruby-lsp)" "$@"', "--" },
			})
		end,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = {
				"lua_ls",
				"ruby-lsp",
				"tailwindcss-language-server",
			},
		},
	},
}
