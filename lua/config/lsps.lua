-- Enable all LSP's here.
-- By default each one will use its default config provided by nvim-lspconfig
-- Any config overrides can be defined in /nvim/lsp/

local lsp_start_cooldown_timer = nil

local original_lsp_start = vim.lsp.start
vim.lsp.start = function(server_config, start_opts)
  -- If a start occurred recently, skip this call
  if lsp_start_cooldown_timer then
    return nil
  end

  -- Proceed with the actual start
  local client_id = original_lsp_start(server_config, start_opts)

  -- Block further starts for 300ms (adjust if needed)
  lsp_start_cooldown_timer = vim.uv.new_timer()
  lsp_start_cooldown_timer:start(300, 0, function()
    lsp_start_cooldown_timer:close()
    lsp_start_cooldown_timer = nil
  end)

  return client_id
end

local servers = {
  "lua_ls",
  "ruby_lsp",
  "tailwindcss",
}

for _, server in ipairs(servers) do
  vim.lsp.enable(server)
end
