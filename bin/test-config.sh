#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

# Meowvim Config Test Script
# Tests Neovim configuration for errors and issues

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
NVIM_CONFIG="${NVIM_CONFIG:-$HOME/.config/nvim}"
TEST_OUTPUT="/tmp/meowvim-test-$$"

# Counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
    ((TESTS_PASSED++))
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
    ((TESTS_FAILED++))
}

log_test() {
    ((TESTS_RUN++))
    echo -e "${YELLOW}[TEST $TESTS_RUN]${NC} $1"
}

# Test: Neovim starts without errors
test_nvim_starts() {
    log_test "Testing if Neovim starts without errors..."

    # A startup error prints "E5108: Error executing lua ..." and may leave the
    # exit status at 0, so read both the status and the output.
    local output status=0
    output=$(nvim --headless "+lua print('test')" +qa 2>&1) || status=$?

    if [ "$status" -ne 0 ] || echo "$output" | grep -qE "(^|[^A-Za-z0-9])E[0-9]{2,4}:|[Ee]rror"; then
        log_error "Neovim failed to start cleanly: ${output:-exit status $status}"
        return 1
    fi

    log_success "Neovim starts successfully"
    return 0
}

# Test: Config system loads
test_config_loads() {
    log_test "Testing config system loads..."
    
    local output=$(nvim --headless "+lua local ok, config = pcall(require, 'meowvim.config'); print(ok and 'OK' or 'FAIL')" +qa 2>&1)
    
    if echo "$output" | grep -q "OK"; then
        log_success "Config system loads successfully"
        return 0
    else
        log_error "Config system failed to load"
        return 1
    fi
}

# Test: Health checks pass
test_health_checks() {
    log_test "Running health checks..."
    
    nvim --headless "+checkhealth meowvim" "+write $TEST_OUTPUT/health.txt" +qa 2>&1
    
    # Match the health report's own error marker: a plain "ERROR" substring also
    # appears inside warning texts (e.g. a mise shim error quoted in a warning).
    if grep -q "❌ ERROR" "$TEST_OUTPUT/health.txt"; then
        log_error "Health checks found errors"
        cat "$TEST_OUTPUT/health.txt"
        return 1
    else
        log_success "Health checks passed"
        return 0
    fi
}

# Test: the config schema and its defaults agree (unit tests, no plugins needed)
test_config_schema() {
    log_test "Running the config schema unit tests..."

    local output
    if output=$(cd "$NVIM_CONFIG" && nvim -l tests/config_schema_test.lua 2>&1); then
        log_success "Schema unit tests pass"
        return 0
    fi

    log_error "Schema unit tests failed:"
    echo "$output" | grep -v "^ok "
    return 1
}

# Test: a saved session is restored only when nothing else was (unit tests)
test_session_restore() {
    log_test "Running the session restore unit tests..."

    local output
    if output=$(cd "$NVIM_CONFIG" && nvim -l tests/session_test.lua 2>&1); then
        log_success "Session restore unit tests pass"
        return 0
    fi

    log_error "Session restore unit tests failed:"
    echo "$output" | grep -v "^ok "
    return 1
}

# Test: User config validates
test_user_config() {
    log_test "Validating user config..."
    
    # Ask the configuration which file it loads: it reads $XDG_CONFIG_HOME
    # before ~/.config, and the shell can't tell which one it picked.
    local lua_script='
local config = require("meowvim.config")
if vim.fn.filereadable(config.get_config_path()) == 0 then
  io.write("\nMEOWVIM_NONE\n")
else
  local ok, errors = config.validate()
  if ok then
    io.write("\nMEOWVIM_VALID\n")
  else
    io.write("\nMEOWVIM_INVALID: " .. table.concat(errors, "; ") .. "\n")
  end
end
'
    
    local output
    output=$(nvim --headless "+lua $lua_script" +qa 2>&1)
    
    if echo "$output" | grep -q "^MEOWVIM_NONE"; then
        log_info "No user config found (optional)"
        return 0
    elif echo "$output" | grep -q "^MEOWVIM_VALID"; then
        log_success "User config validates successfully"
        return 0
    else
        local errors
        errors=$(echo "$output" | sed -n 's/^MEOWVIM_INVALID: //p')
        log_error "User config validation failed: ${errors:-$output}"
        return 1
    fi
}

