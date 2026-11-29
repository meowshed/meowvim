-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/native.lua
-- @brief: Plain Neovim mappings that which-key doesn't need to list.

local M = {}

function M.setup()
  vim.keymap.set("i", "jj", "<Esc>", { desc = "Exit Insert Mode" })
  vim.keymap.set("i", "оо", "<Esc>", { desc = "Exit Insert Mode" })

  -- q<leader> means q was pressed by mistake: start no recording and run <leader> as usual.
  -- Any other register records as Vim does, and q during a recording stops it.
  -- An expr mapping, so the q that stops a recording is Vim's own q: Vim then strips it, and
  -- the keys of the last command, from the register exactly as it does without this mapping.
  vim.keymap.set("n", "q", function()
    if vim.fn.reg_recording() ~= "" then
      return "q"
    end
    local ok, char = pcall(vim.fn.getcharstr)
    if not ok or char == "\27" then
      return ""
    end
    if char == vim.g.mapleader then
      -- The returned keys are not remapped, so <leader> goes through feedkeys to reach
      -- which-key's trigger; "i" puts it ahead of anything typed after it.
      vim.api.nvim_feedkeys(char, "imt", false)
      return ""
    end
    return "q" .. char
  end, { expr = true, desc = "Record Macro" })

  -- Normal-mode Tab: cycle buffers.
  vim.keymap.set("n", "<Tab>", ":bnext<CR>", { desc = "Next Buffer", silent = true })
  vim.keymap.set("n", "<S-Tab>", ":bprevious<CR>", { desc = "Previous Buffer", silent = true })

  -- Fold operations (vim-like, direct mappings)
  vim.keymap.set("n", "zp", function()
    local ok, ufo = pcall(require, "ufo")
    if ok then
      ufo.peekFoldedLinesUnderCursor()
    end
  end, { desc = "Peek Fold" })

  -- nvim-ufo keeps its own fold state; the built-in zR/zM do not update it.
  vim.keymap.set("n", "zR", function()
    local ok, ufo = pcall(require, "ufo")
    if ok then
      vim.b.meowvim_fold_level = nil
      ufo.openAllFolds()
    else
      vim.cmd("normal! zR")
    end
  end, { desc = "Open All Folds" })

  vim.keymap.set("n", "zM", function()
    local ok, ufo = pcall(require, "ufo")
    if ok then
      vim.b.meowvim_fold_level = 0
      ufo.closeAllFolds()
    else
      vim.cmd("normal! zM")
    end
  end, { desc = "Close All Folds" })

  -- ufo keeps foldlevel at 99, so native zr and zm change a number nothing
  -- reads. These keep a per-buffer level instead and apply it with
  -- closeFoldsWith(level), which leaves the first `level` levels open: each
  -- press opens or closes one level, as the built-ins do.
  local function step_fold_level(delta, native)
    local ok, ufo = pcall(require, "ufo")
    if not ok then
      vim.cmd("normal! " .. vim.v.count1 .. native)
      return
    end
    local depth = 0
    for lnum = 1, vim.api.nvim_buf_line_count(0) do
      depth = math.max(depth, vim.fn.foldlevel(lnum))
    end
    local level = math.min(vim.b.meowvim_fold_level or depth, depth)
    level = math.max(0, math.min(depth, level + delta * vim.v.count1))
    vim.b.meowvim_fold_level = level
    ufo.closeFoldsWith(level)
  end

  vim.keymap.set("n", "zr", function()
    step_fold_level(1, "zr")
  end, { desc = "Open One Fold Level" })

  vim.keymap.set("n", "zm", function()
    step_fold_level(-1, "zm")
  end, { desc = "Close One Fold Level" })
end

return M
