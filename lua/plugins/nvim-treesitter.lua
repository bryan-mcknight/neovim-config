return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	opts = {
		parsers = {
			"bash",
			"c",
			"caddy",
			"css",
			"dockerfile",
			"eex",
			"elixir",
			"embedded_template",
			"heex",
			"html",
			"javascript",
			"json",
			"lua",
			"markdown",
			"markdown_inline",
			"ruby",
			"tsx",
			"typescript",
			"vim",
			"vimdoc",
			"yaml",
		},
	},
	config = function(_, opts)
		require("nvim-treesitter").install(opts.parsers)

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
			callback = function(args)
				if not pcall(vim.treesitter.start, args.buf) then
					return
				end
				local lang = vim.treesitter.language.get_lang(args.match)
				if lang and vim.treesitter.query.get(lang, "indents") then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
				vim.keymap.set("n", "<Enter>", "van", { buffer = args.buf, remap = true, desc = "Select treesitter node" })
				vim.keymap.set("x", "<Enter>", "an", { buffer = args.buf, remap = true, desc = "Grow treesitter selection" })
				vim.keymap.set("x", "<Backspace>", "in", { buffer = args.buf, remap = true, desc = "Shrink treesitter selection" })
			end,
		})
	end,
}
