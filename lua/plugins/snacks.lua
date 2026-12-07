return {
	"folke/snacks.nvim",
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
						"~/.config/nvim/",
						"/home/bryan/Projects/Work/pt3",
						"/home/bryan/Projects/Work/rimcor-inspection-management/",
						"/home/bryan/Projects/Work/rimcor-time-management/"

					},
					indent = 2,
					padding = 1,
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
