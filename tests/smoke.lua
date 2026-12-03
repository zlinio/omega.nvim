-- Run from the config directory after installing plugins and Mason tools:
-- nvim --headless -n -i NONE -c "lua dofile('tests/smoke.lua')"
-- This checks configuration and temporary fixtures; it never starts a build.
local root = vim.fn.tempname()
vim.fn.mkdir(root, "p")
local errors = {}
local notify = vim.notify
vim.notify = function(message, level, opts)
  if level and level >= vim.log.levels.ERROR then
    errors[#errors + 1] = message
  else
    notify(message, level, opts)
  end
end

local function buffer(filetype, name)
  local bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_set_current_buf(bufnr)
  if name then
    vim.api.nvim_buf_set_name(bufnr, name)
  end
  -- Test configuration without launching a language server.
  vim.cmd.setlocal({ args = { "filetype=" .. filetype }, mods = { noautocmd = true } })
  return bufnr
end

local function check()
  assert(vim.v.errmsg == "", vim.v.errmsg)
  local plugins = require("lazy.core.config").plugins
  for _, name in ipairs({ "mason.nvim", "nvim-lspconfig", "nvim-dap" }) do
    assert(not plugins[name]._.loaded, name .. " loaded during empty startup")
  end

  require("lazy").load({
    plugins = {
      "nvim-lspconfig",
      "nvim-dap",
      "conform.nvim",
      "diffview.nvim",
      "vim-fugitive",
      "nvim-tree.lua",
      "telescope.nvim",
      "gitsigns.nvim",
      "toggleterm.nvim",
      "nvim-autopairs",
      "mini.surround",
      "flash.nvim",
      "indent-blankline.nvim",
      "which-key.nvim",
    },
  })

  -- Native after/lsp overrides must retain lspconfig's commands and defaults.
  for _, name in ipairs({
    "ts_ls",
    "eslint",
    "gopls",
    "rust_analyzer",
    "zls",
    "html",
    "pyright",
    "ruff",
  }) do
    assert(vim.lsp.is_enabled(name), name .. " is disabled")
    assert(vim.lsp.config[name].cmd, name .. " lost its command")
  end
  for _, name in ipairs({ "ts_ls", "eslint" }) do
    local client = { server_capabilities = {} }
    vim.lsp.config[name].on_init(client)
    assert(client.server_capabilities.documentFormattingProvider == false)
    assert(type(vim.lsp.config[name].on_attach) == "function", name .. " lost its commands")
  end
  local ruff = { server_capabilities = {} }
  vim.lsp.config.ruff.on_init(ruff)
  assert(ruff.server_capabilities.hoverProvider == false)
  assert(vim.lsp.config.pyright.settings.python.analysis.typeCheckingMode == "basic")

  local dap = require("dap")
  for _, ft in ipairs({
    "javascript",
    "typescript",
    "javascriptreact",
    "typescriptreact",
    "go",
    "rust",
    "zig",
    "python",
  }) do
    assert(dap.configurations[ft] and #dap.configurations[ft] > 0, ft .. " has no debugger")
    for _, config in ipairs(dap.configurations[ft]) do
      assert(dap.adapters[config.type], ft .. " has an unresolved adapter")
    end
  end
  local sign = vim.fn.sign_getdefined("DapBreakpoint")[1]
  assert(sign.text:match("●") and sign.linehl == "DapBreakpointLine")

  local completion = require("omega.completion")
  for _, ft in ipairs({ "", "text", "markdown", "gitcommit", "gitrebase" }) do
    assert(not completion.auto_show({ bufnr = buffer(ft) }), "Popup in " .. ft)
  end
  local bufnr = buffer("typescript")
  assert(completion.auto_show({ bufnr = bufnr }))
  vim.bo.buftype = "nofile"
  assert(not completion.auto_show({ bufnr = bufnr }))
  vim.bo.buftype = ""
  vim.bo.modifiable = false
  assert(not completion.auto_show({ bufnr = bufnr }))
  vim.bo.modifiable = true

  local get_client = vim.lsp.get_client_by_id
  vim.lsp.get_client_by_id = function()
    return { offset_encoding = "utf-16" }
  end
  for _, case in ipairs({
    { suffix = " })", expected = "name: " },
    { suffix = "\n\n})", expected = "name: " },
    { suffix = ": value })", expected = "name" },
    { suffix = "() {} })", expected = "name" },
    { suffix = " /* comment */ })", expected = "name" },
    { suffix = " })", marker = "11", expected = "name" },
    { suffix = " })", snippet = true, expected = "name" },
    { suffix = " })", prefix = "foo({ text: '😀', ", expected = "name: " },
  }) do
    local prefix = (case.prefix or "foo({ ") .. "name"
    vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, vim.split(prefix .. case.suffix, "\n"))
    local item = {
      client_name = "ts_ls",
      client_id = 1,
      kind = vim.lsp.protocol.CompletionItemKind.Field,
      insertTextFormat = case.snippet and vim.lsp.protocol.InsertTextFormat.Snippet or nil,
      sortText = case.marker or "11\0name\0",
      textEdit = {
        newText = "name",
        range = {
          ["end"] = {
            line = 0,
            character = vim.str_utfindex(prefix, "utf-16", #prefix),
          },
        },
      },
    }
    completion.transform_items({ bufnr = bufnr }, { item })
    assert(item.textEdit.newText == case.expected, vim.inspect(case))
  end
  vim.lsp.get_client_by_id = get_client

  -- Formatter selection must use local tools and fall back without running them.
  local conform = require("conform")
  local bin = root .. "/node_modules/.bin"
  vim.fn.mkdir(bin, "p")
  vim.fn.writefile({ "{}" }, root .. "/package.json")
  bufnr = buffer("typescript", root .. "/sample.ts")
  local global_bin = root .. "/global-bin"
  vim.fn.mkdir(global_bin, "p")
  for _, name in ipairs({ "oxfmt", "prettier" }) do
    vim.fn.writefile({ "#!/bin/sh", "cat" }, global_bin .. "/" .. name)
    vim.fn.setfperm(global_bin .. "/" .. name, "rwx------")
  end
  local original_path = vim.env.PATH
  vim.env.PATH = global_bin .. ":" .. original_path
  assert(not conform.get_formatter_info("oxfmt", bufnr).available)
  assert(not conform.get_formatter_info("prettier", bufnr).available)
  vim.env.PATH = original_path
  for _, name in ipairs({ "prettier", "oxfmt" }) do
    vim.fn.writefile({ "#!/bin/sh", "cat" }, bin .. "/" .. name)
    vim.fn.setfperm(bin .. "/" .. name, "rwx------")
    local selected = conform.list_formatters_to_run(bufnr)
    assert(#selected == 1 and selected[1].name == name, "Wrong formatter priority")
  end
  vim.fn.delete(bin .. "/oxfmt")
  assert(conform.list_formatters_to_run(bufnr)[1].name == "prettier")

  -- Project search works from nested folders without a Git repository.
  local builtin = require("telescope.builtin")
  local find_files = builtin.find_files
  local search_root
  builtin.find_files = function(opts)
    search_root = opts.cwd
  end
  for index, marker in ipairs({
    "package.json",
    "go.mod",
    "Cargo.toml",
    "build.zig",
    "pyproject.toml",
  }) do
    local project = root .. "/project-" .. index
    vim.fn.mkdir(project .. "/src", "p")
    vim.fn.writefile({}, project .. "/" .. marker)
    buffer("text", project .. "/src/sample.txt")
    require("plugins.telescope").keys[1][2]()
    assert(search_root == project, "Project search missed " .. marker)
  end
  vim.fn.writefile({}, root .. "/pnpm-workspace.yaml")
  require("plugins.telescope").keys[1][2]()
  assert(search_root == root, "Workspace root must take priority over a package")
  vim.fn.mkdir(root .. "/.git", "p")
  require("plugins.telescope").keys[1][2]()
  assert(search_root == root, "Repository root must take priority over language manifests")
  builtin.find_files = find_files

  -- Exercise real lualine rendering with the default Nerd Font icons.
  local git = buffer("fugitive", root .. "/git-panel")
  local ts = buffer("typescript", root .. "/main.ts")
  local tsx = buffer("typescriptreact", root .. "/view.tsx")
  require("lualine").refresh({ place = { "tabline" } })
  vim.wait(150, function()
    return false
  end)
  local tabline = vim.api.nvim_eval_statusline(vim.o.tabline, {
    use_tabline = true,
    maxwidth = 1000,
  }).str
  local icons = require("nvim-web-devicons")
  for _, entry in ipairs({
    { icons.get_icon("git"), "Git" },
    { icons.get_icon("main.ts", "ts"), "main.ts" },
    { icons.get_icon("view.tsx", "tsx"), "view.tsx" },
  }) do
    assert(tabline:find(entry[1] .. "  " .. entry[2], 1, true), tabline)
  end
  for _, buf in ipairs({ git, ts, tsx }) do
    vim.api.nvim_buf_delete(buf, { force = true })
  end

  assert(vim.v.errmsg == "", vim.v.errmsg)
  assert(#errors == 0, table.concat(errors, "\n"))
end

local ok, err = xpcall(check, debug.traceback)
vim.notify = notify
vim.fn.delete(root, "rf")
if not ok then
  io.stderr:write(err .. "\n")
  vim.cmd.cquit()
else
  print("PASS: startup, LSP, DAP, completion, formatters, project search and statusline")
  vim.cmd("qa!")
end
