-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/nvim-treesitter.lua
-- @brief: Treesitter parser management and highlighting start-up.
--
-- nvim-treesitter was rewritten for Neovim 0.12+:
--   - lazy = false is required (plugin does not support lazy-loading)
--   - ensure_installed is gone; use require('nvim-treesitter').install({...})
--   - setup() only accepts install_dir, and its default (stdpath("data")/site)
--     is the one we want, so setup() isn't called: passing the same path again
--     only prepends a second copy of it to 'runtimepath'
--   - Parsers bundled with Neovim (lib/nvim/parser): c, lua, markdown,
--     markdown_inline, query, vim, vimdoc — do not reinstall them to avoid
--     ABI conflicts
--   - The `highlight` module is gone; `vim.treesitter.start()` is called from
--     the FileType autocmd below

return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ensure_parsers = {
      "bash",
      "c_sharp",
      "css",
      "diff",
      "dockerfile",
      "gdscript",
      "gitcommit",
      "go",
      "gomod",
      "gosum",
      "gowork",
      "graphql",
      "html",
      "javascript",
      "jsdoc",
      "json",
      "json5",
      "luadoc",
      "python",
      "regex",
      "rust",
      "scss",
      "sql",
      "toml",
      "tsx",
      "typescript",
      "yaml",
    }

    -- Check installed parsers directly (two fast dir scans) and only invoke
    -- nvim-treesitter.install() when something is missing. Keeping this in
    -- config() rather than VeryLazy ensures headless CI installs parsers too.
    local ts = require("nvim-treesitter")
    local installed = {}
    for _, lang in ipairs(ts.get_installed()) do
      installed[lang] = true
    end
    local missing = {}
    for _, lang in ipairs(ensure_parsers) do
      if not installed[lang] then
        table.insert(missing, lang)
      end
    end
    if #missing > 0 then
      ts.install(missing)
    end

    local MAX_TS_BYTES = 512 * 1024
    local MAX_TS_LINES = 10000

    -- The rewritten nvim-treesitter dropped the `highlight` module: starting
    -- the parser is now the config's job. Neovim only does it on its own for
    -- the handful of filetypes with bundled parsers (lua, markdown, help,
    -- query), so without this every other language falls back to regex syntax.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("meowvim-treesitter-start", { clear = true }),
      callback = function(args)
        local ft = vim.bo[args.buf].filetype
        if ft == "bigfile" then
          return
        end
        if vim.api.nvim_buf_line_count(args.buf) > MAX_TS_LINES then
          return
        end
        local name = vim.api.nvim_buf_get_name(args.buf)
        if name ~= "" then
          local stat = vim.uv.fs_stat(name)
          if stat and stat.size > MAX_TS_BYTES then
            return
          end
        end

        local lang = vim.treesitter.language.get_lang(ft)
        if not lang then
          return
        end
        -- Fails when the parser is not installed; that is expected and fine.
        pcall(vim.treesitter.start, args.buf, lang)
      end,
    })
  end,
}
