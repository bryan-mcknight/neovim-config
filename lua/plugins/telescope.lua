local function builtin(picker, opts)
	return function()
		require("telescope.builtin")[picker](opts)
	end
end

return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	keys = {
		{ "<leader><leader>", builtin("find_files"), desc = "Find files" },
		{ "<leader>/", builtin("live_grep"), desc = "Live grep root" },
		{ "<leader>fb", builtin("buffers"), desc = "Find buffers" },
		{ "<leader>fh", builtin("help_tags"), desc = "Search Neovim help" },
		{ "<leader>r", builtin("resume"), desc = "Resume previous search" },
		{ "<leader>fn", builtin("find_files", { cwd = vim.fn.stdpath("config") }), desc = "Find Neovim config files" },
		{ "<leader>gn", builtin("live_grep", { cwd = vim.fn.stdpath("config") }), desc = "Grep Neovim config files" },
		{ "<leader>fp", builtin("find_files", { cwd = "~/Projects/Coding" }), desc = "Find project files (Coding dir)" },
		{ "<leader>gp", builtin("live_grep", { cwd = "~/Projects/Coding" }), desc = "Grep project files (Coding dir)" },
		{
			"<leader>ct",
			builtin("colorscheme", { enable_preview = true, ignore_builtins = true }),
			desc = "Select Colorscheme",
		},
	},
	opts = {
		extensions = {
			fzf = {
				fuzzy = true,
				override_generic_sorter = true,
				override_file_sorter = true,
				case_mode = "smart_case",
			},
		},
	},
	config = function(_, opts)
		require("telescope").setup(opts)
		require("telescope").load_extension("fzf")
	end,
}
