-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/prefixes.lua
-- @brief: Which-key group labels for the built-in operator prefixes.

return {
  -- Mark gc/gC as operator-prefixes so which-key doesn't flag gcc/gbc as overlaps
  { "gc", group = "Comment", icon = "󰆈", mode = { "n", "x" } },
  { "gC", group = "Comment (block)", icon = "󰆈", mode = { "n", "x" } },
  { "gs", group = "Surround", icon = "󰅩", mode = { "n", "x" } },

  -- Neovim 0.11 and 0.12 bind these themselves. They are listed so
  -- which-key shows them next to the <leader> equivalents rather than
  -- leaving them undiscoverable.
  { "gr", group = "LSP (built-in)", icon = "󰅩" },
}
