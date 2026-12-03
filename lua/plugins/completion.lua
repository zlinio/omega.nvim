local function add_property_colon(ctx, item)
  if
    item.client_name ~= "ts_ls"
    or item.kind ~= vim.lsp.protocol.CompletionItemKind.Field
    or item.insertTextFormat == vim.lsp.protocol.InsertTextFormat.Snippet
  then
    return
  end

  -- tsserver's SortText.ObjectLiteralProperty uses priority .. "\0" .. name .. "\0".
  -- Property access and destructuring completions do not have this marker.
  local property = (item.sortText or ""):match("^z?%d+%z([^%z]+)%z$")
  local edit = item.textEdit
  local range = edit and (edit.replace or edit.range)
  if not property or not range or edit.newText ~= property then
    return
  end

  local client = vim.lsp.get_client_by_id(item.client_id)
  if not client then
    return
  end

  local position = range["end"]
  local row = position.line
  local line = vim.api.nvim_buf_get_lines(ctx.bufnr, row, row + 1, false)[1]
  if not line then
    return
  end

  local column = vim.str_byteindex(line, client.offset_encoding, position.character, false)
  local next_char = line:sub(column + 1):match("%S")
  local line_count = vim.api.nvim_buf_line_count(ctx.bufnr)
  while not next_char and row + 1 < line_count do
    row = row + 1
    line = vim.api.nvim_buf_get_lines(ctx.bufnr, row, row + 1, false)[1]
    next_char = line:match("%S")
  end

  -- Only fill an empty value slot; preserve existing colons, methods, and comments.
  if not next_char or next_char == "," or next_char == "}" then
    edit.newText = property .. ": "
  end
end

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    build = false,
    event = "InsertEnter",
    opts = {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      fuzzy = {
        implementation = "lua",
      },
      cmdline = {
        completion = {
          menu = { auto_show = false },
        },
      },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        providers = {
          lsp = {
            transform_items = function(ctx, items)
              for _, item in ipairs(items) do
                add_property_colon(ctx, item)
              end
              return items
            end,
          },
        },
      },
      completion = {
        menu = {
          -- Keep prose and auxiliary inputs quiet; manual completion still works.
          auto_show = function(ctx)
            local buffer = vim.bo[ctx.bufnr]
            return buffer.buftype == ""
              and buffer.modifiable
              and not vim.tbl_contains({
                "",
                "text",
                "markdown",
                "gitcommit",
                "gitrebase",
              }, buffer.filetype)
          end,
          border = "rounded",
          winblend = 0,
          min_width = 28,
          draw = {
            -- Keep every part of the selected item readable on its bright background.
            cursorline_priority = 30000,
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 300,
          window = {
            border = "rounded",
            winblend = 0,
          },
        },
      },
      signature = {
        enabled = true,
        window = {
          border = "rounded",
          winblend = 0,
        },
      },
    },
  },
}
