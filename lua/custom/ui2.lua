local ok, ui2 = pcall(require, "vim._core.ui2")
if ok then
    vim.opt.messagesopt:append({ "maxheight:50", "timeout:4000" })
    ui2.enable({
        enable = true, -- Whether to enable or disable the UI.
        msg = { -- Options related to the message module.
            ---@type string|table<string, 'cmd'|'msg'|'pager'> Default message target
            ---or table mapping |ui-messages| kinds and triggers to a target.
            targets = "cmd",
            dialog = { -- Options related to dialog window.
                height = 0.5, -- Maximum height.
            },
            msg = { -- Options related to msg window.
                height = 0.5, -- Maximum height.
            },
            pager = { -- Options related to message window.
                height = 0.999, -- Maximum height.
            },
        },
    })
end
