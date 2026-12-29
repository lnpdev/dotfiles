return {
    {
        "mason-org/mason.nvim",
        lazy = false,
        opts = {},
    },
    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        lazy = false,
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            -- clangd is not listed, the system one is used
            ensure_installed = {
                -- Web
                "vtsls",
                "eslint-lsp",
                "html-lsp",
                "css-lsp",
                "tailwindcss-language-server",
                "emmet-language-server",
                "json-lsp",
                "yaml-language-server",
                "prisma-language-server",
                "dockerfile-language-server",
                "prettierd",
                -- Backend and system
                "gopls",
                "goimports",
                "rust-analyzer",
                "ruby-lsp",
                "basedpyright",
                "bash-language-server",
                "shellcheck",
                "shfmt",
                "lua-language-server",
                "stylua",
            },
        },
    },
}
