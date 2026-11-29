---
id: SPC-0090
artifact: spec
status: live
revised: 2026-11-29
states: [REQ-0800, REQ-0810, REQ-0820, REQ-0830, REQ-0840, REQ-0900, REQ-0910, REQ-0920, REQ-0930, REQ-0940, REQ-0950, REQ-0960, REQ-0850, REQ-0970, REQ-0980, REQ-0990, REQ-0860, REQ-0870, REQ-0985, REQ-0986, REQ-0987, REQ-0878, REQ-0880, REQ-0881, REQ-0882, REQ-0883, REQ-0884, REQ-0885, REQ-0886, REQ-0887, REQ-0888, REQ-0889, REQ-0890, REQ-0891, REQ-0892, REQ-0893, REQ-0988, REQ-0997, REQ-0999]
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# Maintenance scripts and CI

## Scope

This covers the test script and its self-test, the docs check, the update script, CI, the mise tasks, the lint settings, and the README and guides those checks keep honest.

## Boundary

- `bin/test-config.sh` tests the configuration at `$NVIM_CONFIG`, by default `~/.config/nvim`, and exits 1 when any test fails (from bin/test-config.sh:18, 289-295, high).
- `tests/config_schema_test.lua` runs as `nvim -l tests/config_schema_test.lua`, loads the schema and the defaults from the tree and exits 1 when any case fails (from tests/config_schema_test.lua, high).
- `bin/test-config-selftest.sh` sources the test script and breaks one condition per case against a scratch config home, and exits 1 when a check doesn't fail as it should; `mise run selftest` runs it, and `mise run test` runs it before the test script (from bin/test-config-selftest.sh; mise.toml, high).
- `bin/check-docs.lua` runs as `nvim --headless -c "luafile bin/check-docs.lua"` and exits 1 on the first run with a problem (from bin/check-docs.lua:7, 146-152, high).
- `bin/update-meowvim.sh` updates the plugins, and `--rollback [name]` lists or restores a restore point; `NVIM_BACKUP_DIR` defaults to `~/.local/share/nvim/backups`, and 10 restore points are kept (from bin/update-meowvim.sh:21-26, 56-73, high).
- CI runs on pushes and pull requests to `main`: a lint job on Ubuntu and macOS, and a test matrix of Ubuntu and macOS with stable and nightly Neovim (from .github/workflows/ci.yml, high).
- `mise.toml` pins the tools at exact versions and declares the tasks `format`, `fmt`, `lint`, `test`, `selftest` and `check`, which `.meowpaw/profile.toml` binds to the stages `format`, `lint` and `test` (from mise.toml; .meowpaw/profile.toml, high).

## Behaviour

It must do the following, as the requirements in force state:

