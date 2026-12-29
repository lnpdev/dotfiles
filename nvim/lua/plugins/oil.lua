return {
    {
        "stevearc/oil.nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        lazy = false,
        opts = {
            -- Open directories in oil (like dired when you visit a directory)
            default_file_explorer = true,
            columns = {
                "permissions",
                "size",
                "mtime",
                "icon",
            },
            view_options = {
                show_hidden = true,
            },
            win_options = {
                winbar = "%!v:lua.require'config.files'.winbar()",
            },
            -- Edits (rename, delete, create) are applied on :w, like wdired
            delete_to_trash = true,
            skip_confirm_for_simple_edits = false,
            watch_for_changes = true,
            keymaps = {
                ["^"] = { "actions.parent", mode = "n" },
                ["q"] = { "actions.close", mode = "n" },
                ["gR"] = { "actions.refresh", mode = "n" },
                ["!"] = { "actions.open_cmdline", mode = "n" },
                ["<C-x>"] = { "actions.select", opts = { horizontal = true } },
                ["+"] = {
                    callback = function()
                        require("config.files").mkdir()
                    end,
                    desc = "Create a directory",
                    mode = "n",
                },
                ["~"] = {
                    callback = function()
                        require("config.files").open("~")
                    end,
                    desc = "Go to home",
                    mode = "n",
                },
                -- Left free for window navigation
                ["<C-h>"] = false,
                ["<C-l>"] = false,
            },
        },
        keys = {
            { "-", "<cmd>Oil<CR>", desc = "Open parent directory (dired)" },
            {
                "<leader>-",
                function()
                    require("config.files").open("~")
                end,
                desc = "Open home directory (dired)",
            },
        },
    },
}
