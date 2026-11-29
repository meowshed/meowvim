---
id: REQ-0707
artifact: requirement
topic: editing
class: functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0707

Auto-save MUST write only the buffer being edited.

Writing every modified buffer also writes buffers the user chose to leave unsaved, commit messages among them.

(from ADR-1030, high)
