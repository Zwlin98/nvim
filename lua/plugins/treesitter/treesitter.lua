return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local rikka = require("rikka")

        rikka.createCommand("TSInstallAll", function()
            require("nvim-treesitter").install("all", {
                max_jobs = 4,
            })
        end, { desc = "Install all treesitter parsers" })

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("treesitter.setup", {}),
            callback = function(args)
                local buf = args.buf
                local filetype = args.match

                local language = vim.treesitter.language.get_lang(filetype) or filetype
                if pcall(vim.treesitter.start, buf, language) then
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
