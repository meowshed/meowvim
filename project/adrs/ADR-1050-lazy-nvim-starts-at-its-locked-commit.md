---
id: ADR-1050
artifact: adr
status: approved
revised: 2026-11-29
addresses: [REQ-0998]
supersedes: []
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# 1050. lazy.nvim starts at its locked commit

## Decision

When startup clones lazy.nvim, it then checks out the commit `lazy-lock.json` records for `lazy.nvim`. A lock that is missing or unreadable keeps the `stable` clone. CI runs `git diff --exit-code lazy-lock.json` after restoring the plugins. (from init.lua; .github/workflows/ci.yml, high)

Once this is accepted, `Lazy! restore` on a machine with no plugins leaves the lock unchanged. A lock whose `lazy.nvim` commit is gone from the repository still fails the checkout, and startup carries on with the `stable` clone.

## Why

The clone took the `stable` branch while the lock records a commit from `main`, so a fresh machine rewrote that lock entry on its first restore, and the lock showed a diff nobody made.

## Alternatives

| Option | Better at | Why it lost |
| --- | --- | --- |
| Do nothing | no code in `init.lua` | every fresh install changes the lock |
| Drop lazy.nvim from the lock | no bootstrap code | lazy.nvim writes its own entry back |
| Clone `main` and keep the lock | one branch name | `main` isn't what lazy.nvim recommends |

## What it costs

About ten lines in `init.lua`, and a lock that has to hold a commit lazy.nvim still has.

## What would reverse it

- lazy.nvim stops recording itself in the lock file.

## Consequences

SPC-0010 states the checkout. The CI cache key moves to `v2`, because the old caches hold lazy.nvim at `stable`.

## How I will know it was realised

1. In a scratch `XDG_DATA_HOME` with no plugins, `nvim --headless "+Lazy! restore" +qa` leaves `git diff lazy-lock.json` empty, and `git -C` on the lazy.nvim clone prints the locked commit.

## What this does not settle

- Whether the lock should follow `stable` or `main`.
