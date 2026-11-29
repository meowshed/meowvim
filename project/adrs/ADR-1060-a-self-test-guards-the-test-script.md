---
id: ADR-1060
artifact: adr
status: approved
revised: 2026-11-29
addresses: [REQ-0999, REQ-0970, REQ-0980]
supersedes: []
---

<!-- Written to the writing standard meow-prose ships: lead with the answer, give each rule its reason in the same sentence, and show the failing case. -->

# 1060. A self-test guards the test script

## Decision

`bin/test-config-selftest.sh` sources `bin/test-config.sh` and runs its checks against a scratch config home with an empty `HOME`. Each case breaks one condition and expects the check to fail with the named message: an invalid user config, a plugin missing from disk, a startup plugin that didn't load, a failed lazy.nvim task, a language server enabled without its binary or installed but not enabled, a startup that prints an error code or exits non-zero, a keymap check that prints no result, and the schema unit tests on a schema whose bound has moved. It runs in CI and as `mise run selftest`, and `mise run test` runs it first. (from bin/test-config-selftest.sh; pull requests #88 and #89, high)

Once this is accepted, a check that stops being able to fail fails the self-test. The self-test doesn't cover the parser count, the health check, the docs check or the Lua syntax pass.

## Why

The plugin check passed whenever lazy.nvim printed a count, and the keymap check passed when it printed nothing. The user-config check skipped a config under `XDG_CONFIG_HOME` and printed a table address in place of the errors. Each looked green over a fault.

## Alternatives

| Option | Better at | Why it lost |
| --- | --- | --- |
| Do nothing | no second script | a check that can't fail stays unnoticed |
| Unit tests in plenary | a standard runner | the checks are shell around Neovim, and a Lua test wouldn't run them |
| Review the checks by hand | no code | nothing shows a check that can't fail |

## What it costs

A second script to keep in step with the first, and a few seconds more in each CI test job.

## What would reverse it

- The checks move out of shell into Lua, where a Lua test covers them directly.

## Consequences

`bin/test-config.sh` runs its tests only when executed, so sourcing it defines them. SPC-0090 lists the self-test among the maintenance scripts.

## How I will know it was realised

1. `bash bin/test-config-selftest.sh` exits 0 on the tree and exits 1 against the script as it stood before pull requests #88 and #89.

## What this does not settle

- Whether every remaining check gets a case.
