return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            delay = 400,
            spec = {
                { "<leader>b", group = "buffers" },
                { "<leader>c", group = "code / compile" },
                { "<leader>d", group = "dashboard" },
                { "<leader>f", group = "find" },
                { "<leader>g", group = "git" },
                { "<leader>p", group = "projects" },
                { "<leader>r", group = "rename / run" },
                { "<leader>t", group = "terminal" },
                { "<leader>u", group = "toggles" },
                { "<leader>x", group = "diagnostics" },
            },
        },
    },
}
