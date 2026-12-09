return {
	"folke/snacks.nvim",
	lazy = false,
	priority = 1000,
	---@module "snacks"
	---@type snacks.Config
	opts = {
		dashboard = {
			width = 80,
			sections = {
				{ section = "header" },
				{ icon = " ", title = "Keymaps", section = "keys", indent = 2, padding = 1 },
				{
					icon = " ",
					title = "Projects",
					section = "projects",
					dirs = {
						vim.fn.expand("~/.config/nvim"),
						vim.fn.expand("~/Projects/Work/pt3"),
						vim.fn.expand("~/Projects/Work/rimcor-inspection-management"),
						vim.fn.expand("~/Projects/Work/rimcor-time-management"),
					},
					indent = 2,
					padding = 1,
					---@param dir string
					action = function(dir)
						vim.fn.chdir(dir)
						vim.cmd("enew")
						vim.cmd("Neotree dir=" .. vim.fn.fnameescape(dir))
					end,
				},
				{ section = "startup" },
			},
		},
	},
}