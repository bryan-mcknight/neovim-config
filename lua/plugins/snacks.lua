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
						"~/Projects/work/pt3/",
						"~/Projects/work/rimcor-inspection-app/",
						"~/Projects/work/talent-dynamics/",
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
