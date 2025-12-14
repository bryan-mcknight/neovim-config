-- Enable all LSP's here.
-- By default each one will use its default config provided by nvim-lspconfig
-- Any config overrides can be defined in /nvim/lsp/

local servers = {
	"lua_ls",
	"ruby_lsp",
	"tailwindcss",
}

for _, server in ipairs(servers) do
	vim.lsp.enable(server)
end
