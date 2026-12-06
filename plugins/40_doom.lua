local doom = require("thurbox-doom.lib.doom")

return {
  name = "doom",
  slot = "center",
  slot_mode = "switch",
  order = 40,
  settings = doom.settings,
  pills = { { action = "doom.open", label = "Doom", priority = 10 } },
  focusable = true,
  input = "session",
  capabilities = { "program" },
  keys = {
    { key = "f5", action = "doom.open", desc = "toggle Doom", scope = "global", group = "DOOM" },
    { key = "ctrl+alt+r", action = "doom.restart", desc = "restart Doom", group = "DOOM" },
    { key = "ctrl+alt+x", action = "doom.release", desc = "stop Doom", group = "DOOM" },
  },
  render = doom.render,
  on_action = function(action)
    if action == "doom.open" then
      command("focus", { text = "doom", toggle = true })
      return true
    end
    return doom.on_action(action)
  end,
}
