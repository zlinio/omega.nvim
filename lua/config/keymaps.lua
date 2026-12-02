local map = vim.keymap.set

-- Everyday actions.
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>l", "<cmd>Lazy<CR>", { desc = "Manage plugins" })

-- Move between split windows.
map("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })

-- Keep the selection after changing indentation.
map("x", "<", "<gv", { desc = "Indent left and keep selection" })
map("x", ">", ">gv", { desc = "Indent right and keep selection" })
