return {
	"<leader>ct",
	function()
		require("telescope.builtin").colorscheme({
			enable_preview = true,
			ignore_builtins = true,
		})
	end,
	desc = "Select Colorscheme",
}
