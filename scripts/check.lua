local lazy_config = require("lazy.core.config")
local failures = 0

local function ok(message)
	io.stdout:write("OK: ", message, "\n")
end

local function fail(message)
	io.stdout:write("FAIL: ", message, "\n")
	failures = failures + 1
end

local function plugin_opts(name)
	return require("lazy.core.plugin").values(lazy_config.plugins[name], "opts", false)
end

local startup_messages = vim.trim(vim.api.nvim_exec2("messages", { output = true }).output)
if startup_messages == "" then
	ok("nvim starts without messages")
else
	fail("nvim printed messages at startup:\n" .. startup_messages)
end

if vim.fn.executable("tree-sitter") == 1 then
	local output = vim.system({ "tree-sitter", "--version" }, { text = true }):wait().stdout or ""
	local version = vim.version.parse(output:match("%d+%.%d+%.%d+") or "")
	if version and vim.version.ge(version, "0.26.1") then
		ok("tree-sitter " .. tostring(version))
	else
		fail("tree-sitter-cli must be 0.26.1 or newer for nvim-treesitter, found: " .. vim.trim(output))
	end
end

local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
local plugin_count = 0
for name, plugin in pairs(lazy_config.plugins) do
	plugin_count = plugin_count + 1
	if not plugin._.installed then
		fail(name .. " is not installed (run: bash scripts/setup.sh)")
	elseif lock[name] then
		local head = vim.trim(vim.system({ "git", "rev-parse", "HEAD" }, { cwd = plugin.dir, text = true }):wait().stdout or "")
		if head ~= lock[name].commit then
			fail(name .. " is at " .. head .. ", lazy-lock.json has " .. lock[name].commit .. " (run: bash scripts/setup.sh)")
		end
	else
		fail(name .. " is missing from lazy-lock.json (run :Lazy update and commit the lock file)")
	end
end
for name in pairs(lock) do
	if not lazy_config.plugins[name] then
		fail(name .. " is in lazy-lock.json but no spec uses it (run :Lazy clean and commit the lock file)")
	end
end
if failures == 0 then
	ok(plugin_count .. " plugins installed at their lazy-lock.json commits")
end

local registry = require("mason-registry")
local lspconfig_to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package
for _, name in ipairs(plugin_opts("mason-tool-installer.nvim").ensure_installed) do
	local package = lspconfig_to_package[name] or name
	if registry.is_installed(package) then
		ok("Mason package " .. package)
	else
		fail("Mason package " .. package .. " is not installed (run: bash scripts/setup.sh)")
	end
end

local installed_parsers = require("nvim-treesitter").get_installed()
local missing_parsers = vim.tbl_filter(function(parser)
	return not vim.tbl_contains(installed_parsers, parser)
end, plugin_opts("nvim-treesitter").parsers)
if #missing_parsers == 0 then
	ok("treesitter parsers installed")
else
	fail("treesitter parsers not installed: " .. table.concat(missing_parsers, ", ") .. " (run: bash scripts/setup.sh)")
end

vim.cmd(failures == 0 and "qall!" or "cquit 1")
