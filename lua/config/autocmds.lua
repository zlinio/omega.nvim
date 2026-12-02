local group = vim.api.nvim_create_augroup("UserHighlightYank", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Briefly highlight copied text",
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})