- The documentation must name a `<leader>` mapping or a `:Command` only when the configuration defines it. (REQ-0800)
- `doc/meowvim.txt` must carry a `*:Name*` tag for every user command the configuration defines. (REQ-0810)
- The documentation must describe what the code does. (REQ-0820; broken now, BUG-0170, BUG-0180, BUG-0190, BUG-0200)
- The documentation must not use marketing language. (REQ-0830)
- The documentation must say where the mappings that aren't in `lua/meowvim/keymaps/` are declared. (REQ-0840)
- Every Lua file under `lua/` and `init.lua` must pass `stylua --check` with the settings in `.stylua.toml`. (REQ-0900)
- `luacheck lua/ init.lua` must report no warnings with the settings in `.luacheckrc`. (REQ-0910)
- Every Lua and shell file must open with the `SPDX-License-Identifier: MIT` line and the copyright line. (REQ-0920)
- `bin/test-config.sh` must pass on Ubuntu and macOS with both stable and nightly Neovim. (REQ-0930)
- The lint check must run on macOS as well as on Linux. (REQ-0940)
- The repository must keep user configuration files out of version control. (REQ-0950)
- The code must not carry comments that restate the code. (REQ-0960)
- Every user command's description must describe what the command does. (REQ-0850; broken now, BUG-0100)
- The test script must validate the user config file the configuration loads. (REQ-0970)
- When the user config fails validation, the test script must list the validation errors. (REQ-0980)
- The repository must keep `CLAUDE.md` and `.meowpaw/profile.toml` in version control. (REQ-0990)
- The documentation must write the project's name as "meowvim". (REQ-0860)
- The README must give installation commands a reader can paste as they stand. (REQ-0870)
- An update must be reversible to the plugin versions it replaced. (REQ-0985)
- The repository must not carry binary image files. (REQ-0986)
- Each plugin must be configured in exactly one spec file. (REQ-0987)
- The docs must name JetBrains Mono Nerd Font as the recommended font. (REQ-0878)
- The README must open with the project's name and what it is. (REQ-0880)
- The README must list the configuration's features. (REQ-0881)
- The README must state the prerequisites, including the minimum Neovim version. (REQ-0882)
- The README must tell a new user how to get started after installing. (REQ-0883)
- The README must explain how to customise the configuration. (REQ-0884)
- The README must tell a contributor how to contribute. (REQ-0885)
- The README must state the licence. (REQ-0886)
- The README must be written for a reader who has never used meowvim. (REQ-0887)
- Every code block in the README must name its language. (REQ-0888)
- The README must show badges for the licence and for the build status. (REQ-0889; broken now, BUG-0250)
- Every link in the README must resolve. (REQ-0890)
- A new reader must be able to tell what meowvim is within 30 seconds of opening the README. (REQ-0891)
- The installation instructions must work on a fresh system. (REQ-0892)
- The README must credit the plugins the configuration uses. (REQ-0893; broken now, BUG-0260)
- The formatter must parse the Lua dialect Neovim runs, LuaJIT. (REQ-0988)
- CI must run on the versions the repository pins: the tools in `mise.toml`, the plugin commits in `lazy-lock.json` and each action by commit. (REQ-0997)
- Each check in `bin/test-config.sh` must fail when the condition it names is broken. (REQ-0999)

What it does now:

- The test script checks, in order: a clean start, the config module, the schema unit tests, the user config the configuration loads (listing the validation errors), the plugins (each installed, none with a failed task, each startup plugin loaded), the language-server wiring, installed parsers, the health report, keymap conflicts (a missing result fails), the docs check and a Lua syntax pass (from bin/test-config.sh, high).
- The docs check reads eight documents and checks every `<leader>` mapping and `:Command` they name against the running configuration, then checks that every user command has a tag in `doc/meowvim.txt` (from bin/check-docs.lua:16-25, 92-143, high).
- The update script saves `lazy-lock.json` as a restore point, runs `Lazy! sync`, checks the health report for the cross marker and prunes old restore points (from bin/update-meowvim.sh:33-108, 120-162, high).
- CI's lint job installs stylua and Lua from `mise.toml` at a pinned mise version, builds luacheck 1.2.0 with luarocks, then runs `stylua --check lua/ init.lua`, a check that stylua parses a LuaJIT literal, and `luacheck lua/ init.lua`, on Ubuntu and macOS (from .github/workflows/ci.yml, high).
- CI's test job installs the tree-sitter CLI from `mise.toml`, ripgrep and fd, links the checkout to `~/.config/nvim`, writes a pinned user config, restores the plugins with `Lazy! restore`, fails when that changes `lazy-lock.json`, then runs the test script and the self-test; every action is pinned to a commit, the token is read-only and a newer push cancels an older run (from .github/workflows/ci.yml, high).

## Failure paths

- The docs check reads its documents by relative path, so it works only from the repository root (from bin/test-config.sh:205 and bin/check-docs.lua:17-27, medium).
- Whether `nvim --headless "+Lazy! sync" +qa` exits non-zero on a failed sync isn't established, so the update script's rollback-on-failure branch may never run (from bin/update-meowvim.sh:75-79, 145-149, low).
- CI doesn't format or lint `bin/check-docs.lua` (from .github/workflows/ci.yml, high).
- The self-test covers the start, user-config, plugin, LSP, keymap and schema checks only; the parser count, the health check, the docs check and the Lua syntax pass have no case (from bin/test-config-selftest.sh, high).
- In CI, `test_lsp_config` checks only that lspconfig supplies a command for lua_ls, gopls, pyright and bashls, because CI skips the language-server setup; elsewhere it also checks that each of them is enabled exactly when its binary is on PATH (from lua/plugins/nvim-lspconfig.lua, bin/test-config.sh, high).
