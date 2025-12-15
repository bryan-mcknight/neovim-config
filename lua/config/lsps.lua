-- Enable all LSP's here.
-- By default each one will use its default config provided by nvim-lspconfig
-- Any config overrides can be defined in /nvim/lsp/

do
  local original_lsp_start = vim.lsp.start
  local inflight_starts = {} ---@type table<string, true>

  local function lsp_start_key(server_config, start_opts)
    local server_name = (server_config and server_config.name) or "<nil>"
    local bufnr = (start_opts and start_opts.bufnr) or vim.api.nvim_get_current_buf()

    local root_dir = server_config and (server_config.root_dir or server_config.cmd_cwd) or vim.fn.getcwd()

    return table.concat({ server_name, tostring(root_dir), tostring(bufnr) }, "::")
  end

  vim.lsp.start = function(server_config, start_opts)
    -- Normalize cmd_cwd so reuse logic doesn't split clients (nil vs root)
    if server_config and server_config.root_dir and server_config.cmd_cwd == nil then
      server_config.cmd_cwd = server_config.root_dir
    end

    local key = lsp_start_key(server_config, start_opts)

    if inflight_starts[key] then
      return nil
    end

    inflight_starts[key] = true
    local ok, client_id = pcall(original_lsp_start, server_config, start_opts)
    inflight_starts[key] = nil

    if not ok then
      error(client_id)
    end

    return client_id
  end
end

local servers = {
  "lua_ls",
  "ruby_lsp",
  "tailwindcss",
}

for _, server in ipairs(servers) do
  vim.lsp.enable(server)
end
