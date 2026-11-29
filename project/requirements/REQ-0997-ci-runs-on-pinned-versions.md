---
id: REQ-0997
artifact: requirement
topic: repo
class: non-functional
status: approved
revised: 2026-11-29
elaborates: []
verification: static
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# REQ-0997

CI MUST run on the versions the repository pins: the tools in `mise.toml`, the plugin commits in `lazy-lock.json` and each action by commit.

A run on a newer release than the one in the tree tests something nobody ships, and it can fail on a commit nobody touched.
