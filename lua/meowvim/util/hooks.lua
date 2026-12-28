-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/util/hooks.lua
-- @brief: Utility functions for managing Neovim hooks and events.

local M = {}

local MODE_MAP = {
  n = "N",
  no = "N",
  ni = "N",
  nt = "N",
  i = "I",
  ic = "I",
  ix = "I",
  v = "V",
  V = "V-L",
  ["\22"] = "V-B",
  c = "C",
  cv = "C",
  ce = "C",
  s = "S",
  S = "S",
  t = "T",
  r = "R",
  R = "R",
}

-- Detect multiplexer once: tmux ($TMUX), zellij ($ZELLIJ), or Rex ($REX_BLOCK / $REX_SERVER).
local IN_MULTIPLEXER = vim.env.TMUX ~= nil
  or vim.env.ZELLIJ ~= nil
  or vim.env.REX_BLOCK ~= nil
  or vim.env.REX_SERVER ~= nil

local USER_HOST = string.format(" -- %s@%s", vim.env.USER or "user", vim.uv.os_gethostname() or "host")
local last_buf = nil
local last_name = nil
local last_mode = nil
local last_modified = nil
local last_readonly = nil
local last_title = nil

local function update_title()
  local bufnr = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(bufnr)
  local mode = vim.api.nvim_get_mode().mode
  local is_modified = vim.bo[bufnr].modified
  local is_readonly = vim.bo[bufnr].readonly

  if
    bufnr == last_buf
    and name == last_name
    and mode == last_mode
    and is_modified == last_modified
    and is_readonly == last_readonly
  then
    return
  end

  last_buf = bufnr
  last_name = name
  last_mode = mode
  last_modified = is_modified
  last_readonly = is_readonly

  local mode_indicator = MODE_MAP[mode] or "?"
  local modified = is_modified and "+" or ""
  local readonly = is_readonly and "RO" or ""

  -- Short filename (without full path)
  local filename = name ~= "" and vim.fn.fnamemodify(name, ":t") or ""
  if filename == "" then
    filename = "[No Name]"
  end

  local title
  if IN_MULTIPLEXER then
    -- Short format for multiplexers: "filename+RO [N]"
    local status = modified .. readonly
    if status ~= "" then
      status = status .. " "
    end
    title = string.format("%s%s[%s]", filename, status, mode_indicator)
  else
    -- Full format for standalone terminals
    local status = (modified ~= "" and " [+]" or "") .. (readonly ~= "" and " [RO]" or "")
    title = string.format("meowvim | %s%s [%s]%s", filename, status, mode_indicator, USER_HOST)
  end

  if title ~= last_title then
    last_title = title
    vim.o.titlestring = title
  end
end

function M.setup()
  local augroup = vim.api.nvim_create_augroup("WindowTitleUpdater", { clear = true })
  vim.api.nvim_create_autocmd({
    "ModeChanged",
    "BufEnter",
    "FileChangedRO",
    "TextChanged",
    "BufWritePost",
  }, {
    group = augroup,
    pattern = "*",
    callback = update_title,
  })
end

return M
