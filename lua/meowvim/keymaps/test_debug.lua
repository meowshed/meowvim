-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/test_debug.lua
-- @brief: Which-key entries for tests, review, task execution and debugging.

local shared = require("meowvim.keymaps.shared")
local safe_require = shared.safe_require
local mr_action = shared.mr_action

return {
  -- Tests
  { "<leader>t", group = "Tests", icon = "󰙨" },
  {
    "<leader>tn",
    function()
      require("neotest").run.run()
    end,
    desc = "Run Nearest Test",
  },
  {
    "<leader>tf",
    function()
      require("neotest").run.run(vim.fn.expand("%"))
    end,
    desc = "Run File Tests",
  },
  {
    "<leader>ts",
    function()
      require("neotest").run.run_suite()
    end,
    desc = "Run Test Suite",
  },
  {
    "<leader>tS",
    function()
      require("neotest").summary.toggle()
    end,
    desc = "Toggle Test Summary",
  },
  {
    "<leader>to",
    function()
      require("neotest").output.open({ enter = true })
    end,
    desc = "Show Test Output",
  },
  {
    "<leader>td",
    function()
      require("neotest").run.run({ strategy = "dap" })
    end,
    desc = "Debug Nearest Test",
  },
  {
    "<leader>tx",
    function()
      require("neotest").run.stop()
    end,
    desc = "Stop Tests",
  },

  -- Review
  { "<leader>r", group = "Review", icon = "" },
  -- In visual mode add_comment reads the live selection itself (meow.review 0.3.0).
  { "<leader>ra", mr_action("add_comment"), desc = "Add Comment", mode = { "n", "v" } },
  { "<leader>rd", mr_action("delete_comment"), desc = "Delete Comment", mode = { "n", "v" } },
  { "<leader>rE", mr_action("edit_comment"), desc = "Edit Comment" },
  { "<leader>rv", mr_action("view_comment"), desc = "View Comment" },
  { "<leader>re", mr_action("export_review"), desc = "Export Review" },
  {
    "<leader>rf",
    function()
      local mr = safe_require("meow.review")
      if mr then
        mr.export_review("file_prompt")
      end
    end,
    desc = "Export Review to File",
  },
  { "<leader>rF", mr_action("export_current_file"), desc = "Export Current File" },
  { "<leader>rC", mr_action("export_and_clear"), desc = "Export and Clear" },
  { "<leader>rc", mr_action("clear_all"), desc = "Clear All" },
  { "<leader>rg", mr_action("goto_comment"), desc = "Go to Comment" },
  { "<leader>rG", mr_action("goto_comment_in_file"), desc = "Go to Comment in File" },
  { "<leader>rt", mr_action("goto_comment_by_type"), desc = "Go to Comment by Type" },
  { "<leader>rx", mr_action("resolve_comment"), desc = "Resolve Comment" },
  { "<leader>rX", mr_action("resolve_all_comments"), desc = "Resolve All" },
  { "<leader>rV", mr_action("validate"), desc = "Validate Annotations" },
  { "<leader>rr", mr_action("reload"), desc = "Reload Review" },
  { "]r", mr_action("next_comment"), desc = "Next Review Comment", mode = "n" },
  { "[r", mr_action("prev_comment"), desc = "Previous Review Comment", mode = "n" },

  -- Execute / Tasks
  { "<leader>x", group = "Execute", icon = "" },
  {
    "<leader>xr",
    function()
      local ok, overseer = pcall(require, "overseer")
      if ok then
        overseer.run_task()
      end
    end,
    desc = "Run Task Template",
  },
  {
    "<leader>xl",
    function()
      local ok, overseer = pcall(require, "overseer")
      if not ok then
        return
      end
      local tasks = overseer.list_tasks()
      local task = tasks[1]
      if task then
        overseer.run_action(task, "restart")
      else
        vim.notify("No recent tasks", vim.log.levels.WARN)
      end
    end,
    desc = "Restart Last Task",
  },
  {
    "<leader>xo",
    function()
      local ok, overseer = pcall(require, "overseer")
      if ok then
        overseer.toggle({ enter = false })
      end
    end,
    desc = "Toggle Task List",
  },

  -- Debug (nvim-dap loads on first use through these requires)
  { "<leader>d", group = "Debug", icon = "" },
  { "<leader>db", group = "Breakpoints", icon = "" },
  { "<leader>dv", group = "Inspect", icon = "󰈈" },
  {
    "<leader>dc",
    function()
      require("dap").continue()
    end,
    desc = "Continue or Run",
  },
  {
    "<leader>dt",
    function()
      require("dap").terminate()
    end,
    desc = "Terminate Debugger",
  },
  {
    "<leader>ds",
    function()
      require("dap").step_over()
    end,
    desc = "Step Over",
  },
  {
    "<leader>di",
    function()
      require("dap").step_into()
    end,
    desc = "Step Into",
  },
  {
    "<leader>do",
    function()
      require("dap").step_out()
    end,
    desc = "Step Out",
  },
  {
    "<leader>dr",
    function()
      require("dap").run_to_cursor()
    end,
    desc = "Run to Cursor",
  },
  {
    "<leader>dR",
    function()
      require("dap").repl.open()
    end,
    desc = "Open Debug REPL",
  },
  {
    "<leader>dB",
    function()
      require("dap").clear_breakpoints()
    end,
    desc = "Clear All Breakpoints",
  },
  {
    "<leader>dbt",
    function()
      require("dap").toggle_breakpoint()
    end,
    desc = "Toggle Breakpoint",
  },
  {
    "<leader>dbc",
    function()
      require("dap").set_breakpoint(vim.fn.input("Condition: "))
    end,
    desc = "Set Conditional Breakpoint",
  },
  {
    "<leader>dbl",
    function()
      require("dap").set_breakpoint(nil, nil, vim.fn.input("Log Message: "))
    end,
    desc = "Set Log Point",
  },
  {
    "<leader>dbe",
    function()
      require("dap").set_exception_breakpoints()
    end,
    desc = "Set Exception Breakpoints",
  },
  {
    "<leader>du",
    function()
      require("dapui").toggle()
    end,
    desc = "Toggle Debug UI",
  },
  {
    "<leader>dvs",
    function()
      local widgets = require("dap.ui.widgets")
      widgets.centered_float(widgets.scopes)
    end,
    desc = "View Debug Scopes",
  },
  {
    "<leader>dvf",
    function()
      local widgets = require("dap.ui.widgets")
      widgets.centered_float(widgets.frames)
    end,
    desc = "View Debug Frames",
  },
  {
    "<leader>dvh",
    function()
      require("dap.ui.widgets").hover()
    end,
    desc = "Inspect Hover Value",
    mode = { "n", "v" },
  },
  {
    "<leader>dvp",
    function()
      require("dap.ui.widgets").preview()
    end,
    desc = "Preview Variable Value",
    mode = { "n", "v" },
  },
}
