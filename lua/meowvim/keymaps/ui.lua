-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/ui.lua
-- @brief: Which-key entries for options, profiling, themes and undo history.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks
local toggles = shared.toggles

return {
  -- Options & UI
  { "<leader>o", group = "Options", icon = "" },
  { "<leader>oP", group = "Profiling", icon = "󰔟" },
  { "<leader>oPs", "<cmd>StartupTime<CR>", desc = "Profile Startup Time" },
  { "<leader>oPt", "<cmd>StartupTrends<CR>", desc = "Startup Time Trends" },
  {
    "<leader>oPp",
    function()
      require("meowvim.profiler").start()
    end,
    desc = "Start Profiling",
  },
  {
    "<leader>oPe",
    function()
      require("meowvim.profiler").stop()
    end,
    desc = "Stop Profiling",
  },
  {
    "<leader>oPl",
    function()
      require("meowvim.profiler").show_plugin_times()
    end,
    desc = "Plugin Load Times",
  },
  {
    "<leader>oPr",
    function()
      require("meowvim.profiler").measure_buffer_render()
    end,
    desc = "Measure Render Time",
  },
  {
    "<leader>og",
    function()
      local ok, indentscope = pcall(require, "mini.indentscope")
      if not ok then
        return
      end

      vim.g.miniindentscope_disable = not vim.g.miniindentscope_disable
      toggles.update("miniindentscope_disable")
      if vim.g.miniindentscope_disable then
        indentscope.undraw()
      end

      local level = vim.g.miniindentscope_disable and vim.log.levels.WARN or vim.log.levels.INFO
      local state = vim.g.miniindentscope_disable and "OFF" or "ON"
      vim.notify("Indent scope: " .. state, level)
    end,
    desc = "Toggle Indent Guides",
  },
  {
    "<leader>on",
    function()
      local current_is_relative = vim.wo.relativenumber
      local current_is_normal = vim.wo.number

      if not current_is_normal and not current_is_relative then
        vim.wo.number = true
        vim.g.number_mode = "number"
      elseif current_is_normal and not current_is_relative then
        vim.wo.relativenumber = true
        vim.g.number_mode = "relative"
      else
        vim.wo.number = false
        vim.wo.relativenumber = false
        vim.g.number_mode = "off"
      end
      toggles.update("number_mode")
      vim.notify("Numbers: " .. vim.g.number_mode:upper(), vim.log.levels.INFO)
    end,
    desc = "Toggle Numbers",
  },
  {
    "<leader>ow",
    function()
      vim.wo.wrap = not vim.wo.wrap
      vim.g.wrap = vim.wo.wrap
      toggles.update("wrap")
      local state = vim.wo.wrap and "ON" or "OFF"
      local level = vim.wo.wrap and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Wrap: " .. state, level)
    end,
    desc = "Toggle Wrap",
  },
  {
    "<leader>os",
    function()
      vim.wo.spell = not vim.wo.spell
      vim.g.spell = vim.wo.spell
      toggles.update("spell")
      local state = vim.wo.spell and "ON" or "OFF"
      local level = vim.wo.spell and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Spell: " .. state, level)
    end,
    desc = "Toggle Spell",
  },
  {
    "<leader>oc",
    function()
      vim.wo.cursorline = not vim.wo.cursorline
      vim.g.cursorline = vim.wo.cursorline
      toggles.update("cursorline")
      local state = vim.wo.cursorline and "ON" or "OFF"
      local level = vim.wo.cursorline and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Cursorline: " .. state, level)
    end,
    desc = "Toggle Cursorline",
  },
  { "<leader>oa", ":AutoSaveToggle<CR>", desc = "Toggle Auto Save" },
  { "<leader>of", ":FormatToggle<CR>", desc = "Toggle Format on Save" },
  {
    "<leader>od",
    function()
      vim.g.snacks_dim = not vim.g.snacks_dim
      toggles.update("snacks_dim")
      if vim.g.snacks_dim then
        snacks.dim.enable()
      else
        snacks.dim.disable()
      end
    end,
    desc = "Toggle Dim Background",
  },
  {
    "<leader>oe",
    function()
      if vim.wo.signcolumn == "yes" or vim.wo.signcolumn == "auto" then
        vim.wo.signcolumn = "no"
        vim.g.signcolumn = "no"
        vim.notify("Sign column: OFF", vim.log.levels.WARN)
      else
        vim.wo.signcolumn = "yes"
        vim.g.signcolumn = "yes"
        vim.notify("Sign column: ON", vim.log.levels.INFO)
      end
      toggles.update("signcolumn")
    end,
    desc = "Toggle Signcolumn",
  },
  {
    "<leader>ol",
    function()
      vim.wo.list = not vim.wo.list
      vim.g.list = vim.wo.list
      toggles.update("list")
      local state = vim.wo.list and "ON" or "OFF"
      local level = vim.wo.list and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Whitespace characters: " .. state, level)
    end,
    desc = "Toggle Whitespace",
  },
  {
    "<leader>oh",
    function()
      vim.o.hlsearch = not vim.o.hlsearch
      vim.g.hlsearch = vim.o.hlsearch
      toggles.update("hlsearch")
      local state = vim.o.hlsearch and "ON" or "OFF"
      local level = vim.o.hlsearch and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Search highlight: " .. state, level)
    end,
    desc = "Toggle Search Highlight",
  },
  {
    "<leader>ox",
    function()
      vim.g.diagnostics_enabled = not vim.g.diagnostics_enabled
      toggles.update("diagnostics_enabled")
      if vim.g.diagnostics_enabled then
        vim.diagnostic.enable(true)
        vim.notify("Diagnostics: ON", vim.log.levels.INFO)
      else
        vim.diagnostic.enable(false)
        vim.notify("Diagnostics: OFF", vim.log.levels.WARN)
      end
    end,
    desc = "Toggle Diagnostics",
  },
  {
    "<leader>oi",
    function()
      vim.g.inlay_hints_enabled = not vim.g.inlay_hints_enabled
      toggles.update("inlay_hints_enabled")
      if vim.lsp.inlay_hint then
        vim.lsp.inlay_hint.enable(vim.g.inlay_hints_enabled)
        local state = vim.g.inlay_hints_enabled and "ON" or "OFF"
        local level = vim.g.inlay_hints_enabled and vim.log.levels.INFO or vim.log.levels.WARN
        vim.notify("Inlay hints: " .. state, level)
      else
        vim.notify("Inlay hints not supported in this Neovim version", vim.log.levels.WARN)
      end
    end,
    desc = "Toggle Inlay Hints",
  },
  {
    "<leader>ot",
    function()
      vim.g.lint_enabled = not vim.g.lint_enabled
      toggles.update("lint_enabled")
      local state = vim.g.lint_enabled and "ON" or "OFF"
      local level = vim.g.lint_enabled and vim.log.levels.INFO or vim.log.levels.WARN
      vim.notify("Linting: " .. state, level)
    end,
    desc = "Toggle Linting",
  },
  {
    "<leader>oC",
    function()
      vim.g.copilot_enabled = not vim.g.copilot_enabled
      toggles.update("copilot_enabled")
      if vim.g.copilot_enabled then
        vim.cmd("Copilot enable")
        vim.notify("Copilot: ON", vim.log.levels.INFO)
      else
        if package.loaded["copilot"] then
          vim.cmd("Copilot disable")
        end
        vim.notify("Copilot: OFF", vim.log.levels.WARN)
      end
    end,
    desc = "Toggle Copilot",
  },
  {
    "<leader>op",
    function()
      -- Sync current toggles to config
      toggles.sync_to_config()

      -- Persist config to file
      local config = require("meowvim.config")
      if config.persist() then
        vim.notify("Settings persisted to " .. config.get_config_path(), vim.log.levels.INFO)
      else
        vim.notify("Failed to persist settings", vim.log.levels.ERROR)
      end
    end,
    desc = "Persist Settings",
  },

  -- Theme Settings (simplified)
  {
    "<leader>ok",
    function()
      local theme_manager = require("meowvim.theme_manager")
      theme_manager.show_menu()
    end,
    desc = "Theme Settings",
  },
  {
    "<leader>oK",
    function()
      local theme_manager = require("meowvim.theme_manager")
      theme_manager.quick_toggle()
    end,
    desc = "Quick Toggle Day/Night",
  },

  -- History
  { "<leader>u", group = "History", icon = "" },
  {
    "<leader>uu",
    function()
      snacks.picker.undo()
    end,
    desc = "Show Undo History",
  },
}
