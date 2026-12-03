-- Treat a directory argument as the workspace; open the file tree on demand.
if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  local directory = vim.fn.fnamemodify(vim.fn.argv(0), ":p")
  vim.cmd.cd(vim.fn.fnameescape(directory))
  vim.cmd("%argdelete")
  local bufnr = vim.fn.bufnr(directory)
  if bufnr ~= -1 then
    vim.api.nvim_buf_delete(bufnr, {})
  end
end

-- Load editor defaults first; lazy.nvim loads plugin specs and omega modules on demand.
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
