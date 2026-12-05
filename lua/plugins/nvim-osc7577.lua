-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/nvim-osc7577.lua
-- @brief: Lets Rex reopen nvim with its windows, tabs and buffers after a
--         restart, through the OSC 7577 Program Resume protocol.
--
-- It loads at startup, because it reports to Rex and saves the session from
-- the first moment. Outside Rex OSC7577_TOKEN is unset and it does nothing.

return {
  "jeffrom/nvim-osc7577",
  lazy = false,
}
