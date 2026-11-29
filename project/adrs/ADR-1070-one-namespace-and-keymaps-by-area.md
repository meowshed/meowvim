---
id: ADR-1070
artifact: adr
status: approved
revised: 2026-11-29
addresses: [REQ-1300, REQ-0595]
supersedes: []
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# 1070. The code lives under one namespace and the keymaps split by area

## Decision

Every module the configuration owns lives under `lua/meowvim/`: `options.lua`, the utilities in `util/`, the config system in `config/`, and the mappings in `keymaps/`. `lua/plugins/` holds the plugin specs. `lua/meowvim/keymaps/init.lua` assembles the which-key table from one module per area (`prefixes`, `files`, `buffers`, `search`, `code`, `git`, `test_debug`, `ui` and `general`), keeps the icons in `icons.lua` and the action helpers in `shared.lua`, and `native.lua` holds the plain mappings. (from lua/meowvim/; the pull request that moved them, high)

Once this is accepted, the 256 which-key entries and the 169 global keymaps are the ones they were before the move, in the same order. Nothing changes for a user.

## Why

`lua/config/`, `lua/meowvim/` and `lua/utils/` held the same kind of code, and `keymaps.lua` ran to 1868 lines in one function. `lua/meowvim/health.lua` has to stay under `meowvim` for `:checkhealth meowvim`, so `meowvim` is the namespace the others join.

## Alternatives

| Option | Better at | Why it lost |
| --- | --- | --- |
| Do nothing | no churn in paths and citations | a reader still searches three namespaces and a 1868-line file |
| Keep `lua/config/` and `lua/utils/`, split only the keymaps | a smaller change | two namespaces stay that mean nothing different from `meowvim` |
| Split the keymaps by plugin, not by area | each file maps to one plugin | a mapping is found by its `<leader>` group, and one group often spans plugins |

## What it costs

Every path in the docs, the records and the comments changed, and a contributor's open branch that edits `keymaps.lua` will conflict. The shared helpers sit in `shared.lua`, one more hop for a reader.

## What would reverse it

- Neovim stops resolving `:checkhealth meowvim` through `lua/meowvim/health.lua`, which would free the namespace name.

## Consequences

SPC-0010, SPC-0040 and the guides name the new paths. REQ-0840 says where the mappings outside `lua/meowvim/keymaps/` are declared. Citations in the approved records that named `lua/config/keymaps.lua:LINE` now name the directory, because the lines no longer exist.

## How I will know it was realised

1. `ls lua` lists `meowvim` and `plugins` and nothing else, and a person reading each module under `lua/meowvim/keymaps/` finds only the topic its name gives, apart from `general.lua`, which collects the small groups.
2. A snapshot of the which-key entries and the global keymaps taken before and after the move is identical.

## What this does not settle

- Whether `lua/meowvim/` itself should split into subdirectories for themes and day/night.
- Whether `general.lua` should split further.
