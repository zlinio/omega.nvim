return {
  {
    "mfussenegger/nvim-dap",
    build = false,
    cmd = {
      "DapContinue",
      "DapToggleBreakpoint",
      "DapClearBreakpoints",
      "DapStepOver",
      "DapStepInto",
      "DapStepOut",
      "DapTerminate",
      "DapToggleRepl",
    },
    keys = {
      {
        "<F5>",
        "<cmd>DapContinue<CR>",
        desc = "Start or continue debugging",
      },
      {
        "<F9>",
        "<cmd>DapToggleBreakpoint<CR>",
        desc = "Toggle breakpoint",
      },
      {
        "<F10>",
        "<cmd>DapStepOver<CR>",
        desc = "Step over",
      },
      {
        "<F11>",
        "<cmd>DapStepInto<CR>",
        desc = "Step into",
      },
      {
        "<S-F11>",
        "<cmd>DapStepOut<CR>",
        desc = "Step out",
      },
      {
        "<S-F5>",
        "<cmd>DapTerminate<CR>",
        desc = "Stop debugging",
      },
      {
        "<leader>ud",
        function()
          require("dapui").toggle()
        end,
        desc = "Toggle debug panels",
      },
    },
    dependencies = {
      {
        "rcarriga/nvim-dap-ui",
        build = false,
        dependencies = {
          {
            "nvim-neotest/nvim-nio",
            version = "*",
            build = false,
          },
        },
      },
      {
        "mfussenegger/nvim-dap-python",
        build = false,
      },
      {
        "jay-babu/mason-nvim-dap.nvim",
        version = "*",
        build = false,
        dependencies = { "mason-org/mason.nvim" },
      },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      vim.fn.sign_define("DapBreakpoint", {
        text = "●",
        texthl = "DiagnosticError",
        linehl = "DapBreakpointLine",
      })

      dapui.setup({
        floating = {
          border = "rounded",
        },
      })

      dap.listeners.before.launch.omega_dapui = function()
        dapui.open()
      end
      dap.listeners.before.attach.omega_dapui = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.omega_dapui = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.omega_dapui = function()
        dapui.close()
      end

      local function pick_executable()
        local path = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        return path ~= "" and path or dap.ABORT
      end

      -- Keep Delve external: Mason's recipe compiles it from source.
      dap.adapters.delve = {
        type = "server",
        port = "${port}",
        executable = {
          command = "dlv",
          args = { "dap", "-l", "127.0.0.1:${port}" },
        },
      }
      dap.adapters.go = dap.adapters.delve
      dap.configurations.go = {
        {
          name = "Go: Launch executable",
          type = "delve",
          request = "launch",
          mode = "exec",
          program = pick_executable,
          cwd = "${workspaceFolder}",
        },
        {
          name = "Go: Attach to process",
          type = "delve",
          request = "attach",
          mode = "local",
          processId = require("dap.utils").pick_process,
        },
      }

      require("mason-nvim-dap").setup({
        ensure_installed = { "python", "js", "codelldb" },
        handlers = {
          python = function()
            require("dap-python").setup("debugpy-adapter")
          end,
          js = function()
            for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
              dap.adapters[adapter] = {
                type = "server",
                host = "127.0.0.1",
                port = "${port}",
                executable = {
                  command = "js-debug-adapter",
                  args = { "${port}", "127.0.0.1" },
                },
              }
            end
            dap.adapters.node = dap.adapters["pwa-node"]
            dap.adapters.chrome = dap.adapters["pwa-chrome"]

            for _, filetype in ipairs({
              "javascript",
              "typescript",
              "javascriptreact",
              "typescriptreact",
            }) do
              local configurations = {
                {
                  name = "Node: Attach to process",
                  type = "pwa-node",
                  request = "attach",
                  processId = require("dap.utils").pick_process,
                  cwd = "${workspaceFolder}",
                  sourceMaps = true,
                  skipFiles = { "<node_internals>/**" },
                },
                {
                  name = "Browser: Attach on port 9222",
                  type = "pwa-chrome",
                  request = "attach",
                  address = function()
                    return vim.fn.input("Browser debug host: ", "127.0.0.1")
                  end,
                  port = 9222,
                  webRoot = "${workspaceFolder}",
                  sourceMaps = true,
                },
              }
              if filetype == "javascript" or filetype == "typescript" then
                table.insert(configurations, 1, {
                  name = "Node: Launch current file",
                  type = "pwa-node",
                  request = "launch",
                  program = "${file}",
                  cwd = "${workspaceFolder}",
                  console = "integratedTerminal",
                  sourceMaps = true,
                  skipFiles = { "<node_internals>/**" },
                })
              end
              dap.configurations[filetype] = configurations
            end
          end,
          codelldb = function(config)
            dap.adapters.codelldb = config.adapters
            dap.adapters.lldb = config.adapters

            for _, filetype in ipairs({ "rust", "zig" }) do
              dap.configurations[filetype] = {
                {
                  name = "Launch executable",
                  type = "codelldb",
                  request = "launch",
                  program = pick_executable,
                  cwd = "${workspaceFolder}",
                  sourceLanguages = filetype == "rust" and { "rust" } or nil,
                },
                {
                  name = "Attach to process",
                  type = "codelldb",
                  request = "attach",
                  pid = require("dap.utils").pick_process,
                  cwd = "${workspaceFolder}",
                  sourceLanguages = filetype == "rust" and { "rust" } or nil,
                },
              }
            end
          end,
        },
      })
    end,
  },
}
