-- Dired-like browsing on top of oil.nvim.
-- The directory you are browsing becomes the main directory (cwd), the same way
-- Emacs moves default-directory along with dired.
local M = {}

local home = vim.fs.normalize("~")

local function set_main(dir)
    dir = vim.fs.normalize(dir)

    if vim.fn.isdirectory(dir) == 0 or dir == vim.fs.normalize(vim.fn.getcwd()) then
        return
    end

    local ok, err = pcall(vim.api.nvim_set_current_dir, dir)
    if not ok then
        vim.notify(tostring(err), vim.log.levels.WARN)
    end
end

-- Git root around the main directory, or the main directory itself.
-- Searches use this so that browsing into src/components does not narrow them.
function M.root()
    local cwd = vim.fs.normalize(vim.fn.getcwd())
    local root = vim.fs.root(cwd, ".git")

    if not root or vim.fs.normalize(root) == home then
        return cwd
    end

    return root
end

function M.open(dir)
    if not dir or dir == "" then
        dir = vim.fn.getcwd()
    end

    dir = vim.fs.normalize(vim.fn.fnamemodify(dir, ":p"))

    if vim.fn.isdirectory(dir) == 0 then
        vim.notify("Not a directory: " .. dir, vim.log.levels.ERROR)
        return
    end

    require("oil").open(dir)
end

-- Fuzzy pick any directory under home and browse it
function M.pick_dir()
    Snacks.picker.pick({
        source = "directories",
        title = "Go to directory",
        format = "file",
        layout = { preset = "select" },
        finder = function(_, ctx)
            return require("snacks.picker.source.proc").proc(
                ctx:opts({
                    cmd = "fd",
                    args = {
                        "--type", "d",
                        "--hidden",
                        "--exclude", ".git",
                        "--exclude", ".cache",
                        "--exclude", "node_modules",
                        "--exclude", "target",
                    },
                    cwd = home,
                    -- fd exits non-zero on unreadable folders, not worth a popup
                    notify = false,
                    transform = function(item)
                        item.cwd = home
                        item.file = item.text
                        item.dir = true
                    end,
                }),
                ctx
            )
        end,
        confirm = function(picker, item)
            picker:close()
            if item then
                vim.schedule(function()
                    M.open(home .. "/" .. item.file)
                end)
            end
        end,
    })
end

-- Create a directory (nested paths allowed) in the one being browsed
function M.mkdir()
    local dir = require("oil").get_current_dir()
    if not dir then
        return
    end

    vim.ui.input({ prompt = "New directory: " }, function(name)
        if not name or name == "" then
            return
        end

        local ok, err = pcall(vim.fn.mkdir, vim.fs.joinpath(dir, name), "p")
        if not ok then
            vim.notify(tostring(err), vim.log.levels.ERROR)
            return
        end

        require("oil.actions").refresh.callback()
    end)
end

-- Header line showing the current path, like the first line of a dired buffer
function M.winbar()
    local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
    local dir = require("oil").get_current_dir(vim.api.nvim_win_get_buf(win))

    if not dir then
        return ""
    end

    return " " .. vim.fn.fnamemodify(dir, ":~"):gsub("%%", "%%%%")
end

function M.setup()
    -- User commands must start with a capital, so :files is an abbreviation of
    -- :Files. The builtin :files is the same as :ls, which still works.
    vim.api.nvim_create_user_command("Files", function(args)
        M.open((args.args:gsub("\\ ", " ")))
    end, { nargs = "?", complete = "dir", desc = "Browse a directory" })

    vim.keymap.set("ca", "files", function()
        if vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == "files" then
            return "Files"
        end
        return "files"
    end, { expr = true })

    vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("user_files", { clear = true }),
        pattern = "oil://*",
        callback = function(args)
            if vim.wo.previewwindow then
                return
            end

            local dir = require("oil").get_current_dir(args.buf)
            if dir then
                set_main(dir)
            end
        end,
    })
end

return M
