return {
    "stevearc/aerial.nvim",
    cmd = { "AerialToggle", "AerialOpen", "AerialNavToggle" },
    keys = {
        { "<leader>o", "<CMD>AerialToggle<CR>", desc = "Toggle File Outline" },
    },
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    config = function()
        local aerial = require("aerial")
        local rikka = require("rikka")
        local opts = {
            backends = {
                ["_"] = { "lsp", "treesitter", "markdown" },
                ["c"] = { "lsp", "treesitter" },
            },

            layout = {
                min_width = 30,
            },
            -- autojump = true,
            lsp = {
                diagnostics_trigger_update = true,

                update_when_errors = true,

                update_delay = 300,
            },

            treesitter = {
                update_delay = 300,
            },

            markdown = {
                update_delay = 300,
            },

            disable_max_lines = 20480,
        }
        aerial.setup(opts)
    end,
}
