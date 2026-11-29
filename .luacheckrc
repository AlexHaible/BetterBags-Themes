-- BetterBags - Themes' Lua: WoW's Lua 5.1, the style of BetterBags' own .luacheckrc (no line length limit, `self`
-- unused allowed). Theme files are data; the engines and their hooks (themes/next/Herald.lua, Forge.lua,
-- Bloom.lua, Gizmo.lua, Prism.lua, Howl.lua, Rift.lua, Beacon.lua, Magma.lua, Tide.lua, Scrap.lua, Brush.lua, Hatch.lua, Chisel.lua, Sunfire.lua, Wardrum.lua, Grave.lua, Stampede.lua, Hex.lua, Jackpot.lua, Siphon.lua, Avalanche.lua, Hunt.lua, Soar.lua, Caravan.lua, Tangle.lua, Glaze.lua, Genie.lua, Expose.lua, Gilt.lua, Zephyr.lua, Tempest.lua, HeraldHooks.lua) read the client's frames API. tools/spec/ are busted specs run from a BetterBags checkout (tools/spec/README.md), with
-- that checkout's spec helpers' globals.
std = "lua51"
max_line_length = false
codes = true
ignore = {
  "212/self",
}
read_globals = {
  "LibStub",
  "CreateFrame",
  "UIParent",
  "geterrorhandler",
}
files["tools/spec/**/*.lua"] = {
  std = "+busted",
  globals = {
    "geterrorhandler", "PlaySound", "InCombatLockdown", "_cursorHasItem", "_cursorType",
  },
  read_globals = {
    "ResetModuleStub", "LoadBetterBagsModule", "StubBetterBagsModule", "UseNextTheme", "UseNextCurrencies",
    "FreshNextThemes", "C_Bank",
  },
}
