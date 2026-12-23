return {
    "leap.nvim",
    url = "https://codeberg.org/andyg/leap.nvim.git",
    keys = {
        { "s", "<Plug>(leap)", mode = "n", desc = "Leap" },
        { "S", "<Plug>(leap-from-window)", mode = "n", desc = "Leap from window" },
    },
    dependencies = {
        "tpope/vim-repeat",
    },
    config = function()
        local rikka = require("rikka")

        -- LeapLabelDimmed
        -- LeapMatch
        -- LeapLabel
        local LeapColors = {
            LeapLabelDimmed = { bg = "NONE", fg = rikka.color.grayWhite, bold = true },
            LeapMatch = { bg = "NONE", fg = rikka.color.orange, bold = true },
            LeapLabel = { bg = "NONE", fg = rikka.color.green, bold = true },
        }

        for group, color in pairs(LeapColors) do
            rikka.setHightlight(group, color)
        end
    end,
}
