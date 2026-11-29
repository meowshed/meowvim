-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/git.lua
-- @brief: Which-key entries for Git, hunks, diffs, conflicts and GitHub.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks
local gitsigns_action = shared.gitsigns_action
local gh_pr_diff = shared.gh_pr_diff

return {
  -- Git
  { "<leader>g", group = "Git", icon = "󰊢" },
  {
    "<leader>gg",
    function()
      snacks.lazygit()
    end,
    desc = "LazyGit",
  },
  {
    "<leader>gf",
    function()
      -- Terminals, help, Neogit and oil:// buffers have no file on disk,
      -- so fall back to the working directory for those.
      local name = vim.api.nvim_buf_get_name(0)
      local is_file = vim.bo.buftype == "" and name ~= "" and not name:match("^%a[%w+.-]*://")
      local dir = is_file and vim.fs.dirname(name) or vim.fn.getcwd()
      -- get_root falls back to $GIT_WORK_TREE and returns nil without it.
      local root = snacks.git.get_root(dir)
      if not root then
        vim.notify("Not inside a git repository: " .. dir, vim.log.levels.WARN, { title = "LazyGit" })
        return
      end
      snacks.lazygit({ cwd = root })
    end,
    desc = "LazyGit Current File",
  },
  { "<leader>gn", "<cmd>Neogit<CR>", desc = "Neogit Status" },
  { "<leader>gC", "<cmd>Neogit commit<CR>", desc = "Commit" },
  { "<leader>gp", "<cmd>Neogit pull<CR>", desc = "Pull" },
  { "<leader>gP", "<cmd>Neogit push<CR>", desc = "Push" },
  {
    "<leader>gb",
    function()
      snacks.git.blame_line()
    end,
    desc = "Blame Line",
  },
  {
    "<leader>gB",
    function()
      snacks.gitbrowse()
    end,
    desc = "Browse Remote",
  },
  {
    "<leader>gw",
    function()
      snacks.picker.git_branches()
    end,
    desc = "Branches",
  },
  {
    "<leader>gs",
    function()
      snacks.picker.git_status({ layout = { fullscreen = true } })
    end,
    desc = "Browse Git Status",
  },
  -- Hunks
  { "<leader>gH", group = "Hunks", icon = "󰊢" },
  { "<leader>gHs", gitsigns_action("stage_hunk"), desc = "Stage Hunk" },
  { "<leader>gHr", gitsigns_action("reset_hunk"), desc = "Reset Hunk" },
  { "<leader>gHS", gitsigns_action("stage_buffer"), desc = "Stage Buffer" },
  { "<leader>gHR", gitsigns_action("reset_buffer"), desc = "Reset Buffer" },
  { "<leader>gHv", gitsigns_action("preview_hunk"), desc = "Preview Hunk" },
  { "<leader>gHi", gitsigns_action("preview_hunk_inline"), desc = "Preview Hunk Inline" },
  { "<leader>gHd", gitsigns_action("diffthis"), desc = "Diff Buffer" },
  {
    "]h",
    function()
      require("gitsigns").nav_hunk("next")
    end,
    desc = "Next Hunk",
  },
  {
    "[h",
    function()
      require("gitsigns").nav_hunk("prev")
    end,
    desc = "Previous Hunk",
  },
  -- Git Diff (snacks picker — fullscreen hunk list + diff preview)
  { "<leader>gD", group = "Diff", icon = "󰩫" },
  {
    "<leader>gDd",
    function()
      snacks.picker.git_diff({ layout = { fullscreen = true } })
    end,
    desc = "Diff Working Tree",
  },
  {
    "<leader>gDs",
    function()
      snacks.picker.git_diff({ staged = true, layout = { fullscreen = true } })
    end,
    desc = "Diff Staged",
  },
  {
    "<leader>gDb",
    function()
      vim.ui.input({ prompt = "Base branch/commit: " }, function(base)
        if base and base ~= "" then
          snacks.picker.git_diff({ base = base, layout = { fullscreen = true } })
        end
      end)
    end,
    desc = "Diff vs Branch",
  },
  {
    "<leader>gDh",
    function()
      snacks.picker.git_log({ current_file = true, follow = true, layout = { fullscreen = true } })
    end,
    desc = "Show File History",
  },
  {
    "<leader>gDH",
    function()
      snacks.picker.git_log({ layout = { fullscreen = true } })
    end,
    desc = "View Git Log",
  },
  -- Git links
  -- :GitLink handles the range itself (visual mode prefixes '<,'> via `:`)
  -- and the bang selects the browser action instead of the clipboard.
  { "<leader>gy", ":GitLink<CR>", desc = "Copy Git Link", mode = { "n", "v" }, silent = true },
  { "<leader>gY", ":GitLink!<CR>", desc = "Open Git Link in Browser", mode = { "n", "v" }, silent = true },

  -- Conflicts
  { "<leader>gx", group = "Conflicts", icon = "󰦻" },
  { "<leader>gxo", ":GitConflictChooseOurs<CR>", desc = "Choose Ours" },
  { "<leader>gxt", ":GitConflictChooseTheirs<CR>", desc = "Choose Theirs" },
  { "<leader>gxb", ":GitConflictChooseBoth<CR>", desc = "Choose Both" },
  { "<leader>gxn", ":GitConflictChooseNone<CR>", desc = "Choose None" },
  { "<leader>gxl", ":GitConflictListQf<CR>", desc = "List Conflicts" },
  {
    "]x",
    ":GitConflictNextConflict<CR>",
    desc = "Next Conflict",
  },
  {
    "[x",
    ":GitConflictPrevConflict<CR>",
    desc = "Previous Conflict",
  },
  -- GitHub (snacks.gh; requires the `gh` CLI)
  { "<leader>gh", group = "GitHub", icon = "" },
  {
    "<leader>ghp",
    function()
      snacks.picker.gh_pr()
    end,
    desc = "Pull Requests",
  },
  {
    "<leader>ghi",
    function()
      snacks.picker.gh_issue()
    end,
    desc = "Issues",
  },
  {
    "<leader>gha",
    function()
      snacks.picker.gh_actions()
    end,
    desc = "Current PR Actions",
  },
  { "<leader>ghd", gh_pr_diff, desc = "Pull Request Diff" },
}
