-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/shared.lua
-- @brief: Helpers the keymap sections share: lazy snacks access and the action builders.

-- failure to load from taking the whole mapping table down with it: only the
-- snacks mappings break, and they say why.
local snacks = setmetatable({}, {
  __index = function(_, key)
    local ok, mod = pcall(require, "snacks")
    if not ok then
      error("snacks.nvim is not available: " .. tostring(mod), 2)
    end
    return mod[key]
  end,
})

local toggles = require("meowvim.util.toggles")

local function safe_require(module)
  local ok, result = pcall(require, module)
  return ok and result or nil
end

local function open_scratch()
  local list = snacks.scratch.list()
  if #list > 0 then
    local latest = list[1]
    snacks.scratch({ name = latest.name, ft = latest.ft })
  else
    snacks.scratch()
  end
end

local function flash_action(action_name, multi_window)
  return function()
    local flash = safe_require("flash")
    if flash then
      if action_name == "jump" then
        flash.jump({
          search = { max_length = 2, multi_window = multi_window or false },
        })
      elseif action_name == "treesitter" then
        flash.treesitter()
      elseif action_name == "remote" then
        flash.remote()
      end
    end
  end
end

-- glance opens an empty window when no server answers the request, so check the
-- capability first and say which one is missing.
local GLANCE_METHODS = {
  definitions = { method = "textDocument/definition", what = "go to definition" },
  references = { method = "textDocument/references", what = "find references" },
  implementations = { method = "textDocument/implementation", what = "go to implementation" },
  type_definitions = { method = "textDocument/typeDefinition", what = "go to type definition" },
}

local function glance_action(action_type)
  return function()
    local glance = safe_require("glance")
    if not glance then
      return
    end

    local spec = GLANCE_METHODS[action_type]
    require("meowvim.util.lsp").require_capability(spec.method, function()
      glance.open(action_type)
    end, spec.what)
  end
end

local function gitsigns_action(action_name)
  return function()
    require("gitsigns")[action_name]()
  end
end

local function mr_action(fn_name)
  return function()
    local mr = safe_require("meow.review")
    if mr then
      mr[fn_name]()
    end
  end
end

-- Open the snacks gh diff picker for the PR of the current branch, falling
-- back to a prompt when the branch has no associated pull request.
local function gh_pr_diff()
  local api_ok, api = pcall(require, "snacks.gh.api")
  local pr = api_ok and api.current_pr() or nil
  if pr and pr.number then
    snacks.picker.gh_diff({ pr = pr.number })
    return
  end
  vim.ui.input({ prompt = "PR number: " }, function(number)
    local n = tonumber(number)
    if n then
      snacks.picker.gh_diff({ pr = n })
    end
  end)
end

-- Copy a file path or file:line reference to the system clipboard in the
-- format used by OpenCode / Claude (e.g. "@lua/plugins/copilot.lua:42").
-- Paths are relative to cwd so they stay short and portable.
local function copy_file_ref()
  local path = vim.fn.expand("%:.")
  if path == "" then
    vim.notify("No file in buffer", vim.log.levels.WARN)
    return
  end
  local ref = "@" .. path
  vim.fn.setreg("+", ref)
  vim.notify("Copied: " .. ref, vim.log.levels.INFO)
end

local function copy_line_ref()
  local path = vim.fn.expand("%:.")
  if path == "" then
    vim.notify("No file in buffer", vim.log.levels.WARN)
    return
  end
  local mode = vim.fn.mode()
  local ref
  if mode == "v" or mode == "V" or mode == "\22" then
    local s = vim.fn.line("v")
    local e = vim.fn.line(".")
    if s > e then
      s, e = e, s
    end
    ref = s == e and ("@" .. path .. ":" .. s) or ("@" .. path .. ":" .. s .. "-" .. e)
  else
    ref = "@" .. path .. ":" .. vim.fn.line(".")
  end
  vim.fn.setreg("+", ref)
  vim.notify("Copied: " .. ref, vim.log.levels.INFO)
end

return {
  snacks = snacks,
  toggles = toggles,
  safe_require = safe_require,
  open_scratch = open_scratch,
  flash_action = flash_action,
  glance_action = glance_action,
  gitsigns_action = gitsigns_action,
  mr_action = mr_action,
  gh_pr_diff = gh_pr_diff,
  copy_file_ref = copy_file_ref,
  copy_line_ref = copy_line_ref,
}
