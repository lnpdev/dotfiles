return {
    {
        "folke/snacks.nvim",
        priority = 900,
        lazy = false,
        opts = {
            bigfile = { enabled = true },
            input = { enabled = true },
            notifier = { enabled = true },
            words = { enabled = true },
            indent = {
                enabled = true,
                animate = { enabled = false },
            },
            -- Directories belong to oil, this is only the side tree
            explorer = { replace_netrw = false },
            picker = {
                enabled = true,
                sources = {
                    files = { hidden = true },
                    grep = { hidden = true },
                    explorer = {
                        hidden = true,
                        layout = { layout = { position = "right", width = 30 } },
                    },
                },
            },
        },
    },
}
