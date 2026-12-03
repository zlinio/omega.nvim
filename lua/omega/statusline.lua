local M = {}

-- Lualine already inserts one space after icons.
function M.icon_label(text)
  return text ~= "" and (" " .. text) or text
end

function M.buffer_label(text, buffer)
  return buffer.icon ~= "" and M.icon_label(text) or text
end

function M.file_label(path)
  if vim.wo.diff and vim.w.omega_diff_label then
    return vim.w.omega_diff_label:gsub("%%", "%%%%")
  end
  return path
end

function M.git_context()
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

function M.diffview_context()
  local lib = package.loaded["diffview.lib"]
  local view = lib and lib.get_current_view()
  if not view then
    return "Source Control"
  end

  local context = view.adapter.ctx
  local parts = { "Source Control", vim.fs.basename(context.toplevel) }
  -- Read this view's HEAD without spawning Git on every statusline refresh.
  local ok, lines = pcall(vim.fn.readfile, context.dir .. "/HEAD", "", 1)
  if ok and lines[1] then
    local branch = lines[1]:match("^ref: refs/heads/(.+)$") or lines[1]:sub(1, 7)
    if branch ~= "" then
      table.insert(parts, branch)
    end
  end

  return table.concat(parts, " · "):gsub("%%", "%%%%")
end

return M
