return {
  "nvim-lualine/lualine.nvim",
  lazy = false,
  build = false,
  dependencies = {
    "nvim-tree/nvim-web-devicons",
  },
  opts = function()
    local statusline = require("omega.statusline")
    local colors = require("solarized-osaka.colors").setup()

    return {
      options = {
        theme = "solarized-osaka",
        globalstatus = false,
        component_separators = "|",
        section_separators = "",
        disabled_filetypes = {
          winbar = {
            "NvimTree",
            "TelescopePrompt",
            "toggleterm",
            "dap-repl",
            "dapui_console",
            "dapui_watches",
            "dapui_stacks",
            "dapui_breakpoints",
            "dapui_scopes",
            "lazy",
            "help",
            "qf",
            "fugitive",
            "fugitiveblame",
            "git",
            "DiffviewFiles",
            "DiffviewFileHistory",
            "DiffviewLog",
          },
        },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = {
          { "branch", fmt = statusline.icon_label },
          {
            "diff",
            symbols = { added = "+  ", modified = "~  ", removed = "-  " },
          },
          {
            "diagnostics",
            sources = { "nvim_diagnostic" },
            sections = { "error", "warn" },
            symbols = { error = "E:  ", warn = "W:  " },
          },
        },
        lualine_c = {
          { "filename", path = 1, fmt = statusline.file_label },
        },
        lualine_x = { { "filetype", fmt = statusline.icon_label } },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      inactive_sections = {
        lualine_c = {
          { "filename", path = 1, fmt = statusline.file_label },
        },
      },
      tabline = {
        lualine_a = {
          {
            "buffers",
            fmt = statusline.buffer_label,
            filetype_names = {
              fugitive = "Git",
              DiffviewFiles = "Source Control",
            },
            buffers_color = {
              active = { fg = colors.base04, bg = colors.yellow, gui = "bold" },
              inactive = { fg = colors.base0, bg = colors.base02 },
            },
            symbols = {
              modified = "  [+]",
              alternate_file = "",
              directory = "",
            },
            section_separators = { left = "", right = "" },
            component_separators = { left = "│", right = "│" },
            separator = { right = "" },
            max_length = function()
              return vim.o.columns
            end,
          },
        },
      },
      winbar = {
        lualine_z = {
          {
            "filename",
            path = 1,
            fmt = statusline.file_label,
            color = { fg = colors.base04, bg = colors.magenta400, gui = "bold" },
          },
        },
      },
      inactive_winbar = {
        lualine_z = {
          {
            "filename",
            path = 1,
            fmt = statusline.file_label,
            color = { fg = colors.base0, bg = colors.base02 },
          },
        },
      },
      extensions = {
        "nvim-tree",
        {
          filetypes = { "fugitive", "fugitiveblame", "git" },
          sections = {
            lualine_a = { "mode" },
            lualine_c = { statusline.git_context },
            lualine_y = { "progress" },
            lualine_z = { "location" },
          },
          inactive_sections = {
            lualine_c = { statusline.git_context },
            lualine_z = { "location" },
          },
        },
        {
          filetypes = { "DiffviewFiles" },
          sections = {
            lualine_c = { statusline.diffview_context },
          },
          inactive_sections = {
            lualine_c = { statusline.diffview_context },
          },
        },
        "toggleterm",
        "nvim-dap-ui",
      },
    }
  end,
}
