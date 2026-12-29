return {
    {
        "goolord/alpha-nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            local alpha = require("alpha")
            local dashboard = require("alpha.themes.dashboard")
            
           dashboard.section.header.val = {
            "  ⡑⡁     ⠁            ⡀⡀⡀⡀⡀⣀⣀⡀",
            " ⠁⠁⠁      ⣴⣴⡄     ⣀⣀⣴⣿⣿⣿⣿⣿⣿⣿⣷⣷⣄⡀",
            "   ⣴⣴⡄    ⠙⠟⠗  ⢀⣴⣴⣿⣿⣿⣿⣟⡿⡟⠛⠙⠙⠛⠟⣿⣿⣿⣿⣷⡄",
            "   ⠙⠛⠁        ⣴⣿⣿⣿⣟⡟⠙⠛⠟⡗⠁  ⡄   ⠙⡟⡝⠙⣿⣷⡄",
            "           ⣕⣵⣿⣿⣟⡟⠛⠛⠁        ⠁   ⠑⠕⣕⣵⣝⡕",
            "         ⣴⣿⣿⣿⡟⠟⠟⠁⠁⠁             ⠁⡑⠙⠙⠟⣿⣷⡄",
            "        ⣀⣿⣿⡟⠁⠁                   ⠁  ⠁⠙⣿⣷⡄",
            "     ⠁⠁⢑⣿⣿⣿⡁                          ⠁⠙⠁",
            "       ⢹⣿⣿⣿⡅⡕⠁ ⣴⠁                   ⠁⠑⠁",
            "       ⠁⣽⣿⣿⣿⡇⡀ ⠁                        ⠑⡕⡀",
            "      ⢀⣿⣟⣝⡝⣿⣿⣷⡄⣄⡄                        ⠝⡕⡁",
            "⠁     ⣹⣿⣿⣿⡅⣽⣿⣿⣿⣿⡟⡕⠁⠁⠁⠁⠁⡁⡀      ⣀⡄      ⠁ ⠐⣿⣷⡅       ⣀⡀",
            "⠁     ⠁⠙⠙⠉⠁⠙⣿⣿⣟⡟⠁⠁  ⠁⡁⡕⡕⡁    ⠁⣕⣟⠟⠁        ⠙⣿⣷⣅⡀     ⠙⠁",
            "⠁⠁⠁⠁        ⠉⠙⣿⡅⡀⡀⡁ ⡑⡕⡕⠑⠁⠁    ⠉⠁      ⠁    ⠙⡿⣿⡗⠅",
            "⠁⠁⠁⠁⠁        ⠐⣿⡕⡕⡑⡁⡑⡕⡁⠁⠁⠁⡁⡁⠁⠁⠁ ⡑⠁         ⡅⠁⡑⠁⠁⠁⠁⠁⠁⠁",
            "⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⣑⣿⡗⡁⠁⠁⡑⡕⡁⡁⡁⡁⠁⡑⡑⠁⠁ ⠐⡕⡁       ⡑⡕⡅⡑⡁⠁⡁⡁⡁⡁⠁⠁⠁",
            "⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠙⠟⠁⣵⣕⡕⡑⠑⡑⡑⡁⡑⡑⠑⠁⠁  ⡑⡕⡁⠁ ⠁⠁   ⡅⠁⠑⠑⡕⣕⡕⣕⣕⡕⡁⡁⡁",
            "⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⠁⡁⠁⡁⠙⣿⣷⡅⠁⡁⠁⠁⠁⠁⠁⠁   ⣕⣕⡅⠁  ⠁⡁⡁⡁⠁   ⠁⠁⠁⠁⠙⠙⠑⠙⡿",
            "⣕⡅⡁⡁⡁⡁⠁⠁⠁⡁⡁⠁⠁⠁⠁⠁⡁⡙⡟⣵⣵⣕⡁⠁⠁⠁⢀⣀⡀⡐⡕⣝⣟⡕⠁  ⡁⡁⠁⠁",
            "⡟⡕⡕⡕⡑⡁⡁⡁⡕⣕⡕⣅⣅⣅⡅⣕⣿⣿⡟⠟⠟⠟⠁   ⠈⠛⠟⡕⡑⣝⣟⡅  ⠁⠁⠁",
            "⡑⣝⣝⣕⣕⣕⣕⡕⡝⠙⠁⠙⠙⠁⠁⠉⠉⠁           ⠁⠙⣝⣟⡅",
            "⣕⣿⣿⣿⡟⠉⠁⠁⠁                      ⠁⠉⠁",
            "⡿⡟⠛⠉⠁⠁",
           } 
            
           local date = os.date("%A")
           dashboard.section.footer.val = string.format("It's %s, code well !", date)

            dashboard.section.buttons.val = {
                dashboard.button("f", "  Find Files", ":lua Snacks.picker.files({ cwd = vim.fn.getcwd() })<CR>"),
                dashboard.button("e", "  Explorer", ":Files<CR>"),
                dashboard.button("p", "  Projects", ":lua require('workspace').open()<CR>"),
                dashboard.button("c", "  Config", ":lua require('config.files').open(vim.fn.stdpath('config'))<CR>"),
                dashboard.button("q", "  Quit", ":qa<CR>"),
            }

            alpha.setup(dashboard.config)
        end,
    },
}
