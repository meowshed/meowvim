---
id: REQ-0701
artifact: requirement
topic: editing
class: functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0701

`y` MUST leave the cursor where Vim's own `y` leaves it.

Remapping `y` to keep the cursor in place changes a core key for every user, and Vim's behaviour is what most people expect.

(from ADR-0980, high)
