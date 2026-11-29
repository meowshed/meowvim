-- SPDX-License-Identifier: MIT
-- Copyright (c) 2025 Andrew Vasilyev < me@retran.me >

-- @file: tests/config_schema_test.lua
-- @brief: Unit tests for the configuration schema and its defaults.
--
-- Run from the repository root with: nvim -l tests/config_schema_test.lua
--
-- `nvim -l` loads no configuration, so these tests need neither plugins nor a
-- user config. They exit 1 when any case fails.

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")

-- dofile, not require: Neovim's own loader would find the installed copy of the
-- module through 'runtimepath' before it looked in the tree under test.
local schema = dofile(root .. "/lua/meowvim/config/schema.lua")
local defaults = dofile(root .. "/lua/meowvim/config/defaults.lua").defaults

local failures = 0

local function check(name, ok, detail)
  if ok then
    print("ok   " .. name)
  else
    failures = failures + 1
    print("FAIL " .. name .. (detail and (": " .. detail) or ""))
  end
end

local function equal(name, got, want)
  check(name, vim.deep_equal(got, want), "got " .. vim.inspect(got) .. ", wanted " .. vim.inspect(want))
end

-- validate_value returns (true) on success and (false, message) on failure.
local function value(def, v)
  return { schema.validate_value(v, def) }
end

local boolean = { type = "boolean" }
local string_enum = { type = "string", enum = { "manual", "auto" } }
local bounded = { type = "number", min = 1, max = 8 }

equal("a boolean accepts true", value(boolean, true), { true })
equal("a boolean accepts false", value(boolean, false), { true })
equal("a boolean rejects a string", value(boolean, "true"), { false, "expected boolean" })
equal("a boolean rejects a number", value(boolean, 1), { false, "expected boolean" })

equal("a string accepts a member of its enum", value(string_enum, "auto"), { true })
equal(
  "a string rejects a value outside its enum",
  value(string_enum, "never"),
  { false, "expected one of: manual, auto" }
)
equal("a string rejects a number", value({ type = "string" }, 1), { false, "expected string" })

equal("a number accepts its minimum", value(bounded, 1), { true })
equal("a number accepts its maximum", value(bounded, 8), { true })
equal("a number rejects a value below its minimum", value(bounded, 0), { false, "must be >= 1" })
equal("a number rejects a value above its maximum", value(bounded, 9), { false, "must be <= 8" })
equal("a number rejects a string", value(bounded, "4"), { false, "expected number" })

equal("a table accepts a table", value({ type = "table" }, {}), { true })
equal("a table rejects a string", value({ type = "table" }, "x"), { false, "expected table" })

-- validate returns (ok, errors).
local function validate(config)
  local ok, errors = schema.validate(config)
  table.sort(errors)
  return { ok, errors }
end

equal("an empty config is valid", validate({}), { true, {} })
equal("a partial valid config is valid", validate({ editor = { tabstop = 4 } }), { true, {} })
equal(
  "an error names the section and the key",
  validate({ editor = { tabstop = 99 } }),
  { false, { "editor.tabstop: must be <= 8" } }
)
equal(
  "every invalid value is listed",
  validate({ editor = { tabstop = 99 }, core = { day_night_mode = "never" } }),
  { false, { "core.day_night_mode: expected one of: manual, auto", "editor.tabstop: must be <= 8" } }
)
equal(
  "false is validated, not skipped as missing",
  validate({ core = { enable_copilot = "no" } }),
  { false, { "core.enable_copilot: expected boolean" } }
)
equal("a false boolean is valid", validate({ editor = { wrap = false } }), { true, {} })
equal(
  "a section that is a value must be a table",
  validate({ plugins = "x" }),
  { false, { "plugins: expected table" } }
)
equal("a table section is valid", validate({ plugins = {}, custom = { a = 1 } }), { true, {} })
equal("an unknown key is ignored", validate({ editor = { not_a_key = 1 } }), { true, {} })
equal("an unknown section is ignored", validate({ not_a_section = { x = 1 } }), { true, {} })

-- The defaults and the schema describe the same keys.
local ok, errors = schema.validate(defaults)
check("the defaults pass the schema", ok, table.concat(errors, "; "))

local drift = {}
for section, values in pairs(defaults) do
  local defs = schema.schema[section]
  if type(defs) ~= "table" then
    table.insert(drift, section .. " is not in the schema")
  elseif defs.type == nil and type(values) == "table" then
    for key in pairs(values) do
      if defs[key] == nil then
        table.insert(drift, section .. "." .. key .. " is not in the schema")
      end
    end
  end
end
table.sort(drift)
equal("every default key is in the schema", drift, {})

local disagree = {}
for section, defs in pairs(schema.schema) do
  if defs.type == nil then
    for key, def in pairs(defs) do
      local default = defaults[section] and defaults[section][key]
      if def.default ~= nil and def.default ~= default then
        table.insert(disagree, section .. "." .. key)
      end
    end
  end
end
table.sort(disagree)
equal("each schema default equals the default in defaults.lua", disagree, {})

print(string.format("%d failed", failures))
io.stdout:flush()
os.exit(failures == 0 and 0 or 1)
