return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	lazy = false,
	keys = {
		{ "<leader>e", "<cmd>Neotree toggle dir=.<cr>", desc = "Toggle Neotree in cwd" },
	},
	---@module "neo-tree"
	---@type neotree.Config?
	opts = {
		enable_diagnostics = false,
		event_handlers = {
			{
				event = "before_render",
				handler = function(state)
					state.project_name = vim.fn.fnamemodify(state.path, ":t")
				end,
			},
		},
		filesystem = {
			use_libuv_file_watcher = true,
			components = {
				name = function(config, node, state)
					local cc = require("neo-tree.sources.common.components")
					local result = cc.name(config, node, state)
					if node:get_depth() == 1 and state.project_name then
						result.text = state.project_name
					end
					return result
				end,
			},
			filtered_items = {
				hide_dotfiles = false,
				hide_gitignored = false,
				hide_by_name = {
					".git",
					".DS_Store",
				},
			},
		},
		window = {
			mappings = {
				["P"] = { "toggle_preview", config = { use_float = true, use_image_nvim = false } },
				["l"] = "focus_preview",
				["<C-b>"] = { "scroll_preview", config = { direction = 10 } },
				["<C-f>"] = { "scroll_preview", config = { direction = -10 } },
			},
		},
	},
}
