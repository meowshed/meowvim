---
id: SPC-0040
artifact: spec
status: live
revised: 2026-12-05
states: [REQ-0500, REQ-0510, REQ-0520, REQ-0530, REQ-0540, REQ-0550, REQ-0560, REQ-0580, REQ-0590, REQ-0591, REQ-0592, REQ-0593, REQ-0595]
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# Keymaps, which-key and the conflict checker

## Scope

This covers the mapping table, the which-key groups, the mappings plugins declare themselves, and the conflict checker. What each mapping does belongs to the part that owns the feature.

## Boundary

- `lua/meowvim/keymaps/` declares most mappings in one which-key table that `init.lua` assembles from one module per area, `prefixes`, `files`, `buffers`, `search`, `code`, `git`, `test_debug`, `ui` and `general`, grouped under `<leader>` as Files, Buffers, Windows, Swap, Search, Jump, Navigate, Code, Git, Tests, Review, Execute, Debug, Options, History, Yank, Notes, Help and Quit (from lua/meowvim/keymaps/init.lua, high).
- Plugins declare their own keys in their spec: yanky's `p` and `P` family, the treesitter textobjects, window and Rex pane navigation on `<C-h/j/k/l>` and `<M-D-h/j/k/l>`, `<leader>cr` for inc-rename, `<leader>cs` for silicon, the blink insert-mode keys and mini.surround's `gs` keys (from lua/plugins/yanky.lua:23-42, lua/plugins/nvim-treesitter-textobjects.lua:31-80, lua/plugins/vim-rex-navigator.lua:15-34, lua/plugins/inc-rename.lua:12-21, lua/plugins/silicon.lua:11-13, lua/plugins/blink-cmp.lua:43-101 and lua/plugins/mini-surround.lua:12-22, high).
- Insert-mode `jj` and the Cyrillic `оо` leave insert mode, and `native.lua` holds the other plain mappings: the `q` recording guard, `<Tab>` buffer cycling and the fold keys (from lua/meowvim/keymaps/native.lua, high).
- Commands: `:KeymapConflicts` and `:KeymapList [mode]` (from lua/meowvim/keymap_checker.lua:173-186, high).

## Behaviour

It must do the following, as the requirements in force state:

- Each module under `lua/meowvim/keymaps/` must declare the mappings of one topic, the one its file name gives. (REQ-0595)
- The configuration must make the leader key the main entry point for its functions. (REQ-0500)
- The LSP navigation mappings must not open an empty window when no language server answers. (REQ-0510)
- `<leader>ns` must list treesitter symbols when no language server provides document symbols. (REQ-0520)
- `<leader>nS` must grep the project when no language server provides workspace symbols. (REQ-0530)
- A navigation mapping without a fallback must name the LSP request that no server answered. (REQ-0540)
- `<CR>` in the completion menu must insert a newline and never accept an item. (REQ-0550)
- The completion popup must not swallow the key that accepts a Copilot suggestion. (REQ-0560)
- Every mapping must run a command or function that exists. (REQ-0580; broken now, BUG-0020)
- Leaving insert mode must work while a Cyrillic keyboard layout is active. (REQ-0590)
- The configuration must let the user jump to any visible match by typing its label. (REQ-0591)
- One key must toggle a terminal from both normal mode and terminal mode. (REQ-0592)
- The completion menu must be navigable without the arrow keys. (REQ-0593)

What it does now:

- A mapping without an icon takes one from an exact-description table, then from substring patterns (from lua/meowvim/keymaps/icons.lua, high).
- snacks.nvim is resolved when a mapping first uses it, so a failure breaks only the snacks mappings (from lua/meowvim/keymaps/shared.lua, high).
- The LSP navigation mappings check the capability first and warn "No language server in this buffer provides <what>" (from lua/meowvim/keymaps/ and lua/meowvim/util/lsp.lua:50-61, high).
- `<leader>ns` falls back to treesitter symbols, and `<leader>nS` to a project grep, each with a WARN saying so (from lua/meowvim/keymaps/, high).
- `<leader>co` works only in TypeScript and JavaScript buffers and warns elsewhere (from lua/meowvim/keymaps/, high).
- Each `<leader>o` toggle flips its option, records it, and notifies ON or OFF (from lua/meowvim/keymaps/, high).
- The conflict checker reports, per mode, every left-hand side that appears twice among the global and current-buffer mappings, which in practice means a buffer-local mapping shadowing a global one (from lua/meowvim/keymap_checker.lua:10-50, medium).

## Failure paths

- When which-key can't be loaded, none of its mappings are registered and nothing is reported (from lua/meowvim/keymaps/, high).
- `<leader>br` runs `:BufRename`, which nothing in the repository defines (from lua/meowvim/keymaps/, medium).
- The gitsigns, neotest, dap, crates, persistence, meow.yarn, textobjects-swap and conform mappings load their plugin without a guard, so a missing plugin raises a Lua error (from lua/meowvim/keymaps/, high).
- The flash, glance, meow.review, hbac, spectre, overseer, indentscope and ufo mappings are guarded and do nothing when their plugin is missing (from lua/meowvim/keymaps/, high).
