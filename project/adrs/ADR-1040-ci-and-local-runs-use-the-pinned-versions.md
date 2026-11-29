---
id: ADR-1040
artifact: adr
status: approved
revised: 2026-11-29
addresses: [REQ-0997]
supersedes: []
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# 1040. CI and local runs use the pinned versions

## Decision

`mise.toml` pins every tool to an exact version, and CI installs stylua, Lua and the tree-sitter CLI from it with `jdx/mise-action`, at a pinned mise version. CI restores the plugins from `lazy-lock.json` with `Lazy! restore` and pins every action to a commit. `mise run format`, `lint`, `test` and `check` run the commands CI runs. luacheck still comes from luarocks (ADR-0240), at an exact version in CI. (from mise.toml; .github/workflows/ci.yml; pull requests #86 and #87, high)

Once this is accepted, a local run and a CI run test the same tool and plugin versions. luacheck is still unpinned on a contributor's machine.

## Why

`latest` resolves when `mise install` runs, so a new stylua release can fail `stylua --check` on a commit nobody touched. `Lazy! sync` moved every plugin to its newest commit, so CI tested versions nobody ships. A tag can be moved after review, a commit can't.

## Alternatives

| Option | Better at | Why it lost |
| --- | --- | --- |
| Keep `latest` and `releases/latest` downloads | no version to raise by hand | a release changes the result without a commit |
| Commit `mise.lock` | pins the checksum per platform too | it holds an entry per platform, and the repository runs on macOS and Linux |
| Run the mise tasks in CI | one command source | `mise run` may install every tool in `mise.toml`, opencode included, which needs node; I didn't test whether it does |

## What it costs

Raising a version is a commit of its own, and so is raising a pinned action. A new Linux runner needs the readline headers for the Lua build.

## What would reverse it

- Evidence that `mise run` installs only the tools a task names, which would let CI run the tasks.

## Consequences

`ci.yml` carries a version for mise and a commit for each action. `lazy-lock.json` is the one source of plugin versions for CI and for rollback (ADR-0130).

## How I will know it was realised

1. `mise.toml` holds no `latest`, `ci.yml` holds no `@v` action tag and no `releases/latest` URL, and the plugin step runs `Lazy! restore`.

## What this does not settle

- Which luacheck version a contributor installs by hand.
- How often the pinned versions are raised.
