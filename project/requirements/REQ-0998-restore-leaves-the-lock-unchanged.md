---
id: REQ-0998
artifact: requirement
topic: repo
class: functional
status: approved
revised: 2026-11-29
elaborates: []
verification: behavioural
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0998

Starting the configuration on a machine with no plugins and restoring them MUST leave `lazy-lock.json` unchanged.

A lock that rewrites itself on every fresh install shows up as a diff nobody made, and it hides a real update.
