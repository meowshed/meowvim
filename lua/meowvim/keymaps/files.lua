-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/files.lua
-- @brief: Which-key entries for the <leader>f file group.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks

return {
  -- Files
  { "<leader>f", group = "Files", icon = "󰈞" },
  {
    "<leader>ff",
    function()
      snacks.picker.smart()
    end,
    desc = "Find File",
  },
  {
    "<leader>fF",
    function()
      snacks.picker.files()
    end,
    desc = "Browse Files",
  },
  {
    "<leader>fg",
    function()
      snacks.picker.git_files()
    end,
    desc = "Find Git File",
  },
  {
    "<leader>fr",
    function()
      snacks.picker.recent()
    end,
    desc = "Show Recent Files",
  },
  {
    "<leader>fn",
    function()
      vim.ui.input({ prompt = "File name: ", completion = "file" }, function(filepath)
        if not filepath or filepath == "" then
          return
        end

        local stat = vim.uv.fs_stat(filepath)
        if not stat then
          local dir = vim.fn.fnamemodify(filepath, ":h")

          if dir ~= "." and dir ~= "" then
            vim.fn.mkdir(dir, "p")
          end

          vim.cmd.edit(filepath)
        else
          vim.cmd.edit(filepath)
        end
      end)
    end,
    desc = "Create File",
  },
  {
    "<leader>fe",
    function()
      snacks.explorer()
    end,
    desc = "Toggle File Explorer",
  },
  {
    "<leader>fp",
    function()
      snacks.picker.projects()
    end,
    desc = "Switch Project",
  },
  { "<leader>fs", ":w<CR>", desc = "Save File" },
  { "<leader>fS", ":wa<CR>", desc = "Save All Files" },
}
