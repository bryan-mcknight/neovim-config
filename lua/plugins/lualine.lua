return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons", "f-person/git-blame.nvim" },
	opts = function()
		local git_blame = require("gitblame")
		return {
			options = {
				disabled_filetypes = {
					statusline = { "snacks_dashboard" },
					-- winbar = { "neo-tree", "Neotree", "NeoTree", "snacks_dashboard", "dashboard" },
				},
				globalstatus = true,
			},
			sections = {
				lualine_c = {
					{ git_blame.get_current_blame_text, cond = git_blame.is_blame_text_available },
				},
				lualine_x = {
					{ "diagnostics", always_visible = true },
					{
						function()
							local clients = vim.lsp.get_clients({ bufnr = 0 })
							if #clients == 0 then
								return "no lsp"
							end
							local names = {}
							for _, c in ipairs(clients) do
								table.insert(names, c.name)
							end
							return table.concat(names, ",")
						end,
					},
					"filetype",
				},
			},
		}
	end,
}
