-- Base configs come from nvim-lspconfig, only the differences live here

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
            },
            diagnostics = { globals = { "vim", "Snacks" } },
        },
    },
})

vim.lsp.config("rust_analyzer", {
    settings = {
        ["rust-analyzer"] = {
            check = { command = "clippy" },
        },
    },
})

local ts_settings = {
    updateImportsOnFileMove = { enabled = "always" },
    inlayHints = {
        parameterNames = { enabled = "literals" },
        parameterTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
    },
}

vim.lsp.config("vtsls", {
    settings = {
        typescript = ts_settings,
        javascript = ts_settings,
    },
})

-- Completion and validation for package.json, tsconfig, GitHub workflows, etc.
local has_schemas, schemastore = pcall(require, "schemastore")
if has_schemas then
    vim.lsp.config("jsonls", {
        settings = {
            json = {
                schemas = schemastore.json.schemas(),
                validate = { enable = true },
            },
        },
    })

    vim.lsp.config("yamlls", {
        settings = {
            yaml = {
                schemaStore = { enable = false, url = "" },
                schemas = schemastore.yaml.schemas(),
            },
        },
    })
end

vim.lsp.enable({
    -- Web
    "vtsls",
    "eslint",
    "html",
    "cssls",
    "tailwindcss",
    "emmet_language_server",
    "jsonls",
    "yamlls",
    "prismals",
    "dockerls",
    -- Backend and system
    "gopls",
    "rust_analyzer",
    "clangd",
    "ruby_lsp",
    "basedpyright",
    "bashls",
    "lua_ls",
})

vim.diagnostic.config({
    severity_sort = true,
    virtual_text = { spacing = 2 },
    float = { border = "rounded", source = true },
})

local map = vim.keymap.set

map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show line diagnostic" })
map("n", "<leader>fs", function()
    Snacks.picker.lsp_symbols()
end, { desc = "Symbols in file" })
map("n", "<leader>fR", function()
    Snacks.picker.lsp_references()
end, { desc = "References" })
map("n", "<leader>uh", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
