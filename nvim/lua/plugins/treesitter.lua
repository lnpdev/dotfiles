local languages = {
    -- Web
    "html", "css", "scss", "javascript", "typescript", "tsx", "jsdoc",
    "json", "yaml", "graphql", "prisma", "sql",
    -- Backend and system
    "c", "cpp", "rust", "go", "gomod", "ruby", "python", "bash",
    "make", "cmake", "dockerfile", "toml",
    -- Editor and docs
    "lua", "vim", "vimdoc", "query", "regex",
    "markdown", "markdown_inline", "diff", "gitcommit",
}

return {
    {
        "nvim-treesitter/nvim-treesitter",
        -- master is frozen for Neovim 0.11, main is the maintained rewrite
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")

            if not ts.install then
                vim.notify("nvim-treesitter is still on master, run :Lazy sync", vim.log.levels.WARN)
                return
            end

            if vim.fn.executable("tree-sitter") == 1 then
                ts.install(languages)
            else
                vim.notify("Install tree-sitter-cli to get the syntax parsers", vim.log.levels.WARN)
            end

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
                callback = function(args)
                    -- Fails when there is no parser, regular syntax stays on then
                    if pcall(vim.treesitter.start, args.buf) then
                        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end,
    },
}
