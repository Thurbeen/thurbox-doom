#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

lua - lib/doom.lua <<'LUA'
package.preload["lib.theme"] = function()
  return setmetatable({}, { __index = function() return "#ffffff" end })
end
package.preload["lib.settings"] = function()
  return { get = function() return nil end }
end
package.preload["lib.widgets"] = function()
  return {
    len = function(text) return #text end,
    middle_truncate = function(text) return text end,
    panel = function() return {} end,
    hints = function() return { type = "text", text = "" } end,
  }
end
thurbox = { platform = { os = "macos", arch = "aarch64" }, ui_dir = "/ui", granted = {} }
state = {}
command = function() error("no program may be asked for without an engine") end

local tree = dofile(arg[1]).render({ width = 100, focused = false })

local function rows(node, out)
  if type(node) ~= "table" then
    return out
  end
  if node.type == "text" and type(node.text) == "table" then
    for _, row in ipairs(node.text) do
      local parts = {}
      for _, span in ipairs(row) do
        parts[#parts + 1] = span.text or ""
      end
      out[#out + 1] = table.concat(parts)
    end
  end
  for _, child in ipairs(node.children or {}) do
    rows(child, out)
  end
  return out
end

local shown = table.concat(rows(tree, {}), "\n")
local function expect(pattern, why)
  if not shown:find(pattern, 1, true) then
    io.stderr:write("FAIL: " .. why .. "\n" .. shown .. "\n")
    os.exit(1)
  end
end
expect("No engine here for macos-aarch64", "the panel does not name the platform")
expect("cd engine/src && make", "the panel does not say how to build the engine")
expect("engine/src/doom", "the panel does not name the file the build writes")
expect("doom.program", "the panel does not name the setting to point at it")
if shown:find("engine/bin/", 1, true) then
  io.stderr:write("FAIL: the panel says to drop an engine in engine/bin/, which the pane never reads\n" .. shown .. "\n")
  os.exit(1)
end
LUA
printf 'With no shipped engine, the panel says to build one and set doom.program\n'
