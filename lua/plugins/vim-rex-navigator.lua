-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/vim-rex-navigator.lua
-- @brief: Focus, move, resize and close across Neovim windows and Rex panes.
--
-- The keys match dotmeow's rex-config: Rex catches them, hands them to the
-- focused nvim, and nvim acts on its own windows first and on Rex panes at its
-- edge. All of them hold Cmd, which no shell or program reads. <C-h/j/k/l>
-- stay as the in-editor spelling of focus, because Rex never sees them.
--
-- Rex reports Shift with a letter either way, so the move keys are mapped in
-- both spellings.

local function maps()
  local keys = {}
  local function map(lhs, cmd, desc)
    table.insert(keys, { lhs, "<cmd>" .. cmd .. "<cr>", mode = { "n", "t" }, desc = desc })
  end
  for key, dir in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
    map("<M-D-" .. key .. ">", "RexFocus" .. dir, "Focus " .. dir:lower() .. " (nvim/Rex)")
    map("<S-M-D-" .. key .. ">", "RexMove" .. dir, "Move " .. dir:lower() .. " (nvim/Rex)")
    map("<M-D-" .. key:upper() .. ">", "RexMove" .. dir, "Move " .. dir:lower() .. " (nvim/Rex)")
    map("<C-D-" .. key .. ">", "RexResize" .. dir, "Resize " .. dir:lower() .. " (nvim/Rex)")
    table.insert(keys, {
      "<C-" .. key .. ">",
      "<cmd>RexFocus" .. dir .. "<cr>",
      desc = "Focus " .. dir:lower() .. " (nvim/Rex)",
    })
  end
  table.insert(keys, { "<D-w>", "<cmd>confirm quit<cr>", mode = { "n", "t" }, desc = "Close window (nvim/Rex)" })
  return keys
end

return {
  "pankrashin/vim-rex-navigator",
  main = "vim-rex-navigator",
  cmd = {
    "RexFocusLeft",
    "RexFocusDown",
    "RexFocusUp",
    "RexFocusRight",
    "RexMoveLeft",
    "RexMoveDown",
    "RexMoveUp",
    "RexMoveRight",
    "RexResizeLeft",
    "RexResizeDown",
    "RexResizeUp",
    "RexResizeRight",
  },
  -- The plugin's own maps are the arrows; meowvim's are h/j/k/l, set below.
  opts = { focus = false, move = false, resize = false, close = false },
  keys = maps(),
}
