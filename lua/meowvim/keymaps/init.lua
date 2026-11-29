-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/init.lua
-- @brief: Neovim key mapping configurations and shortcuts, one module per area.

local icons = require("meowvim.keymaps.icons")

local M = {}

local function is_single_leader(lhs)
  if type(lhs) ~= "string" then
    return false
  end

  if not lhs:find("^<leader>") then
    return false
  end

  local rest = lhs:gsub("^<leader>", "", 1)
  if rest == "" then
    return false
  end

  if rest:match("^<[^>]+>$") then
    return true
  end

  return rest:len() == 1
end

function M.setup()
  local wk_ok, wk = pcall(require, "which-key")
  if wk_ok then
    local mappings = {}
    for _, section in ipairs({
      require("meowvim.keymaps.prefixes"),
      require("meowvim.keymaps.files"),
      require("meowvim.keymaps.buffers"),
      require("meowvim.keymaps.search"),
      require("meowvim.keymaps.code"),
      require("meowvim.keymaps.git"),
      require("meowvim.keymaps.test_debug"),
      require("meowvim.keymaps.ui"),
      require("meowvim.keymaps.general"),
    }) do
      vim.list_extend(mappings, section)
    end

    local top_level_actions, other_mappings = {}, {}
    for _, mapping in ipairs(mappings) do
      local lhs = mapping[1]
      if mapping.desc and not mapping.group and lhs and is_single_leader(lhs) then
        table.insert(top_level_actions, mapping)
      else
        table.insert(other_mappings, mapping)
      end
    end

    local ordered_mappings = {}
    for _, mapping in ipairs(top_level_actions) do
      table.insert(ordered_mappings, mapping)
    end
    for _, mapping in ipairs(other_mappings) do
      table.insert(ordered_mappings, mapping)
    end

    for _, mapping in ipairs(ordered_mappings) do
      if mapping.desc and not mapping.icon then
        mapping.icon = icons.icon_for(mapping.desc)
      end
    end

    wk.add(ordered_mappings)
  end

  require("meowvim.keymaps.native").setup()
end

return M
