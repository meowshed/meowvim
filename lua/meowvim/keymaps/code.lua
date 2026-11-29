-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/meowvim/keymaps/code.lua
-- @brief: Which-key entries for code actions, diagnostics, symbols and Rust crates.

local shared = require("meowvim.keymaps.shared")
local snacks = shared.snacks

return {
  -- Code
  { "<leader>c", group = "Code", icon = "󰅩" },
  { "<leader>cc", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "v" } },
  -- <leader>cr is bound in inc-rename.lua (live preview rename via noice)
  {
    "<leader>cf",
    function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end,
    desc = "Format Buffer",
  },
  {
    "<leader>co",
    function()
      local ft = vim.bo.filetype
      if ft ~= "typescript" and ft ~= "typescriptreact" and ft ~= "javascript" and ft ~= "javascriptreact" then
        vim.notify("Organize Imports is available in TypeScript and JavaScript buffers", vim.log.levels.WARN)
        return
      end
      local ok = pcall(vim.cmd.LspOrganize)
      if not ok then
        vim.notify("LspOrganize command is unavailable (tsserver not attached)", vim.log.levels.WARN)
      end
    end,
    desc = "Organize Imports",
  },
  -- Diagnostics
  {
    "<leader>cd",
    function()
      snacks.picker.diagnostics()
    end,
    desc = "Project Diagnostics",
  },
  {
    "<leader>cD",
    function()
      snacks.picker.diagnostics({ buf = 0 })
    end,
    desc = "Buffer Diagnostics",
  },
  { "<leader>ch", vim.diagnostic.open_float, desc = "Line Diagnostics" },
  -- ]d/[d are Neovim 0.11+ built-in defaults; override here to ensure
  -- they stay in which-key's group display under <leader>c
  {
    "]d",
    function()
      vim.diagnostic.jump({ count = 1, float = true })
    end,
    desc = "Next Diagnostic",
    mode = "n",
  },
  {
    "[d",
    function()
      vim.diagnostic.jump({ count = -1, float = true })
    end,
    desc = "Previous Diagnostic",
    mode = "n",
  },
  { "]q", "<cmd>cnext<CR>", desc = "Next Quickfix Item", mode = "n" },
  { "[q", "<cmd>cprev<CR>", desc = "Previous Quickfix Item", mode = "n" },
  { "]l", "<cmd>lnext<CR>", desc = "Next Location List Item", mode = "n" },
  { "[l", "<cmd>lprev<CR>", desc = "Previous Location Item", mode = "n" },
  { "]b", "<cmd>bnext<CR>", desc = "Next Buffer", mode = "n" },
  { "[b", "<cmd>bprevious<CR>", desc = "Previous Buffer", mode = "n" },
  { "]t", "<cmd>tabnext<CR>", desc = "Next Tab", mode = "n" },
  { "[t", "<cmd>tabprevious<CR>", desc = "Previous Tab", mode = "n" },
  -- CodeLens & Symbols
  { "<leader>cq", "<cmd>copen<CR>", desc = "Quickfix List" },
  {
    "<leader>cR",
    function()
      snacks.rename()
    end,
    desc = "Rename File",
  },
  { "<leader>cl", vim.lsp.codelens.run, desc = "Run CodeLens" },
  {
    "<leader>cL",
    function()
      vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled({ bufnr = 0 }), { bufnr = 0 })
    end,
    desc = "Toggle CodeLens",
  },
  -- Rust Crates (moved from <leader>cR to avoid conflict with snacks rename)
  { "<leader>cC", group = "Rust Crates", icon = "" },
  {
    "<leader>cCt",
    function()
      require("crates").toggle()
    end,
    desc = "Toggle Crates",
  },
  {
    "<leader>cCr",
    function()
      require("crates").reload()
    end,
    desc = "Reload Crates",
  },
  {
    "<leader>cCu",
    function()
      require("crates").update_crate()
    end,
    desc = "Update Crate",
  },
  {
    "<leader>cCU",
    function()
      require("crates").update_all_crates()
    end,
    desc = "Update All Crates",
  },
  {
    "<leader>cCH",
    function()
      require("crates").open_homepage()
    end,
    desc = "Open Crate Homepage",
  },
  {
    "<leader>cCD",
    function()
      require("crates").open_documentation()
    end,
    desc = "Open Crate Documentation",
  },
}
