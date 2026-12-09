local lazy_config = require("lazy.core.config")

vim.cmd("MasonToolsInstallSync")

local treesitter_opts = require("lazy.core.plugin").values(lazy_config.plugins["nvim-treesitter"], "opts", false)
require("nvim-treesitter").install(treesitter_opts.parsers):wait(600000)

vim.cmd("qall!")
