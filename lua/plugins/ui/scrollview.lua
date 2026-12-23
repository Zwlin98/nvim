return {
    "dstein64/nvim-scrollview",
    event = "VeryLazy",
    config = function()
        require("scrollview").setup({
            current_only = true,
        })
    end,
}
