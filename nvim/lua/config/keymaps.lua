local map = vim.keymap.set
local files = require("config.files")

map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "::", ":!", { desc = "Execute shell command" })

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to bottom window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to top window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Files and search. Searches start from the project root, not the browsed folder.
map("n", "<leader>e", function()
    Snacks.explorer({ cwd = files.root() })
end, { desc = "Toggle file tree" })
map("n", "<leader>ff", function()
    Snacks.picker.files({ cwd = files.root() })
end, { desc = "Find files in project" })
map("n", "<leader>fF", function()
    Snacks.picker.files({ cwd = vim.fn.getcwd() })
end, { desc = "Find files in main directory" })
map("n", "<leader>fg", function()
    Snacks.picker.grep({ cwd = files.root() })
end, { desc = "Search text in project" })
map("n", "<leader>fG", function()
    Snacks.picker.grep({ cwd = vim.fn.getcwd() })
end, { desc = "Search text in main directory" })
map({ "n", "x" }, "<leader>fw", function()
    Snacks.picker.grep_word({ cwd = files.root() })
end, { desc = "Search word or selection" })
map("n", "<leader>fr", function()
    Snacks.picker.recent()
end, { desc = "Recent files" })
map("n", "<leader>fh", function()
    Snacks.picker.help()
end, { desc = "Search help" })
map("n", "<leader>fk", function()
    Snacks.picker.keymaps()
end, { desc = "Search keymaps" })
map("n", "<leader>fd", files.pick_dir, { desc = "Go to directory" })
map("n", "<leader>fb", function()
    Snacks.picker.buffers()
end, { desc = "Find buffers" })

-- Emacs style find-file, starting from the main directory
map("n", "<leader>.", function()
    local cwd = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
    local path = vim.fn.input({
        prompt = "Find file: ",
        default = cwd:gsub("/$", "") .. "/",
        completion = "file",
    })

    if path == "" then
        return
    end

    path = vim.fn.fnamemodify(path, ":p")

    if vim.fn.isdirectory(path) == 1 then
        files.open(path)
    else
        vim.cmd.edit(vim.fn.fnameescape(path))
    end
end, { desc = "Find file by path" })

-- Buffers
map("n", "<leader>bb", function()
    Snacks.picker.buffers()
end, { desc = "Find open buffers" })
map("n", "<leader>bd", function()
    Snacks.bufdelete()
end, { desc = "Close buffer, keep window" })

-- Projects
map("n", "<leader>pp", function()
    require("workspace").open()
end, { desc = "Open project" })
map("n", "<leader>pn", function()
    require("workspace").create()
end, { desc = "New project" })

-- Terminal and running
map("n", "<leader>tt", function()
    Snacks.terminal.toggle(nil, { cwd = files.root() })
end, { desc = "Toggle terminal" })
map("n", "<leader>rr", function()
    require("termrun").run()
end, { desc = "Run current file (termrun)" })

map("n", "<leader>z", "<cmd>ZenMode<CR>", { desc = "Zen mode" })

-- Dashboard
vim.api.nvim_create_user_command("Dashboard", function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].modified then
            vim.notify("Unsaved changes!", vim.log.levels.WARN)
            return
        end
    end

    vim.cmd("silent! %bdelete")
    vim.cmd.cd(vim.fn.expand("~"))
    vim.cmd("Alpha")
end, { desc = "Close workspace and open dashboard" })

map("n", "<leader>dd", "<cmd>Dashboard<CR>", { desc = "Go back to dashboard" })
