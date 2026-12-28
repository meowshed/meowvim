-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/rainbow-delimiters.lua
-- @brief: Rainbow bracket/delimiter colouring via treesitter.

return {
  "HiPhish/rainbow-delimiters.nvim",
  event = { "BufReadPost", "BufNewFile" },
  config = function()
    -- Only the Lua query is customised: `rainbow-blocks` also colours do/end
    -- and if/then blocks, not just delimiters. Strategy, highlight groups and
    -- priority are left at the plugin's defaults (the previous copies of them
    -- here were identical to what rainbow-delimiters ships).
    require("rainbow-delimiters.setup").setup({
      query = {
        lua = "rainbow-blocks",
      },
      -- The global strategy re-queries the whole buffer on every edit; skip
      -- special and large buffers so typing never stalls.
      condition = function(bufnr)
        if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].filetype == "bigfile" then
          return false
        end
        return vim.api.nvim_buf_line_count(bufnr) <= 2000
      end,
    })
  end,
}
