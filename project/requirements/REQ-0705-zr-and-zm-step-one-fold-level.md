---
id: REQ-0705
artifact: requirement
topic: editing
class: functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0705

`zr` and `zm` MUST open and close one fold level per press while ufo manages the folds.

ufo keeps `foldlevel` at 99, so the built-in `zr` and `zm` change a number nothing reads and a press would do nothing.

(from ADR-1020, high)
