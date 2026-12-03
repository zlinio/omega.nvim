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
        comments = { italic = false, bold = false },
        keywords = { italic = false, bold = false },
        functions = { italic = false, bold = false },
        variables = { italic = false, bold = false },
        sidebars = "transparent",
        floats = "dark",
      },
      on_highlights = function(highlights, colors)
        -- Language-specific captures can override the shared syntax styles.
        for name, highlight in pairs(highlights) do
          if
            type(highlight) == "table"
            and name:sub(1, 1) == "@"
            and not name:match("^@markup")
          then
            highlight.italic = false
            highlight.bold = false
          end
        end
        highlights.MatchParen.bold = false
        highlights.DiffText.bold = false

        highlights.TabLineFill = { bg = "NONE" }
        highlights.WinBar = { fg = colors.base0, bg = "NONE" }
        highlights.WinBarNC = { fg = colors.base01, bg = "NONE" }

        -- Use a muted theme red without overriding syntax foreground colors.
        highlights.DapBreakpointLine = { bg = colors.red950 }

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
