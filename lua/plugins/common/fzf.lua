return {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    init = function()
        ---@diagnostic disable-next-line: duplicate-set-field
        vim.ui.select = function(...)
            require("fzf-lua").register_ui_select()
            return vim.ui.select(...)
        end
    end,
    keys = {
        {
            "<M-p>",
            function()
                require("fzf-lua").builtin()
            end,
            desc = "FzfLua builtin",
        },
        {
            "<M-e>",
            function()
                require("fzf-lua").files()
            end,
            desc = "Find Files with fzf",
        },
        {
            "<M-r>",
            function()
                require("fzf-lua").buffers()
            end,
            desc = "Find Buffers with fzf",
        },
        {
            "<M-t>",
            function()
                require("fzf-lua").tabs()
            end,
            desc = "Find Tabs with fzf",
        },
        {
            "<M-`>",
            function()
                require("fzf-lua").lsp_document_symbols()
            end,
            desc = "Document Symbols(FzfLua)",
        },
        {
            "<M-s>",
            function()
                require("fzf-lua").blines()
            end,
            desc = "Fzf current buffer lines",
        },
        {
            "<M-s>",
            function()
                local vstart, vend = require("rikka").getCurrentSelectionRange()
                require("fzf-lua").blines({ start_line = vstart, end_line = vend })
            end,
            mode = "v",
            desc = "Fzf current buffer lines",
        },
        {
            "?",
            function()
                require("fzf-lua").grep_curbuf({ search = require("rikka").getCurrentWord() })
            end,
            desc = "Grep word in current buffer",
        },
        {
            "?",
            function()
                require("fzf-lua").grep_curbuf({ search = require("rikka").getVisualSelection() })
            end,
            mode = "v",
            desc = "Grep visual selection in current buffer",
        },
        {
            "<M-g>",
            function()
                require("fzf-lua").grep_cword()
            end,
            desc = "Grep Cword",
        },
        {
            "<M-g>",
            function()
                require("fzf-lua").grep_visual()
            end,
            mode = "v",
            desc = "Grep visual selection",
        },
        {
            "<C-h>",
            function()
                require("fzf-lua").git_bcommits({
                    winopts = {
                        height = 0.9,
                        preview = {
                            layout = "vertical",
                            vertical = "up:70%",
                        },
                    },
                })
            end,
            desc = "FzfLua Git file Commits history",
        },
        {
            "gf",
            function()
                require("fzf-lua").files({ query = require("rikka").getCurrentWord() })
            end,
            desc = "FzfLua Goto file",
        },
        {
            "gq",
            function()
                require("fzf-lua").diagnostics_document()
            end,
            desc = "FzfLua Document Diagnostics",
        },
        {
            "<M-z>",
            function()
                require("fzf-lua").jumps()
            end,
            desc = "FzfLua Jumplist",
        },
        {
            "<M-f>",
            function()
                require("fzf-lua").live_grep_native()
            end,
            desc = "FzfLua Live Grep",
        },
        {
            "<C-.>",
            function()
                require("fzf-lua").resume()
            end,
            desc = "Fzflua resume last command/query",
        },
    },
    config = function()
        local fzf = require("fzf-lua")
        local fzfPath = require("fzf-lua.path")
        local rikka = require("rikka")
        local fzfActions = require("fzf-lua.actions")

        local customActions = {}

        function customActions.openWithSublime(selected)
            if rikka.isRemote() then
                return
            end
            local entry = fzfPath.entry_to_file(selected[1])
            if entry.path == "<none>" then
                return
            end
            local line = entry.line or 1
            local col = entry.col or 1
            local pathFormat = string.format("%s:%s:%s", entry.path, line, col)
            vim.system({ "subl", pathFormat })
        end

        function customActions.makeSmartVsplit(options)
            -- options.ignored_filetypes should be a set/table, eg { aerial=true, NvimTree=true, ... }

            local ignored_filetypes = options and options.ignored_filetypes or {
                aerial = true,
            }

            -- helper: 获取所有可见窗口
            local function get_visible_windows()
                local visible = {}
                local function traverse(layout)
                    if type(layout) ~= "table" then
                        return
                    end
                    if layout[1] == "row" or layout[1] == "col" then
                        for _, l in ipairs(layout[2]) do
                            traverse(l)
                        end
                    elseif layout[1] == "leaf" then
                        table.insert(visible, layout[2])
                    end
                end
                traverse(vim.fn.winlayout())
                return visible
            end

            -- 这是闭包函数
            return function(selected, opts)
                if #selected ~= 1 then
                    return
                end

                local sourceWin = tonumber(opts.__CTX.winid)
                if not sourceWin or not vim.api.nvim_win_is_valid(sourceWin) then
                    return
                end

                local wins = get_visible_windows()

                local targetWins = {}
                for _, win in ipairs(wins) do
                    local cfg = vim.api.nvim_win_get_config(win)
                    if win ~= sourceWin and cfg.relative == "" then
                        local bufnr = vim.api.nvim_win_get_buf(win)
                        local ft = vim.api.nvim_get_option_value("filetype", { buf = bufnr })
                        if not ignored_filetypes[ft] then
                            table.insert(targetWins, win)
                        end
                    end
                end

                if #targetWins ~= 1 then
                    return fzfActions.file_vsplit(selected, opts)
                end

                local targetWin = targetWins[1]
                local entry = fzfPath.entry_to_file(selected[1])

                vim.api.nvim_set_current_win(targetWin)
                vim.cmd("edit " .. vim.fn.fnameescape(entry.path))
                if entry.line and entry.line > 0 then
                    vim.api.nvim_win_set_cursor(targetWin, { math.max(1, entry.line), math.max(0, (entry.col or 1) - 1) })
                end
            end
        end

        local cfgSmall = {
            -- previewer = false,
            winopts = {
                width = 0.4,
                height = 0.6,
                col = 0.5,
                row = 0.35,
                preview = {
                    layout = "vertical",
                    vertical = "up:60%",
                },
                backdrop = 100,
            },
            fzf_opts = {
                ["--layout"] = "reverse",
            },

            actions = {
                ["ctrl-o"] = customActions.openWithSublime,
            },
        }

        local cfgFiles = vim.tbl_deep_extend("force", cfgSmall, {
            line_query = true,
        })

        local rgOpts = {
            "--color=always",
            "--colors=match:fg:0xD0,0x87,0x70",
            "--column",
            "--line-number",
            "--no-heading",
            "--smart-case",
            "--max-columns=4096",
            "-e",
        }

        fzf.setup({
            files = cfgFiles,
            buffers = cfgSmall,
            tabs = cfgSmall,
            fzf_opts = {
                ["--layout"] = "default",
            },

            winopts = {
                backdrop = 100,
            },

            fzf_colors = {
                ["fg"] = { "fg", "Normal" },
                ["bg"] = { "bg", "Normal" },
                ["fg+"] = { "fg", "CursorLine" },
                ["bg+"] = { "bg", "CursorLine" },
                ["hl+"] = { "fg", "Statement" },
                ["info"] = { "fg", "PreProc" },
                ["border"] = { "fg", "Ignore" },
                ["prompt"] = { "fg", "Conditional" },
                ["pointer"] = { "fg", "Exception" },
                ["marker"] = { "fg", "Keyword" },
                ["spinner"] = { "fg", "Label" },
                ["header"] = { "fg", "Comment" },
                ["gutter"] = { "bg", "Normal" },
            },
            hls = {
                header_text = "DiagnosticError",
            },
            keymap = {
                builtin = {
                    true,
                    ["<C-d>"] = "preview-page-down",
                    ["<C-u>"] = "preview-page-up",
                },
                fzf = {
                    true,
                    ["ctrl-d"] = "preview-page-down",
                    ["ctrl-u"] = "preview-page-up",
                },
            },
            grep = {
                rg_opts = table.concat(rgOpts, " "),
                actions = {
                    ["ctrl-o"] = customActions.openWithSublime,
                    ["ctrl-s"] = fzfActions.file_vsplit,
                    ["ctrl-v"] = customActions.makeSmartVsplit(),
                    ["ctrl-q"] = { fn = fzf.actions.file_sel_to_qf, prefix = "select-all" },
                },
            },
            actions = {
                files = {
                    ["default"] = fzfActions.file_edit_or_qf,
                    ["ctrl-s"] = fzfActions.file_vsplit,
                    ["ctrl-v"] = customActions.makeSmartVsplit(),
                    ["ctrl-t"] = fzfActions.file_tabedit,
                    ["ctrl-q"] = { fn = fzf.actions.file_sel_to_qf, prefix = "select-all" },
                    ["alt-q"] = fzfActions.file_sel_to_qf,
                },
            },
        })

        fzf.register_ui_select()
    end,
}
