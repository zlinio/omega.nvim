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

      require("mason-nvim-dap").setup({
        ensure_installed = { "python" },
        handlers = {
          python = function()
            require("dap-python").setup("debugpy-adapter")
          end,
        },
      })
    end,
  },
}
