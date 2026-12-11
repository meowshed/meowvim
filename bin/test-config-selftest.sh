#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

# Meowvim test-script self-test
# Checks that the tests in bin/test-config.sh fail when they should: that
# test_user_config validates the file the configuration loads and lists its
# errors, that test_plugins_load names a broken plugin, that
# test_keymap_conflicts fails when it prints no result, that test_lsp_config and
# test_nvim_starts fail on a wired-wrong server and a startup error, and that
# the schema unit tests fail when the schema changes. It runs Neovim against
# a scratch XDG_CONFIG_HOME, so no real user setting is read or changed.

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

# expect NAME WANT_STATUS WANT_TEXT COMMAND...
# Runs COMMAND and passes when it exits WANT_STATUS and prints WANT_TEXT.
expect() {
    local name="$1" want_status="$2" want_text="$3"
    shift 3
    local output status=0

    output="$("$@" 2>&1)" || status=$?

    if [ "$status" -eq "$want_status" ] && echo "$output" | grep -qF "$want_text"; then
        echo "ok   $name"
    else
        echo "FAIL $name: wanted status $want_status and \"$want_text\", got status $status:"
        echo "$output" | sed 's/^/     /'
        failures=$((failures + 1))
    fi
}

# check NAME WANT_STATUS WANT_TEXT CONFIG
# CONFIG is the text of $XDG_CONFIG_HOME/meowvim/config.lua; empty means no file.
check() {
    local name="$1" want_status="$2" want_text="$3" body="$4"

    # Neovim caches a loaded config under XDG_STATE_HOME, so a case that
    # shares the directory would read the previous case's config.
    rm -rf "$scratch/config/meowvim" "$scratch/state" "$scratch/cache"
    mkdir -p "$scratch/state" "$scratch/cache"
    if [ -n "$body" ]; then
        mkdir -p "$scratch/config/meowvim"
        printf '%s\n' "$body" > "$scratch/config/meowvim/config.lua"
    fi

    expect "$name" "$want_status" "$want_text" test_user_config
}

# inject_lua LUA COMMAND...
# Runs COMMAND with every `nvim` call running LUA after startup, to break one
# plugin's state in memory without touching what is installed.
inject_lua() {
    local lua="$1"
    shift
    nvim() { command env -u CI -u DOCKER nvim --headless "+lua $lua" "${@:2}"; }
    "$@"
}

# schema_mutant
# Runs the schema unit tests on a copy whose tabstop maximum is raised to 9.
schema_mutant() {
    local dir="$scratch/mutant"
    rm -rf "$dir"
    mkdir -p "$dir"
    cp -R "$repo/lua" "$repo/tests" "$dir/"
    sed -i.bak 's/tabstop = { type = "number", default = 2, min = 1, max = 8 }/tabstop = { type = "number", default = 2, min = 1, max = 9 }/' \
        "$dir/lua/meowvim/config/schema.lua"
    if cmp -s "$dir/lua/meowvim/config/schema.lua" "$repo/lua/meowvim/config/schema.lua"; then
        echo "the mutation changed nothing"
        return 99
    fi
    NVIM_CONFIG="$dir" test_config_schema
}

# error_code COMMAND...
# Runs COMMAND with a `nvim` that prints an error code and exits 0.
error_code() {
    nvim() { echo "E5108: boom"; }
    "$@"
}

# exit_status COMMAND...
# Runs COMMAND with a `nvim` that prints nothing and exits 3.
exit_status() {
    nvim() { return 3; }
    "$@"
}

# no_result COMMAND...
# Runs COMMAND with a `nvim` that prints an error and no result.
no_result() {
    nvim() { echo "E5108: boom"; }
    "$@"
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


plugins="require('lazy.core.config').plugins"
expect "a healthy configuration passes the plugin check" \
    0 "plugins," \
    test_plugins_load
expect "a plugin missing from disk fails the plugin check" \
    1 "flash.nvim (not installed)" \
    inject_lua "$plugins['flash.nvim']._.installed = false" test_plugins_load
expect "a startup plugin that didn't load fails the plugin check" \
    1 "snacks.nvim (not loaded at startup)" \
    inject_lua "$plugins['snacks.nvim']._.loaded = nil" test_plugins_load
expect "a plugin whose task failed fails the plugin check" \
    1 "gitsigns.nvim (task update failed)" \
    inject_lua "$plugins['gitsigns.nvim']._.tasks = { { type = 'update', error = true } }" test_plugins_load
expect "the schema unit tests pass on the tree" \
    0 "Schema unit tests pass" \
    test_config_schema
expect "the schema unit tests fail when a schema bound changes" \
    1 "editor.tabstop: must be <= 8" \
    schema_mutant
expect "a healthy configuration passes the LSP check" \
    0 "LSP config is valid" \
    test_lsp_config
expect "a server enabled without its binary fails the LSP check" \
    1 "is enabled without its binary" \
    inject_lua "vim.fn.executable = function() return 0 end; vim.lsp.is_enabled = function() return true end" test_lsp_config
expect "a server with its binary but not enabled fails the LSP check" \
    1 "is installed but not enabled" \
    inject_lua "vim.fn.executable = function() return 1 end; vim.lsp.is_enabled = function() return false end" test_lsp_config
expect "startup output with an error code fails the start check" \
    1 "Neovim failed to start cleanly" \
    error_code test_nvim_starts
expect "a failing exit status fails the start check" \
    1 "exit status 3" \
    exit_status test_nvim_starts
expect "a keymap check that prints no result fails" \
    1 "Keymap conflict check printed no result" \
    no_result test_keymap_conflicts
# Neovim nightly writes a deprecation warning to stderr with no newline.
expect "a deprecation warning before the result passes the keymap check" \
    0 "No keymap conflicts detected" \
    inject_lua "vim.deprecate('vim.F.if_nil', nil, '0.14')" test_keymap_conflicts

if [ "$failures" -ne 0 ]; then
    exit 1
fi
