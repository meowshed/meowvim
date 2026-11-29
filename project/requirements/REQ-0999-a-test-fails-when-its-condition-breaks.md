---
id: REQ-0999
artifact: requirement
topic: repo
class: non-functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0999

Each check in `bin/test-config.sh` MUST fail when the condition it names is broken.

A check that passes whatever the configuration does reports green over a fault, which is worse than no check.
