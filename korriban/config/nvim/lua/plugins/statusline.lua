-- Flat statusline: only the mode has a background, no slants or rounded ends.
---@type LazySpec
return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local status = require "astroui.status"
    local flat = { separator = "none", color = "bg" }
    -- Thick border in the color of the current mode.
    local border = {
      provider = " ",
      hl = function() return { bg = status.hl.mode_bg() } end,
    }

    opts.statusline = {
      hl = { fg = "fg", bg = "bg" },

      -- Left: mode, file, git
      status.component.mode {
        mode_text = { padding = { left = 1, right = 1 } },
        surround = { separator = "none", color = status.hl.mode_bg },
        hl = { fg = "bg", bold = true },
      },
      status.component.file_info {
        filename = { fallback = "Empty" },
        filetype = false,
        file_read_only = false,
        padding = { left = 2 },
        surround = { separator = "none", color = "bg", condition = false },
      },
      status.component.git_branch { padding = { left = 2 }, surround = flat },
      status.component.git_diff { padding = { left = 1 }, surround = flat },

      status.component.fill(),

      -- Right: errors, language server, position, project folder
      status.component.lsp { lsp_client_names = false, padding = { right = 2 }, surround = flat },
      status.component.diagnostics { padding = { right = 2 }, surround = flat },
      status.component.lsp { lsp_progress = false, padding = { right = 1 }, surround = flat },
      { condition = status.condition.lsp_attached, border, { provider = " " } },
      status.component.nav {
        ruler = { padding = { right = 1 } },
        percentage = { padding = { right = 2 } },
        scrollbar = false,
        surround = flat,
      },
      { provider = require("astroui").get_icon("FolderClosed", 1), hl = "Directory" },
      status.component.file_info {
        filename = {
          fname = function(bufnr) return vim.fn.getcwd(bufnr) end,
        },
        filetype = false,
        file_icon = false,
        file_modified = false,
        file_read_only = false,
        padding = { right = 1 },
        surround = { separator = "none", color = "bg", condition = false },
      },
      border,
    }
  end,
}
