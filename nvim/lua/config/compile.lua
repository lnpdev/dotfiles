-- M-x compile, more or less. Runs a command from the closest project folder and
-- sends the errors it recognises to the quickfix list (]q and [q to jump).
local M = {}

local last_command = nil
local last_dir = nil
local compile_buf = nil
local compile_job = nil

-- First match wins when a folder has several of these
local default_commands = {
    { "Makefile", "make" },
    { "Cargo.toml", "cargo build" },
    { "go.mod", "go build ./..." },
    { "package.json", "npm run build" },
}

local errorformat = table.concat({
    [[%*[ ]--> %f:%l:%c]], -- rustc
    [[%f(%l\,%c): %m]], -- tsc
    vim.o.errorformat, -- gcc, clang, go, make
}, ",")

local function compile_dir()
    local markers = vim.tbl_map(function(entry)
        return entry[1]
    end, default_commands)

    return vim.fs.root(vim.fn.getcwd(), markers) or require("config.files").root()
end

local function guess_command(dir)
    for _, entry in ipairs(default_commands) do
        if vim.uv.fs_stat(dir .. "/" .. entry[1]) then
            return entry[2]
        end
    end

    return "make"
end

local function fill_quickfix(command, dir, output)
    -- This line tells the errorformat parser what relative paths are relative to
    local lines = { ("make: Entering directory '%s'"):format(dir) }
    vim.list_extend(lines, output)

    local parsed = vim.fn.getqflist({ lines = lines, efm = errorformat }).items
    local items = vim.tbl_filter(function(item)
        return item.valid == 1 and item.bufnr > 0
    end, parsed)

    vim.fn.setqflist({}, " ", { title = command, items = items })
    return #items
end

local function compile(command, dir)
    if not command or command == "" then
        return
    end

    last_command = command
    last_dir = dir

    if compile_job then
        vim.fn.jobstop(compile_job)
        compile_job = nil
    end

    if compile_buf and vim.api.nvim_buf_is_valid(compile_buf) then
        vim.api.nvim_buf_delete(compile_buf, { force = true })
    end

    local previous_win = vim.api.nvim_get_current_win()

    vim.cmd("botright 12new")

    local buf = vim.api.nvim_get_current_buf()
    compile_buf = buf

    vim.bo[buf].buftype = "nofile"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].swapfile = false
    vim.bo[buf].filetype = "compile"

    vim.api.nvim_buf_set_name(buf, "*compilation*")
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
        "$ " .. command,
        "  in " .. vim.fn.fnamemodify(dir, ":~"),
        "",
    })
    vim.bo[buf].modifiable = false

    vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, desc = "Close" })

    -- Keep editing while it runs
    if vim.api.nvim_win_is_valid(previous_win) then
        vim.api.nvim_set_current_win(previous_win)
    end

    local output = {}

    local function append(lines)
        if #lines == 0 or not vim.api.nvim_buf_is_valid(buf) then
            return
        end

        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, -1, -1, false, lines)
        vim.bo[buf].modifiable = false

        for _, win in ipairs(vim.fn.win_findbuf(buf)) do
            vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
        end
    end

    -- Job output arrives in chunks that can cut a line in half: the last item of
    -- a chunk is unfinished and continues with the first item of the next one.
    local function reader()
        local pending = ""

        return function(_, data)
            -- A single empty item marks the end of the stream
            if #data == 1 and data[1] == "" then
                data = pending ~= "" and { pending } or {}
                pending = ""
            else
                data[1] = pending .. data[1]
                pending = table.remove(data)
            end

            local lines = vim.tbl_map(function(line)
                return (line:gsub("\27%[[%d;]*m", ""):gsub("\r$", ""))
            end, data)

            vim.list_extend(output, lines)
            append(lines)
        end
    end

    local job = vim.fn.jobstart(command, {
        cwd = dir,
        on_stdout = reader(),
        on_stderr = reader(),
        on_exit = function(job, code)
            -- Replaced by a newer compilation
            if compile_job ~= job then
                return
            end

            compile_job = nil

            local errors = fill_quickfix(command, dir, output)
            local summary = { "", "Compilation finished with exit code " .. code }

            if errors > 0 then
                table.insert(summary, errors .. " location(s) in quickfix, ]q and [q to jump")
            end

            append(summary)
        end,
    })

    if job <= 0 then
        append({ "Failed to start compilation" })
        return
    end

    compile_job = job
end

vim.api.nvim_create_user_command("Compile", function()
    local dir = compile_dir()
    local command = vim.fn.input({
        prompt = "Compile command: ",
        default = dir == last_dir and last_command or guess_command(dir),
        completion = "shellcmd",
    })

    compile(command, dir)
end, { desc = "Run a build command" })

vim.api.nvim_create_user_command("Recompile", function()
    if not last_command then
        vim.notify("No previous compilation", vim.log.levels.WARN)
        return
    end

    compile(last_command, last_dir)
end, { desc = "Run the last build command again" })

vim.keymap.set("n", "<leader>cc", "<cmd>Compile<CR>", { desc = "Compile" })
vim.keymap.set("n", "<leader>cr", "<cmd>Recompile<CR>", { desc = "Recompile" })

return M