# Test: All plugins load
test_plugins_load() {
    log_test "Testing plugin loading..."

    # A plugin is a problem when it is missing from disk, when one of its
    # lazy.nvim tasks failed, or when it is meant to load at startup and
    # didn't. A plugin whose `cond` is false is skipped on purpose.
    local lua_script='
local lazy = require("lazy")
local problems = {}
for _, plugin in ipairs(lazy.plugins()) do
  if plugin._.cond ~= false then
    local why
    if not plugin._.installed then
      why = "not installed"
    elseif plugin.lazy == false and not plugin._.loaded then
      why = "not loaded at startup"
    else
      for _, task in ipairs(plugin._.tasks or {}) do
        if task.error then
          why = "task " .. task.type .. " failed"
        end
      end
    end
    if why then
      table.insert(problems, plugin.name .. " (" .. why .. ")")
    end
  end
end
local stats = lazy.stats()
if stats.count == 0 then
  io.write("\nMEOWVIM_PLUGINS_FAIL no plugin specs found\n")
elseif #problems > 0 then
  io.write("\nMEOWVIM_PLUGINS_FAIL " .. table.concat(problems, ", ") .. "\n")
else
  io.write(string.format("\nMEOWVIM_PLUGINS_OK %d plugins, %d loaded at startup\n", stats.count, stats.loaded))
end
'
    local output
    output=$(nvim --headless "+lua $lua_script" +qa 2>&1)

    if echo "$output" | grep -q "^MEOWVIM_PLUGINS_OK"; then
        log_success "$(echo "$output" | sed -n 's/^MEOWVIM_PLUGINS_OK //p')"
        return 0
    fi

    local problems
    problems=$(echo "$output" | sed -n 's/^MEOWVIM_PLUGINS_FAIL //p')
    log_error "Plugin check failed: ${problems:-$output}"
    return 1
}

# Test: LSP config is valid
test_lsp_config() {
    log_test "Testing LSP configuration..."

    # lspconfig has to supply a command for each server, and outside CI each
    # server whose binary is on PATH has to be enabled, and no other one. CI
    # skips the server setup (lua/plugins/nvim-lspconfig.lua), so there only the
    # commands are checked.
    local lua_script='
if not pcall(require, "lspconfig") then
  io.write("\nMEOWVIM_LSP_FAIL lspconfig fails to load\n")
  return
end
local in_ci = vim.env.CI or vim.env.DOCKER or vim.fn.filereadable("/.dockerenv") == 1
local problems = {}
for _, name in ipairs({ "lua_ls", "gopls", "pyright", "bashls" }) do
  local config = vim.lsp.config[name]
  if not (config and type(config.cmd) == "table") then
    table.insert(problems, name .. " has no command from lspconfig")
  elseif not in_ci then
    local present = vim.fn.executable(config.cmd[1]) == 1
    if present ~= vim.lsp.is_enabled(name) then
      table.insert(problems, name .. (present and " is installed but not enabled" or " is enabled without its binary"))
    end
  end
end
if #problems > 0 then
  io.write("\nMEOWVIM_LSP_FAIL " .. table.concat(problems, ", ") .. "\n")
else
  io.write("\nMEOWVIM_LSP_OK\n")
end
'
    local output
    output=$(nvim --headless "+lua $lua_script" +qa 2>&1)

    if echo "$output" | grep -q "^MEOWVIM_LSP_OK"; then
        log_success "LSP config is valid"
        return 0
    fi

    local problems
    problems=$(echo "$output" | sed -n 's/^MEOWVIM_LSP_FAIL //p')
    log_error "LSP config failed: ${problems:-$output}"
    return 1
}

# Test: Treesitter parsers installed
test_treesitter() {
    log_test "Testing Treesitter parsers..."
    
    # nvim-treesitter's rewrite removed `nvim-treesitter.parsers`; installed
    # parsers are reported by the top-level module now.
    local output=$(nvim --headless "+lua print('Parsers:' .. #require('nvim-treesitter').get_installed())" +qa 2>&1)
    
    if echo "$output" | grep -q "Parsers:[0-9]"; then
        local parser_count=$(echo "$output" | grep -o 'Parsers:[0-9]*' | tail -1 | cut -d: -f2)
        if [ "$parser_count" -gt 0 ]; then
            log_success "Treesitter has $parser_count parsers"
            return 0
        else
            log_error "No Treesitter parsers installed"
            return 1
        fi
    else
        log_error "Failed to check Treesitter status"
        return 1
    fi
}

