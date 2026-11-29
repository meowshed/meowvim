---
id: REQ-0703
artifact: requirement
topic: editing
class: functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0703

Writing a buffer MUST NOT show a progress message for the write.

Neovim 0.12 reports `:write` as progress messages, which flash on every save and tell the writer nothing the file already shows.

(from ADR-1010, high)
