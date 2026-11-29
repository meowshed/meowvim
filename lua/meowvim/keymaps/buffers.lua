-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/buffers.lua
-- @brief: Which-key entries for buffers, windows, tabs and treesitter swaps.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks

return {
  -- Buffers
  { "<leader>b", group = "Buffers", icon = "󰮍" },
  {
    "<leader>bb",
    function()
      snacks.picker.buffers()
    end,
    desc = "List Buffers",
  },
  { "<leader>bn", ":new<CR>", desc = "Create Buffer" },
  { "<leader>br", ":BufRename<CR>", desc = "Rename Buffer" },
  {
    "<leader>bd",
    function()
      snacks.bufdelete()
    end,
    desc = "Delete Buffer",
  },
  {
    "<leader>bD",
    function()
      snacks.bufdelete({ force = true })
    end,
    desc = "Force Delete Buffer",
  },
  {
    "<leader>bo",
    function()
      snacks.bufdelete.other()
    end,
    desc = "Delete Other Buffers",
  },
  {
    "<leader>ba",
    function()
      snacks.bufdelete.all()
    end,
    desc = "Delete All Buffers",
  },
  {
    "<leader>bp",
    function()
      local ok, hbac = pcall(require, "hbac")
      if ok then
        hbac.toggle_pin()
      end
    end,
    desc = "Toggle Pin",
  },
  {
    "<leader>bP",
    function()
      local ok, hbac = pcall(require, "hbac")
      if ok then
        hbac.pin_all()
      end
    end,
    desc = "Pin All Buffers",
  },
  {
    "<leader>bu",
    function()
      local ok, hbac = pcall(require, "hbac")
      if ok then
        hbac.unpin_all()
      end
    end,
    desc = "Unpin All Buffers",
  },

  -- Windows
  { "<leader>w", group = "Windows", icon = "" },
  { "<leader>wh", "<C-w>h", desc = "Focus Left Window" },
  { "<leader>wj", "<C-w>j", desc = "Focus Lower Window" },
  { "<leader>wk", "<C-w>k", desc = "Focus Upper Window" },
  { "<leader>wl", "<C-w>l", desc = "Focus Right Window" },
  { "<leader>ws", "<C-w>s", desc = "Split Window Horizontally" },
  { "<leader>wv", "<C-w>v", desc = "Split Window Vertically" },
  { "<leader>wc", "<C-w>c", desc = "Close Window" },
  { "<leader>wo", "<C-w>o", desc = "Close Other Windows" },
  { "<leader>w=", "<C-w>=", desc = "Equalize Windows" },
  { "<leader>w>", "<C-w>>", desc = "Increase Width" },
  { "<leader>w<", "<C-w><", desc = "Decrease Width" },
  { "<leader>w+", "<C-w>+", desc = "Increase Height" },
  { "<leader>w-", "<C-w>-", desc = "Decrease Height" },
  { "<leader>wH", "<C-w>H", desc = "Move Window Far Left" },
  { "<leader>wL", "<C-w>L", desc = "Move Window Far Right" },
  { "<leader>wK", "<C-w>K", desc = "Move Window to Top" },
  { "<leader>wJ", "<C-w>J", desc = "Move Window to Bottom" },
  -- Tab operations
  { "<leader>wt", "<cmd>tabnew<CR>", desc = "New Tab" },
  { "<leader>wT", "<cmd>tabclose<CR>", desc = "Close Tab" },

  -- Swap (treesitter textobjects)
  { "<leader>S", group = "Swap", icon = "" },
  {
    "<leader>S>",
    function()
      require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
    end,
    desc = "Swap With Next Parameter",
  },
  {
    "<leader>S<",
    function()
      require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
    end,
    desc = "Swap With Previous Parameter",
  },
}
