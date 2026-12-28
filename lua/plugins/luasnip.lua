-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/luasnip.lua
-- @brief: Snippet engine with expansion and template support.

return {
  "L3MON4D3/LuaSnip",
  version = "v2.*", -- Pin to stable 2.x releases, like the other pinned plugins
  -- Loaded on InsertEnter (and lazily via require("luasnip") from blink.cmp)
  -- so startup and normal-mode file browsing never pay for LuaSnip + snippets.
  event = "InsertEnter",
  -- The Makefile copies over deps/luasnip-jsregexp.so in place. If Neovim has
  -- already loaded it, the rewrite corrupts the mapped library and Neovim
  -- segfaults on exit, so remove it first and let the copy make a new file.
  build = "rm -f deps/luasnip-jsregexp.so && make install_jsregexp",
  dependencies = { "rafamadriz/friendly-snippets" },
  config = function()
    -- Both checks are off by default, so <Tab> would jump back into a snippet
    -- you left before its last tabstop, or into one whose text you deleted.
    require("luasnip").setup({
      region_check_events = "InsertEnter",
      delete_check_events = "TextChanged",
    })
    require("luasnip.loaders.from_vscode").lazy_load()
  end,
}
