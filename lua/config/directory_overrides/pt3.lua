local function apply_overrides()
	local cwd = vim.uv.cwd() or ""

	if cwd:match("pt3$") then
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
	end
end

-- run once at startup
apply_overrides()

-- run whenever cwd changes
vim.api.nvim_create_autocmd("DirChanged", {
	group = vim.api.nvim_create_augroup("directory-overrides", { clear = true }),
	callback = apply_overrides,
})
