local prettier = { "prettierd", "prettier", stop_after_first = true }

local function format()
    require("conform").format({
        async = true,
        lsp_format = "fallback",
    })
end

return {
    {
        "stevearc/conform.nvim",
        event = "VeryLazy",
        keys = {
            { "<leader>cf", format, mode = { "n", "x" }, desc = "Format" },
        },
        opts = {
            -- Anything not listed (Rust, C, Ruby...) goes through its LSP
            formatters_by_ft = {
                javascript = prettier,
                javascriptreact = prettier,
                typescript = prettier,
                typescriptreact = prettier,
                html = prettier,
                css = prettier,
                scss = prettier,
                json = prettier,
                jsonc = prettier,
                yaml = prettier,
                markdown = prettier,
                graphql = prettier,
                go = { "goimports" },
                lua = { "stylua" },
                sh = { "shfmt" },
                bash = { "shfmt" },
            },
        },
        config = function(_, opts)
            require("conform").setup(opts)
            vim.api.nvim_create_user_command("Format", format, { desc = "Format current file" })
        end,
    },
}
