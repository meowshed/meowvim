-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/general.lua
-- @brief: Which-key entries for yanking, notes, help, quitting, terminals and spelling.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks
local open_scratch = shared.open_scratch
local copy_file_ref = shared.copy_file_ref
local copy_line_ref = shared.copy_line_ref

return {
  -- Yank / Copy references (OpenCode / Claude compatible)
  { "<leader>y", group = "Yank", icon = "󰆒" },
  {
    "<leader>yh",
    function()
      local ok, yanky_snacks = pcall(require, "yanky.sources.snacks")
      if ok then
        yanky_snacks.pick()
      else
        vim.notify("Snacks picker is unavailable", vim.log.levels.WARN)
      end
    end,
    desc = "Show Yank History",
  },
  {
    "<leader>yf",
    copy_file_ref,
    desc = "Copy File Reference",
  },
  {
    "<leader>yl",
    copy_line_ref,
    desc = "Copy Line Reference",
    mode = { "n", "v" },
  },

  -- Notes & Scratch
  { "<leader>N", group = "Notes", icon = "󰍔" },
  {
    "<leader>.",
    function()
      open_scratch()
    end,
    desc = "Scratch",
  },
  {
    "<leader>Ns",
    function()
      open_scratch()
    end,
    desc = "Open Scratch",
  },
  {
    "<leader>Nf",
    function()
      snacks.scratch.select()
    end,
    desc = "Find Scratch",
  },
  {
    "<leader>Nn",
    function()
      vim.ui.input({ prompt = "Scratch name: " }, function(name)
        if name and name ~= "" then
          snacks.scratch({ name = name })
        end
      end)
    end,
    desc = "Create Scratch",
  },

  -- Help & Discovery
  {
    "<leader>hn",
    function()
      snacks.notifier.show_history()
    end,
    desc = "Notification History",
  },
  {
    "<leader>hN",
    function()
      snacks.picker.noice()
    end,
    desc = "Noice Message History",
  },
  { "<leader>h", group = "Help", icon = "󰋖" },
  {
    "<leader>hh",
    function()
      snacks.picker.help()
    end,
    desc = "Search Help",
  },
  {
    "<leader>hc",
    function()
      snacks.picker.commands()
    end,
    desc = "Search Commands",
  },
  {
    "<leader>hk",
    function()
      snacks.picker.keymaps()
    end,
    desc = "Search Keymaps",
  },
  {
    "<leader>hm",
    function()
      snacks.picker.man()
    end,
    desc = "Search Man Pages",
  },

  -- Quit
  { "<leader>q", group = "Quit", icon = "󰅚" },
  { "<leader>qq", ":qa<CR>", desc = "Quit All" },
  { "<leader>qQ", ":qa!<CR>", desc = "Force Quit All" },
  {
    "<leader>qs",
    function()
      require("persistence").load()
    end,
    desc = "Restore Session",
  },
  {
    "<leader>qS",
    function()
      require("persistence").select()
    end,
    desc = "Select Session",
  },
  {
    "<leader>ql",
    function()
      require("persistence").load({ last = true })
    end,
    desc = "Restore Last Session",
  },
  {
    "<leader>qd",
    function()
      require("persistence").stop()
    end,
    desc = "Stop Session Saving",
  },

  -- External Terminal
  {
    "<F2>",
    function()
      snacks.terminal.toggle()
    end,
    desc = "Toggle Terminal",
    mode = { "n", "t" },
  },

  -- Terminal (alternate bindings kept from the snacks spec)
  {
    "<C-/>",
    function()
      snacks.terminal.toggle()
    end,
    desc = "Toggle Terminal",
    mode = { "n", "t" },
  },
  {
    "<C-_>",
    function()
      snacks.terminal.toggle()
    end,
    desc = "Toggle Terminal",
    mode = { "n", "t" },
  },

  -- LSP reference navigation (snacks.words)
  {
    "]w",
    function()
      snacks.words.jump(vim.v.count1)
    end,
    desc = "Next Reference",
  },
  {
    "[w",
    function()
      snacks.words.jump(-vim.v.count1)
    end,
    desc = "Previous Reference",
  },

  -- Spelling helpers
  {
    "zg",
    function()
      vim.cmd("silent normal! zg")
      vim.notify("Word added to spellfile", vim.log.levels.INFO)
    end,
    desc = "Add Word to Dictionary",
  },
  {
    "zw",
    function()
      vim.cmd("silent normal! zw")
      vim.notify("Word marked incorrect", vim.log.levels.INFO)
    end,
    desc = "Remove from Dictionary",
  },
}
