return {
  "WhoIsSethDaniel/mason-tool-installer.nvim",
  opts = {
    ensure_installed = {
      "lua_ls",
      "ruby-lsp",
      "tailwindcss-language-server",
    },
  },
  dependencies = {
    { "mason-org/mason.nvim", opts = {} },
    {
      "mason-org/mason-lspconfig.nvim",
      opts = {
        automatic_enable = false,
      },
    },
    "neovim/nvim-lspconfig",
  },
}

