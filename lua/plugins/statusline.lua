local function file_label(path)
  if vim.wo.diff and vim.w.omega_diff_label then
    return vim.w.omega_diff_label:gsub("%%", "%%%%")
  end
  return path
end

local function git_context()
  if vim.fn.exists("*FugitiveResult") == 0 then
    return "Git"
  end

  local views = {
    fugitive = "Git status",
    fugitiveblame = "Git blame",
  }
  local view = views[vim.bo.filetype] or "Git"
  local result = vim.fn.FugitiveResult(vim.api.nvim_get_current_buf())
  if result.args and result.args[1] then
    view = "Git " .. result.args[1]
  elseif vim.b.fugitive_type == "commit" then
    view = "Git show " .. vim.fn.FugitiveParse()[1]:sub(1, 7)
  end

  local parts = {}
  local root = vim.fn.FugitiveWorkTree()
  if root ~= "" then
    table.insert(parts, vim.fs.basename(root))
  end
  local branch = vim.fn.FugitiveHead(7)
  if branch ~= "" then
    table.insert(parts, branch)
  end
  table.insert(parts, view)

  return table.concat(parts, " · "):gsub("%%", "%%%%")
end

return {
  {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    build = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    opts = function()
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
            "branch",
            "diff",
            {
              "diagnostics",
              sources = { "nvim_diagnostic" },
              sections = { "error", "warn" },
              symbols = { error = "E:", warn = "W:" },
            },
          },
          lualine_c = {
            { "filename", path = 1, fmt = file_label },
          },
          lualine_x = { "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        inactive_sections = {
          lualine_c = {
            { "filename", path = 1, fmt = file_label },
          },
        },
        tabline = {
          lualine_a = {
            {
              "buffers",
              filetype_names = {
                DiffviewFiles = "Source Control",
              },
              buffers_color = {
                active = { fg = colors.base04, bg = colors.yellow, gui = "bold" },
                inactive = { fg = colors.base0, bg = colors.base02 },
              },
              symbols = {
                modified = " [+]",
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
              fmt = file_label,
              color = { fg = colors.base04, bg = colors.magenta400, gui = "bold" },
            },
          },
        },
        inactive_winbar = {
          lualine_z = {
            {
              "filename",
              path = 1,
              fmt = file_label,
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
              lualine_c = { git_context },
              lualine_y = { "progress" },
              lualine_z = { "location" },
            },
            inactive_sections = {
              lualine_c = { git_context },
              lualine_z = { "location" },
            },
          },
          "toggleterm",
          "nvim-dap-ui",
        },
      }
    end,
  },
}
