---
id: REQ-0595
artifact: requirement
topic: keymaps
class: non-functional
status: approved
revised: 2026-11-29
elaborates: []
verification: judgement
verifier: person
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0595

Each module under `lua/meowvim/keymaps/` MUST declare the mappings of one topic, the one its file name gives.

A reader who knows what a mapping does then knows which file declares it, and no file grows into a table nobody reads whole.
