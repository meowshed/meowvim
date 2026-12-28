-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: init.lua
-- @brief: Main Neovim configuration entry point and plugin setup.

vim.loader.enable()

-- Disable all providers — no plugins in this config require them
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- Add mise shims to PATH (replaces Mason for project-local tool versions).
-- Place shims right after any activated mise/installs entries so direct tool
-- binaries avoid shim overhead while shims still take precedence over /usr/bin.
local mise_shims = vim.fn.expand("~/.local/share/mise/shims")
local current_path = vim.env.PATH or ""
if vim.fn.isdirectory(mise_shims) == 1 and not current_path:find(mise_shims, 1, true) then
  local separator = vim.uv.os_uname().sysname:find("Windows") and ";" or ":"
  local entries = vim.split(current_path, separator, { plain = true, trimempty = true })
  local insert_at = 1
  for i, entry in ipairs(entries) do
    if entry:find("mise/installs", 1, true) then
      insert_at = i + 1
    end
  end
  table.insert(entries, insert_at, mise_shims)
  vim.env.PATH = table.concat(entries, separator)
end

-- Load meowvim configuration system
local config_ok, config = pcall(require, "meowvim.config")
if config_ok then
  config.init()
  config.apply_early_settings()
else
  vim.notify("Failed to load meowvim config: " .. tostring(config), vim.log.levels.ERROR, { title = "Meowvim" })
  -- Fallback to default leader
  vim.g.mapleader = " "
  vim.g.maplocalleader = "\\"
end

require("meowvim.options")
require("meowvim.util.toggles").setup()

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end

  -- lazy-lock.json pins lazy.nvim like any plugin, but `stable` is a different
  -- commit. Check out the locked one, so a fresh machine starts from the version
  -- the lock records and `Lazy restore` leaves that lock entry alone. A lock
  -- that is missing or unreadable keeps the `stable` clone.
  local lock_file = io.open(vim.fn.stdpath("config") .. "/lazy-lock.json", "r")
  if lock_file then
    local ok, lock = pcall(vim.json.decode, lock_file:read("*a"))
    lock_file:close()
    local entry = ok and type(lock) == "table" and lock["lazy.nvim"] or nil
    if type(entry) == "table" and type(entry.commit) == "string" then
      vim.fn.system({ "git", "-C", lazypath, "checkout", "--quiet", entry.commit })
    end
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },

  rocks = { enabled = false },

  checker = {
    enabled = config_ok and config.get("core.update_check", true) or false,
    notify = false,
    frequency = 86400,
  },
  change_detection = {
    enabled = false,
    notify = false,
  },
  performance = {
    cache = { enabled = true },
    reset_packpath = true,
    rtp = {
      -- Names of files in $VIMRUNTIME/plugin; an entry that matches no file does nothing.
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tutor",
        "zipPlugin",
      },
    },
  },
})

require("meowvim.util.hooks").setup()
require("meowvim.util.patches").setup()
require("meowvim.keymaps").setup()

-- Setup meowvim commands, file watcher, and auxiliary utilities off the startup path
if config_ok then
  require("meowvim.startup_tracker")

  vim.api.nvim_create_autocmd("User", {
    group = vim.api.nvim_create_augroup("meowvim-deferred-init", { clear = true }),
    pattern = "VeryLazy",
    once = true,
    callback = function()
      require("meowvim.commands").setup()
      config.setup_watcher()

      require("meowvim.colorscheme_switcher")
      require("meowvim.keymap_checker")
      require("meowvim.profiler")
      require("meowvim.day_night").setup()
      require("meowvim.day_night_presets").setup()
      require("meowvim.theme_manager").setup()
    end,
  })
end