# Test: Keymap conflicts
test_keymap_conflicts() {
    log_test "Checking for keymap conflicts..."

    local lua_script='
local conflicts = require("meowvim.keymap_checker").get_conflicts()
if #conflicts == 0 then
  io.write("\nNo keymap conflicts\n")
else
  io.write(string.format("\nFound %d conflicts:\n", #conflicts))
  for _, c in ipairs(conflicts) do
    io.write(string.format("  [%s] %s\n", c.mode, c.lhs))
  end
end
'
    local output
    output=$(nvim --headless "+lua $lua_script" +qa 2>&1)

    if echo "$output" | grep -q "^No keymap conflicts"; then
        log_success "No keymap conflicts detected"
        return 0
    elif echo "$output" | grep -q "^Found"; then
        local count
        count=$(echo "$output" | grep -o 'Found [0-9]* conflicts' | grep -o '[0-9]*')
        log_error "Found $count keymap conflicts:"
        echo "$output" | grep -v "^Found" | head -20
        return 1
    else
        log_error "Keymap conflict check printed no result: $output"
        return 1
    fi
}

# Test: Lua syntax check
# Test: the documentation names only mappings and commands that exist
test_docs() {
    log_test "Checking the documentation against the configuration..."

    local output
    if output=$(nvim --headless -c "luafile bin/check-docs.lua" 2>&1); then
        log_success "Documentation matches the configuration"
        return 0
    fi

    log_error "Documentation names something that does not exist:"
    echo "$output"
    return 1
}

test_lua_syntax() {
    log_test "Checking Lua syntax in config files..."
    
    local errors=0
    while IFS= read -r -d '' file; do
        if ! luac -p "$file" > /dev/null 2>&1; then
            log_error "Syntax error in: $file"
            ((errors++))
        fi
    done < <(find "$NVIM_CONFIG/lua" -name "*.lua" -print0 2>/dev/null)
    
    if [ $errors -eq 0 ]; then
        log_success "All Lua files have valid syntax"
        return 0
    else
        log_error "Found $errors files with syntax errors"
        return 1
    fi
}

# Cleanup
cleanup() {
    rm -rf "$TEST_OUTPUT"
}

trap cleanup EXIT

# Main
main() {
    echo "==================================="
    echo "  Meowvim Config Test Suite"
    echo "==================================="
    echo ""
    
    # Create test output directory
    mkdir -p "$TEST_OUTPUT"
    
    # Check if config directory exists
    if [ ! -d "$NVIM_CONFIG" ]; then
        log_error "Neovim config directory not found: $NVIM_CONFIG"
        exit 1
    fi
    
    log_info "Testing configuration at: $NVIM_CONFIG"
    echo ""
    
    # Run tests
    test_nvim_starts || true
    test_config_loads || true
    test_config_schema || true
    test_session_restore || true
    test_user_config || true
    test_plugins_load || true
    test_lsp_config || true
    test_treesitter || true
    test_health_checks || true
    test_keymap_conflicts || true
    test_docs || true
    
    # Check if luac is available for syntax checking
    if command -v luac &> /dev/null; then
        test_lua_syntax || true
    else
        log_info "luac not found, skipping Lua syntax check"
    fi
    
    # Summary
    echo ""
    echo "==================================="
    echo "  Test Summary"
    echo "==================================="
    echo -e "Tests run:    $TESTS_RUN"
    echo -e "${GREEN}Passed:       $TESTS_PASSED${NC}"
    echo -e "${RED}Failed:       $TESTS_FAILED${NC}"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}All tests passed!${NC}"
        exit 0
    else
        echo -e "${RED}Some tests failed. Please review the output above.${NC}"
        exit 1
    fi
}

# Sourcing the file defines the tests without running them, so a self-test can
# call one test on its own.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
