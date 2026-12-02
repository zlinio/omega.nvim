return {
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1000,
    build = false,
    opts = {
      style = "vivid",
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "dark",
      },
      on_highlights = function(highlights, colors)
        highlights.TabLineFill = { bg = "NONE" }
        highlights.WinBar = { fg = colors.base0, bg = "NONE" }
        highlights.WinBarNC = { fg = colors.base01, bg = "NONE" }

        -- Keep completion panels readable over the transparent editor.
        highlights.BlinkCmpMenu = { fg = colors.base0, bg = colors.base02 }
        highlights.BlinkCmpLabel = { fg = colors.base0 }
        highlights.BlinkCmpMenuBorder = { fg = colors.yellow, bg = colors.base02 }
        highlights.BlinkCmpMenuSelection = {
          fg = colors.base04,
          bg = colors.yellow,
          bold = true,
        }
        highlights.BlinkCmpDoc = { link = "BlinkCmpMenu" }
        highlights.BlinkCmpDocBorder = { link = "BlinkCmpMenuBorder" }
        highlights.BlinkCmpDocSeparator = { link = "BlinkCmpMenuBorder" }
        highlights.BlinkCmpSignatureHelp = { link = "BlinkCmpMenu" }
        highlights.BlinkCmpSignatureHelpBorder = { link = "BlinkCmpMenuBorder" }
      end,
    },
    config = function(_, opts)
      require("solarized-osaka").setup(opts)
      vim.cmd.colorscheme("solarized-osaka")
    end,
  },
}
