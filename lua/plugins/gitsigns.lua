return {
	"lewis6991/gitsigns.nvim",
	config = function()
		local gitsigns = require("gitsigns")
		gitsigns.setup({})

		vim.keymap.set("n", "]h", gitsigns.next_hunk, { desc = "Next git hunk" })
		vim.keymap.set("n", "[h", gitsigns.prev_hunk, { desc = "Previous git hunk" })
		vim.keymap.set("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage git hunk" })
		vim.keymap.set("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset git hunk" })
		vim.keymap.set("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview git hunk" })
	end,
}
