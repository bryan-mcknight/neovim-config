local M = {}

local saved_path = vim.fn.stdpath("config") .. "/colorscheme.txt"
local fallback = "tokyonight-storm"

function M.setup()
	local saved = vim.uv.fs_stat(saved_path) and vim.fn.readfile(saved_path)[1] or fallback
	if not pcall(vim.cmd.colorscheme, saved) then
		vim.cmd.colorscheme(fallback)
	end

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("persist-colorscheme", { clear = true }),
		callback = function(args)
			if args.match ~= saved then
				saved = args.match
				vim.fn.writefile({ saved }, saved_path)
			end
		end,
	})
end

return M
