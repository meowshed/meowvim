---
id: REQ-1300
artifact: requirement
topic: structure
class: non-functional
status: approved
revised: 2026-11-29
elaborates: []
verification: static
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-1300

The Lua modules the configuration owns MUST live under `lua/meowvim/` or `lua/plugins/`.

`:checkhealth meowvim` loads `lua/meowvim/health.lua`, so that namespace can't move. A second and a third top-level namespace leave a reader guessing where a module is.
