-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: tests/session_test.lua
-- @brief: Unit tests for when meowvim restores a saved session on startup.
--
-- Run from the repository root with: nvim -l tests/session_test.lua
--
-- The tests stub persistence, the config and the UI list, so they need neither
-- plugins nor a terminal. They exit 1 when any case fails.

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")

local failures = 0

local function check(name, ok)
  if ok then
    print("ok   " .. name)
  else
    failures = failures + 1
    print("FAIL " .. name)
  end
end

local saved = vim.fn.tempname()
vim.fn.writefile({ "" }, saved)
package.loaded["persistence"] = {
  current = function()
    return saved
  end,
}
package.loaded["meowvim.config"] = {
  detect_current_project = function()
    return nil
  end,
}
vim.api.nvim_list_uis = function()
  return { { stdout_tty = true, stdin_tty = true } }
end

-- vim.v.argv is read-only, so each case swaps vim.v for a table that shadows it.
local real_v = vim.v
local function started_with(argv)
  vim.v = setmetatable({ argv = argv }, { __index = real_v })
end

-- dofile, not require: Neovim's own loader would find the installed copy of the
-- module through 'runtimepath' before it looked in the tree under test.
local session = dofile(root .. "/lua/meowvim/util/session.lua")

started_with({ "nvim" })
check("a bare start restores the saved session", session.should_auto_restore())

-- Rex resumes nvim as `nvim -S <file>`, and the session it loads may leave an
-- unnamed buffer focused, so the buffer name alone can't tell the two apart.
started_with({ "nvim", "-S", "/tmp/rex.vim" })
check("a start with -S keeps the session it loaded", not session.should_auto_restore())

vim.v = real_v
vim.fn.delete(saved)
os.exit(failures == 0 and 0 or 1)
