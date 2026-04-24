local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local repo = "https://github.com/folke/lazy.nvim.git"
    local result = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_err_writeln("Failed to clone lazy.nvim:\n" .. result)
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

require("config.options")
require("config.keymaps")

require("lazy").setup({
    spec = {
        { import = "plugins" },
        { import = "plugins.themes" },
    },
    install = { colorscheme = { "tokyonight" } },
    checker = { enabled = true },
})

require("config.lsps")

-- Directory-specific overrides
local cwd = vim.fn.getcwd()
local project_overrides = { "pt3" }

for _, name in ipairs(project_overrides) do
    if cwd:match("/" .. name) then
        require("config.directory_overrides." .. name)
        break
    end
end
