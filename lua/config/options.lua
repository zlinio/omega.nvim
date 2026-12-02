vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

-- Display.
opt.termguicolors = true
opt.title = true
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.fillchars:append({ eob = " " })

-- Use a blinking bar while entering text.
opt.guicursor:append("i-ci:ver15-blinkwait700-blinkoff400-blinkon400")

-- Indentation; project EditorConfig settings can override these defaults.
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true

-- Search and substitution preview.
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"

-- Window placement and edit history.
opt.splitbelow = true
opt.splitright = true
opt.undofile = true
opt.confirm = true
