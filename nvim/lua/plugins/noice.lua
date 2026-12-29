return {
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        dependencies = {
            "MunifTanjim/nui.nvim",
        },
        -- Notifications are displayed by snacks.notifier
        opts = {
            presets = {
                long_message_to_split = true,
                lsp_doc_border = true,
            },
        },
    },
}
