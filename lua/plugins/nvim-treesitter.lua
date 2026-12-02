return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ensure_installed = { "c", "caddy", "dockerfile", "lua", "vim", "vimdoc", "javascript", "html", "ruby" }
		require("nvim-treesitter").install(ensure_installed)

		vim.api.nvim_create_autocmd("FileType", {
			pattern = ensure_installed,
			callback = function()
				vim.treesitter.start()
				vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})

		local function increment_selection()
			if vim.treesitter.get_parser(nil, nil, { error = false }) then
				require("vim.treesitter._select").select_parent(vim.v.count1)
			end
		end
		local function decrement_selection()
			require("vim.treesitter._select").select_child(vim.v.count1)
		end
		vim.keymap.set({ "n", "x" }, "<Enter>", increment_selection, { desc = "Increment treesitter selection" })
		vim.keymap.set({ "n", "x" }, "<Backspace>", decrement_selection, { desc = "Decrement treesitter selection" })
	end,
}
