local opt = vim.opt

-- Display
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 6
opt.termguicolors = true
opt.showmode = false
opt.laststatus = 3
opt.statusline = "%!v:lua.require('config.statusline').render()"

-- Indentation (4 spaces by default, see the web override below)
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.breakindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

-- Behaviour
opt.mouse = "a"
opt.undofile = true
opt.confirm = true
opt.splitright = true
opt.splitbelow = true
opt.updatetime = 250
opt.timeoutlen = 400

-- Command line completion
opt.wildmenu = true
opt.wildmode = "longest:full,full"
opt.wildoptions = "pum"
opt.pumheight = 10

-- Share the system clipboard. Scheduled because probing it slows down startup.
vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)

local group = vim.api.nvim_create_augroup("user_options", { clear = true })

-- An .editorconfig in the project still wins over this
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = {
        "html", "css", "scss", "less",
        "javascript", "javascriptreact",
        "typescript", "typescriptreact",
        "json", "jsonc", "yaml", "graphql", "prisma", "ruby",
    },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "go", "make" },
    callback = function()
        vim.opt_local.expandtab = false
    end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
        vim.hl.on_yank()
    end,
})
