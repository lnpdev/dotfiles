local M = {}

local files = require("config.files")
local projects_dir = vim.fs.normalize("~/Desktop")

function M.open()
    if vim.fn.isdirectory(projects_dir) == 0 then
        vim.notify("Projects directory not found", vim.log.levels.ERROR)
        return
    end

    local projects = {}

    for name, type in vim.fs.dir(projects_dir) do
        if type == "directory" then
            table.insert(projects, name)
        end
    end

    table.sort(projects)

    vim.ui.select(projects, { prompt = "Open project" }, function(name)
        if name then
            files.open(projects_dir .. "/" .. name)
        end
    end)
end

function M.create()
    vim.ui.input({ prompt = "Project name: " }, function(name)
        if not name or name == "" then
            return
        end

        if name == "." or name == ".." or name:find("[/\\]") then
            vim.notify("Invalid project name", vim.log.levels.ERROR)
            return
        end

        local path = projects_dir .. "/" .. name

        if vim.fn.isdirectory(path) == 1 then
            vim.notify("Project already exists", vim.log.levels.WARN)
            return
        end

        vim.fn.mkdir(path, "p")
        files.open(path)
        vim.notify("Created project: " .. name)
    end)
end

return M
