return {
	"lewis6991/gitsigns.nvim",
	opts = {
		on_attach = function(bufnr)
			local gitsigns = require("gitsigns")
			local function map(lhs, rhs, desc)
				vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
			end

			map("]h", function()
				gitsigns.nav_hunk("next")
			end, "Next git hunk")
			map("[h", function()
				gitsigns.nav_hunk("prev")
			end, "Previous git hunk")
			map("<leader>hs", gitsigns.stage_hunk, "Stage git hunk")
			map("<leader>hr", gitsigns.reset_hunk, "Reset git hunk")
			map("<leader>hp", gitsigns.preview_hunk, "Preview git hunk")
		end,
	},
}
