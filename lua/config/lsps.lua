-- Enable all LSP's here.
-- By default each one will use its default config provided by nvim-lspconfig
-- Any config overrides can be defined in /nvim/lsp/

do
	local orig = vim.lsp.start

	---@diagnostic disable-next-line: duplicate-set-field
	vim.lsp.start = function(cfg, opts)
		if type(cfg) == "table" and cfg.cmd_cwd == nil then
			cfg = vim.tbl_extend("force", {}, cfg)
			cfg.cmd_cwd = cfg.root_dir or vim.uv.cwd()
		end
		return orig(cfg, opts)
	end
end

vim.lsp.enable({ "lua_ls", "ruby_lsp", "tailwindcss" })
