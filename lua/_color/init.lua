local M = {}

local set_color_scheme = require("_color.colorscheme")

M.setup = function()
	set_color_scheme()

	vim.api.nvim_create_autocmd("ColorScheme", {
		callback = function(args)
			vim.fn.jobstart(
				"sed -i '' -e 's/\\[\\[colorscheme .*\\]\\]/[[colorscheme "
					.. args.match
					.. "]]/' ~/.config/nvim/lua/_color/colorscheme.lua"
			)
		end,
	})
end

return M
