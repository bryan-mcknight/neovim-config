return {
	{ "folke/tokyonight.nvim", priority = 1000, lazy = true },
	{ "olimorris/onedarkpro.nvim", priority = 900, lazy = true },
	{
		dir = "~/.config/nvim/lua/_color",
		lazy = false,
		priority = 900,
		init = function()
			require("_color").setup()
		end,
	},
}
