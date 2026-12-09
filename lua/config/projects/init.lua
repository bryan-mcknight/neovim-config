local M = {}

-- One file per project in this directory (e.g. pt3.lua), each returning:
--   { match = "<lua pattern>", format_on_save = { ignore_filetypes = {...} }, mise = {...} }
-- `mise` is only needed as a fallback when the project has no .ruby-version /
-- Gemfile ruby line (or equivalent) for mise to auto-detect.
M.projects = {}

local dir = vim.fn.stdpath("config") .. "/lua/config/projects"
for name, type in vim.fs.dir(dir) do
	if type == "file" and name ~= "init.lua" and name:match("%.lua$") then
		local mod_name = name:gsub("%.lua$", "")
		table.insert(M.projects, require("config.projects." .. mod_name))
	end
end

function M.find(path)
	for _, project in ipairs(M.projects) do
		if path:match(project.match) then
			return project
		end
	end
	return nil
end

-- Builds MISE_<TOOL>_VERSION env vars for a project, only used when a
-- project file sets an explicit `mise` table as a fallback.
function M.mise_env(project)
	local env = {}
	if project and project.mise then
		for tool, version in pairs(project.mise) do
			env["MISE_" .. tool:upper():gsub("-", "_") .. "_VERSION"] = version
		end
	end
	return env
end

return M
