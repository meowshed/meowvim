-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: lua/plugins/nvim-lint.lua
-- @brief: Asynchronous linting engine with multiple linter support.

-- Linters are declared in full and filtered when linting actually runs, not at
-- startup: some nvim-lint names differ from the binary they invoke
-- (`golangcilint` runs `golangci-lint`), and with project-local mise
-- toolchains a startup snapshot goes stale as soon as the working directory
-- changes.
local linters_by_ft = {
  lua = { "luacheck" },
  python = { "ruff" },
  javascript = { "eslint_d" },
  typescript = { "eslint_d" },
  javascriptreact = { "eslint_d" },
  typescriptreact = { "eslint_d" },
  go = { "golangcilint" },
  markdown = { "markdownlint" },
  yaml = { "yamllint" },
  json = { "jsonlint" },
  sql = { "sqlfluff" },
  plpgsql = { "sqlfluff" },
  dockerfile = { "hadolint" },
  vim = { "vint" },
  gdscript = { "gdlint" },
}

return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local toggles = require("meowvim.util.toggles")
    local lint = require("lint")

    local config_ok, config = pcall(require, "meowvim.config")
    local auto_lint = true
    if config_ok then
      auto_lint = config.get("linting.auto_lint", true)
      -- `linting.linters` in the user config replaces the entry for a filetype.
      local user_linters = config.get("linting.linters", nil)
      if type(user_linters) == "table" and not vim.tbl_isempty(user_linters) then
        linters_by_ft = vim.tbl_extend("force", linters_by_ft, user_linters)
      end
    end

    lint.linters_by_ft = linters_by_ft

    -- Only the deltas from nvim-lint's own definitions. Overriding `args`
    -- replaces them wholesale, which is why golangcilint (version-dependent
    -- flags) is deliberately left alone. nvim-lint takes `args` as a list and
    -- fails on a function, so the user's config file is looked up once here.
    local markdownlint_args = { "--stdin" }
    local markdownlint_config = vim.fn.expand("~/.markdownlint.json")
    if vim.fn.filereadable(markdownlint_config) == 1 then
      vim.list_extend(markdownlint_args, { "--config", markdownlint_config })
    end
    lint.linters.markdownlint = vim.tbl_deep_extend("force", lint.linters.markdownlint, {
      args = markdownlint_args,
    })

    lint.linters.sqlfluff = vim.tbl_deep_extend("force", lint.linters.sqlfluff, {
      args = { "lint", "--format=json", "--dialect", "postgres", "-" },
    })

    -- A linter is runnable only when its resolved command exists. `cmd` can be
    -- a function (eslint_d looks for a project-local binary), so resolve it
    -- every time rather than caching the answer.
    local function is_runnable(name)
      local ok, linter = pcall(function()
        local definition = lint.linters[name]
        -- Some linters are defined as a function that builds the table, the
        -- way try_lint resolves them.
        if type(definition) == "function" then
          definition = definition()
        end
        return definition
      end)
      if not ok or type(linter) ~= "table" then
        return false
      end

      local cmd = linter.cmd
      if type(cmd) == "function" then
        local resolved_ok, resolved = pcall(cmd)
        cmd = resolved_ok and resolved or nil
      end

      return type(cmd) == "string" and vim.fn.executable(cmd) == 1
    end

    -- A compound filetype such as `yaml.docker-compose` has no entry of its
    -- own, so fall back to the linters of each part, as try_lint does when it
    -- gets no names.
    local function linters_for(ft)
      if lint.linters_by_ft[ft] then
        return lint.linters_by_ft[ft]
      end
      local names, seen = {}, {}
      for _, part in ipairs(vim.split(ft, ".", { plain = true })) do
        for _, name in ipairs(lint.linters_by_ft[part] or {}) do
          if not seen[name] then
            seen[name] = true
            table.insert(names, name)
          end
        end
      end
      return names
    end

    local MAX_LINT_LINES = 3000
    local LINT_DEBOUNCE_MS = 300
    local lint_timers = {}

    local function lint_buffer()
      if vim.g.lint_enabled == false then
        return
      end
      if vim.bo.buftype ~= "" or vim.bo.filetype == "" or vim.bo.filetype == "bigfile" then
        return
      end
      if vim.api.nvim_buf_line_count(0) > MAX_LINT_LINES then
        return
      end

      local runnable = vim.tbl_filter(is_runnable, linters_for(vim.bo.filetype))
      if #runnable > 0 then
        lint.try_lint(runnable)
      end
    end

    local function cancel_lint_timer(bufnr)
      local timer = lint_timers[bufnr]
      if timer then
        if not timer:is_closing() then
          timer:stop()
          timer:close()
        end
        lint_timers[bufnr] = nil
      end
    end

    if auto_lint then
      local group = vim.api.nvim_create_augroup("lint", { clear = true })

      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
        group = group,
        callback = function(args)
          local bufnr = args.buf
          cancel_lint_timer(bufnr)

          local timer = vim.uv.new_timer()
          if not timer then
            return
          end
          lint_timers[bufnr] = timer
          timer:start(
            LINT_DEBOUNCE_MS,
            0,
            vim.schedule_wrap(function()
              if lint_timers[bufnr] ~= timer then
                return
              end
              cancel_lint_timer(bufnr)
              if vim.api.nvim_buf_is_valid(bufnr) then
                vim.api.nvim_buf_call(bufnr, lint_buffer)
              end
            end)
          )
        end,
      })

      vim.api.nvim_create_autocmd("BufWipeout", {
        group = group,
        callback = function(args)
          cancel_lint_timer(args.buf)
        end,
      })
    end

    toggles.ensure("lint_enabled")

    vim.api.nvim_create_user_command("LintInfo", function()
      local ft = vim.bo.filetype
      local names = linters_for(ft)
      if #names == 0 then
        vim.notify("No linters configured for filetype: " .. ft, vim.log.levels.INFO)
        return
      end

      local lines = { "Linters for " .. ft .. ":" }
      for _, name in ipairs(names) do
        table.insert(lines, string.format("  %s %s", is_runnable(name) and "✓" or "✗", name))
      end
      vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO)
    end, { desc = "Show Linters for Current Filetype" })

    vim.api.nvim_create_user_command("LintToggle", function()
      vim.g.lint_enabled = not vim.g.lint_enabled
      toggles.update("lint_enabled")
      vim.notify("Linting " .. (vim.g.lint_enabled and "enabled" or "disabled"), vim.log.levels.INFO)
    end, { desc = "Toggle Linting" })
  end,
}
