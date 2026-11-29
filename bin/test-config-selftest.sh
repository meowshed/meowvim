#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

# Meowvim test-script self-test
# Checks that test_user_config in bin/test-config.sh validates the file the
# configuration loads and lists the errors it finds. It runs Neovim against a
# scratch XDG_CONFIG_HOME, so no real user setting is read or changed.

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="$(cd "$here/.." && pwd)"

# TEST_SCRIPT lets a run point at another copy of the script under test.
# shellcheck source=bin/test-config.sh
source "${TEST_SCRIPT:-$here/test-config.sh}"
set +e

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch" "$TEST_OUTPUT"' EXIT

# The plugins stay where they are installed; only the config moves.
real_data="$(nvim --headless --clean -c 'lua io.write(vim.fn.stdpath("data"))' -c q 2>&1)"
mkdir -p "$scratch/config" "$scratch/data" "$scratch/state" "$scratch/cache"
ln -s "$repo" "$scratch/config/nvim"
ln -s "$real_data" "$scratch/data/nvim"
# An empty HOME proves the test doesn't look for the config under ~/.config.
mkdir -p "$scratch/home"
export HOME="$scratch/home"
export XDG_CONFIG_HOME="$scratch/config"
export XDG_DATA_HOME="$scratch/data"
export XDG_STATE_HOME="$scratch/state"
export XDG_CACHE_HOME="$scratch/cache"

failures=0

# check NAME WANT_STATUS WANT_TEXT CONFIG
# CONFIG is the text of $XDG_CONFIG_HOME/meowvim/config.lua; empty means no file.
check() {
    local name="$1" want_status="$2" want_text="$3" body="$4"
    local output status=0

    # Neovim caches a loaded config under XDG_STATE_HOME, so a case that
    # shares the directory would read the previous case's config.
    rm -rf "$scratch/config/meowvim" "$scratch/state" "$scratch/cache"
    mkdir -p "$scratch/state" "$scratch/cache"
    if [ -n "$body" ]; then
        mkdir -p "$scratch/config/meowvim"
        printf '%s\n' "$body" > "$scratch/config/meowvim/config.lua"
    fi

    output="$(test_user_config 2>&1)" || status=$?

    if [ "$status" -eq "$want_status" ] && echo "$output" | grep -qF "$want_text"; then
        echo "ok   $name"
    else
        echo "FAIL $name: wanted status $want_status and \"$want_text\", got status $status:"
        echo "$output" | sed 's/^/     /'
        failures=$((failures + 1))
    fi
}

check "an invalid config under XDG_CONFIG_HOME fails and lists its errors" \
    1 "User config validation failed: editor.tabstop: must be <= 8" \
    'return { editor = { tabstop = 99 } }'
check "a valid config under XDG_CONFIG_HOME passes" \
    0 "User config validates successfully" \
    'return { editor = { tabstop = 4 } }'
# Neovim writes a default config on first start, and that one must validate.
check "no config passes" \
    0 "User config validates successfully" \
    ''

if [ "$failures" -ne 0 ]; then
    exit 1
fi
