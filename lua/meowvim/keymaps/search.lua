-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/search.lua
-- @brief: Which-key entries for search, jumping and navigation.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks
local flash_action = shared.flash_action
local glance_action = shared.glance_action

return {
  -- Search & Navigaton
  { "<leader>s", group = "Search", icon = "" },
  {
    "<leader>s/",
    function()
      snacks.picker.grep()
    end,
    desc = "Search Project Text",
  },
  {
    "<leader>sb",
    function()
      snacks.picker.grep_buffers()
    end,
    desc = "Search Open Buffers",
  },
  {
    "<leader>sg",
    function()
      snacks.picker.git_grep()
    end,
    desc = "Search Git Repository",
  },
  {
    "<leader>sr",
    function()
      local ok, spectre = pcall(require, "spectre")
      if not ok then
        return
      end
      local mode = vim.fn.mode()
      if mode == "v" or mode == "V" then
        spectre.open_visual()
      else
        spectre.open()
      end
    end,
    desc = "Search and Replace",
    mode = { "n", "x" },
  },
  {
    "<leader>st",
    function()
      -- todo-comments registers the picker source in its setup, so load the
      -- plugin before asking snacks for the source.
      require("todo-comments")
      snacks.picker.todo_comments()
    end,
    desc = "List TODO Comments",
  },
  {
    "<leader>sm",
    function()
      snacks.picker.marks()
    end,
    desc = "Search Marks",
  },

  -- Flash Jump
  { "<leader><space>", flash_action("jump", false), desc = "Jump", mode = { "n", "x", "o" } },
  { "<leader>j", group = "Jump To", icon = "󰜈" },
  { "<leader>jt", flash_action("treesitter"), desc = "Treesitter Node", mode = { "n", "x", "o" } },
  { "<leader>ja", flash_action("jump", true), desc = "All Windows", mode = { "n", "x", "o" } },
  { "<leader>jm", flash_action("remote"), desc = "Remote Target", mode = { "n", "x", "o" } },

  -- Navigation
  { "<leader>n", group = "Navigate", icon = "󰹸" },
  { "<leader>nd", glance_action("definitions"), desc = "Navigate to Definition" },
  {
    "<leader>nD",
    function()
      require("meowvim.util.lsp").require_capability("textDocument/declaration", function()
        snacks.picker.lsp_declarations()
      end, "go to declaration")
    end,
    desc = "Declaration",
  },
  { "<leader>nr", glance_action("references"), desc = "Reference" },
  {
    "<leader>ns",
    function()
      require("meowvim.util.lsp").with_fallback("textDocument/documentSymbol", function()
        snacks.picker.lsp_symbols()
      end, function()
        snacks.picker.treesitter()
      end, "No document symbols from a language server; listing treesitter symbols instead")
    end,
    desc = "Go To Document Symbols",
  },
  {
    "<leader>nS",
    function()
      require("meowvim.util.lsp").with_fallback("workspace/symbol", function()
        snacks.picker.lsp_workspace_symbols()
      end, function()
        snacks.picker.grep()
      end, "No workspace symbols from a language server; grepping the project instead")
    end,
    desc = "Go To Workspace Symbols",
  },
  { "<leader>ni", glance_action("implementations"), desc = "Implementation" },
  { "<leader>nt", glance_action("type_definitions"), desc = "Type Definition" },
  {
    "<leader>nh",
    function()
      require("meow.yarn").open_tree("type_hierarchy", "subtypes")
    end,
    desc = "Type Hierarchy (Subtypes)",
  },
  {
    "<leader>nH",
    function()
      require("meow.yarn").open_tree("type_hierarchy", "supertypes")
    end,
    desc = "Type Hierarchy (Super)",
  },
  {
    "<leader>nc",
    function()
      require("meow.yarn").open_tree("call_hierarchy", "callers")
    end,
    desc = "Call Hierarchy (Callers)",
  },
  {
    "<leader>nC",
    function()
      require("meow.yarn").open_tree("call_hierarchy", "callees")
    end,
    desc = "Call Hierarchy (Callees)",
  },
  {
    "<leader>nl",
    function()
      require("meow.yarn").reopen_last()
    end,
    desc = "Reopen Last Hierarchy",
  },
  { "<leader>nW", group = "Workspace", icon = "󰙅" },
  { "<leader>nWa", vim.lsp.buf.add_workspace_folder, desc = "Add Workspace Folder" },
  { "<leader>nWR", vim.lsp.buf.remove_workspace_folder, desc = "Remove Workspace Folder" },
  { "<leader>nWL", vim.lsp.buf.list_workspace_folders, desc = "List Workspace Folders" },
}
