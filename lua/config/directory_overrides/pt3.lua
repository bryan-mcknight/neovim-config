local applied = false

local function project_root(bufnr)
	local path = vim.api.nvim_buf_get_name(bufnr)
	local root = path:match("^(.*/pt3)/")
	return root
end

local function apply_overrides(root)
	if applied then
		return
	end
	applied = true

	local conform = require("conform")

	conform.setup({
		format_on_save = function(bufnr)
			local ft = vim.bo[bufnr].filetype
			local ignore = { "eruby", "javascript", "ruby" }

			if vim.tbl_contains(ignore, ft) then
				return
			end

			return { timeout_ms = 1000, lsp_format = "fallback" }
		end,
	})

	vim.lsp.config("ruby_lsp", {
		cmd = {
			"sh",
			"-c",
			'cd "$1" && exec docker compose exec -T -w "$1" app ruby-lsp',
			"--",
			root,
		},
	})
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
	group = vim.api.nvim_create_augroup("directory-overrides-pt3", { clear = true }),
	callback = function(args)
		local root = project_root(args.buf)
		if root then
			apply_overrides(root)
		end
	end,
})
