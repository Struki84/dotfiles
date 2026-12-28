local map = {
  ["catppuccin"] = "catppuccin-nvim",
  ["frosted-glass-catppuccin"] = "catppuccin-nvim",
  ["catppuccin-latte"] = "catppuccin-latte",
  ["tokyo-night"] = "tokyonight-night",
  ["gruvbox"] = "gruvbox",
  ["kanagawa"] = "kanagawa",
  ["nord"] = "nord",
  ["rose-pine"] = "rose-pine-dawn",
  ["everforest"] = "everforest",
  ["flexoki-light"] = "flexoki-light",
  ["matte-black"] = "matteblack",
  ["osaka-jade"] = "bamboo",
  ["ristretto"] = "monokai-pro",
  ["miasma"] = "miasma",
  ["retro-82"] = "retro-82",
  ["lumon"] = "lumon",
  ["ethereal"] = "ethereal",
  ["hackerman"] = "hackerman",
  ["last-horizon"] = "aether",
  ["vantablack"] = "vantablack",
  ["white"] = "white",
}

local function theme_colors()
  local theme = {}
  local ok, lines = pcall(vim.fn.systemlist, { "omarchy-theme-color", "--all" })
  if not ok or vim.v.shell_error ~= 0 then return theme end

  for _, line in ipairs(lines) do
    local key, value = line:match "^(%S+)\t(.+)$"
    if key then theme[key] = value end
  end
  return theme
end

-- Themes without their own colorscheme get aether, filled with the theme's colors.
local function setup_aether(theme, name)
  require("aether").setup {
    on_highlights = function(highlights, colors)
      -- Mode colors in the statusline.
      highlights.HeirlineNormal = { bg = colors.blue }
      highlights.HeirlineInsert = { bg = colors.green }
      highlights.HeirlineVisual = { bg = colors.bright_magenta or colors.magenta }
      highlights.HeirlineReplace = { bg = colors.red }
      highlights.HeirlineCommand = { bg = colors.orange }
      highlights.HeirlineTerminal = { bg = colors.cyan }

      if name ~= "frosted-glass" then return end

      -- White variables and ice cyan types.
      for _, group in ipairs {
        "Identifier",
        "@property",
        "@variable.member",
        "@variable.parameter",
        "@lsp.type.property",
        "@lsp.type.parameter",
      } do
        highlights[group] = { fg = colors.fg }
      end
      for _, group in ipairs { "Type", "Typedef", "Structure", "@type.builtin" } do
        highlights[group] = { fg = colors.bright_cyan, bold = true }
      end
    end,
    colors = {
      bg = theme.background,
      dark_bg = theme.dark_background,
      darker_bg = theme.darker_background,
      lighter_bg = theme.lighter_background,
      fg = theme.foreground,
      dark_fg = theme.dark_foreground,
      light_fg = theme.light_foreground,
      bright_fg = theme.bright_foreground,
      muted = theme.muted,
      red = theme.red,
      yellow = theme.yellow,
      orange = theme.orange,
      green = theme.green,
      cyan = theme.cyan,
      blue = theme.blue,
      magenta = theme.magenta,
      brown = theme.brown,
      bright_red = theme.bright_red,
      bright_yellow = theme.bright_yellow,
      bright_green = theme.bright_green,
      bright_cyan = theme.bright_cyan,
      bright_blue = theme.bright_blue,
      bright_magenta = theme.bright_magenta,
      accent = theme.accent,
      cursor = theme.bright_foreground,
      foreground = theme.foreground,
      background = theme.background,
      selection = theme.selection,
      selection_foreground = theme.selection_foreground,
      selection_background = theme.selection_background,
    },
  }
end

local function omarchy_colorscheme()
  local ok, lines = pcall(vim.fn.readfile, vim.fn.expand "~/.local/state/omarchy/current/theme.name")
  local name = ok and lines[1] and vim.trim(lines[1]) or ""
  local theme = theme_colors()
  local colorscheme = map[name] or "aether"

  -- Some colorschemes pick their light or dark version from this.
  vim.o.background = theme.mode == "light" and "light" or "dark"

  if colorscheme == "aether" then
    if not theme.background then return "catppuccin-nvim" end
    setup_aether(theme, name)
  end
  return colorscheme
end

---@type LazySpec
return {
  {
    "AstroNvim/astroui",
    ---@type AstroUIOpts
    opts = {
      icons = {
        LSPLoading1 = "⠋",
        LSPLoading2 = "⠙",
        LSPLoading3 = "⠹",
        LSPLoading4 = "⠸",
        LSPLoading5 = "⠼",
        LSPLoading6 = "⠴",
        LSPLoading7 = "⠦",
        LSPLoading8 = "⠧",
        LSPLoading9 = "⠇",
        LSPLoading10 = "⠏",
      },
    },
    config = function(_, opts)
      opts.colorscheme = omarchy_colorscheme()
      require("astroui").setup(opts)

      vim.api.nvim_create_user_command(
        "OmarchyReloadTheme",
        function() pcall(vim.cmd.colorscheme, omarchy_colorscheme()) end,
        {}
      )
    end,
  },
}
