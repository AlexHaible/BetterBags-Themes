# Specs for this addon's own Lua

This addon has no test harness of its own: its specs run on a BetterBags checkout's (its `spec/setup.lua`, WoW mocks
and module loaders, Lua 5.1 and busted). Run them from the BetterBags folder, with this addon's folder in
`BETTERBAGS_THEMES` (default `../BetterBags-Themes`):

```bash
cd <BetterBags checkout>
export PATH="$HOME/.local/lua51/bin:$PATH"            # BetterBags' Lua 5.1 busted (its CLAUDE.md)
export BETTERBAGS_THEMES=<this addon's folder>
busted <this addon's folder>/tools/spec/herald_spec.lua         # the herald engine (themes/next/Herald.lua)
busted <this addon's folder>/tools/spec/herald_hooks_spec.lua   # its hooks on BetterBags' real panels (HeraldHooks.lua)
busted <this addon's folder>/tools/spec/forge_spec.lua          # the forge engine (themes/next/Forge.lua)
busted <this addon's folder>/tools/spec/bloom_spec.lua          # the bloom engine (themes/next/Bloom.lua)
busted <this addon's folder>/tools/spec/gizmo_spec.lua          # the gizmo engine (themes/next/Gizmo.lua)
busted <this addon's folder>/tools/spec/prism_spec.lua          # the prism engine (themes/next/Prism.lua)
busted <this addon's folder>/tools/spec/howl_spec.lua           # the howl engine (themes/next/Howl.lua)
busted <this addon's folder>/tools/spec/rift_spec.lua           # the rift engine (themes/next/Rift.lua)
busted <this addon's folder>/tools/spec/beacon_spec.lua         # the beacon engine (themes/next/Beacon.lua)
busted <this addon's folder>/tools/spec/magma_spec.lua          # the magma engine (themes/next/Magma.lua)
busted <this addon's folder>/tools/spec/tide_spec.lua           # the tide engine (themes/next/Tide.lua)
busted <this addon's folder>/tools/spec/scrap_spec.lua          # the scrap engine (themes/next/Scrap.lua)
busted <this addon's folder>/tools/spec/brush_spec.lua          # the brush engine (themes/next/Brush.lua)
busted <this addon's folder>/tools/spec/hatch_spec.lua          # the hatch engine (themes/next/Hatch.lua)
busted <this addon's folder>/tools/spec/chisel_spec.lua         # the chisel engine (themes/next/Chisel.lua)
busted <this addon's folder>/tools/spec/sunfire_spec.lua        # the sunfire engine (themes/next/Sunfire.lua)
busted <this addon's folder>/tools/spec/wardrum_spec.lua        # the war drum engine (themes/next/Wardrum.lua)
busted <this addon's folder>/tools/spec/grave_spec.lua          # the grave engine (themes/next/Grave.lua)
busted <this addon's folder>/tools/spec/stampede_spec.lua       # the stampede engine (themes/next/Stampede.lua)
busted <this addon's folder>/tools/spec/hex_spec.lua            # the hex engine (themes/next/Hex.lua)
busted <this addon's folder>/tools/spec/jackpot_spec.lua        # the jackpot engine (themes/next/Jackpot.lua)
busted <this addon's folder>/tools/spec/siphon_spec.lua         # the siphon engine (themes/next/Siphon.lua)
busted <this addon's folder>/tools/spec/avalanche_spec.lua      # the avalanche engine (themes/next/Avalanche.lua)
busted <this addon's folder>/tools/spec/hunt_spec.lua           # the hunt engine (themes/next/Hunt.lua)
busted <this addon's folder>/tools/spec/soar_spec.lua           # the soar engine (themes/next/Soar.lua)
busted <this addon's folder>/tools/spec/caravan_spec.lua        # the caravan engine (themes/next/Caravan.lua)
busted <this addon's folder>/tools/spec/tangle_spec.lua         # the tangle engine (themes/next/Tangle.lua)
busted <this addon's folder>/tools/spec/glaze_spec.lua          # the glaze engine (themes/next/Glaze.lua)
busted <this addon's folder>/tools/spec/genie_spec.lua          # the genie engine (themes/next/Genie.lua)
busted <this addon's folder>/tools/spec/expose_spec.lua         # the expose engine (themes/next/Expose.lua)
busted <this addon's folder>/tools/spec/gilt_spec.lua           # the gilt engine (themes/next/Gilt.lua)
busted <this addon's folder>/tools/spec/zephyr_spec.lua         # the zephyr engine (themes/next/Zephyr.lua)
busted <this addon's folder>/tools/spec/tempest_spec.lua        # the tempest engine (themes/next/Tempest.lua)
```

On Windows from Git Bash, `cmd //c busted.bat <path>` in place of `busted <path>`.

- `herald_spec.lua` loads BetterBags' `next/style.lua` and this addon's `themes/next/Herald.lua`, and draws runs over a
  fake panel with a seeded `Random`, by explicit times and the herald layer's driver.
- `forge_spec.lua`, `bloom_spec.lua`, `gizmo_spec.lua`, `prism_spec.lua`, `howl_spec.lua`, `rift_spec.lua`, `beacon_spec.lua`, `magma_spec.lua`, `tide_spec.lua`, `scrap_spec.lua`, `brush_spec.lua`, `hatch_spec.lua`, `chisel_spec.lua`, `sunfire_spec.lua`, `wardrum_spec.lua`, `grave_spec.lua`, `stampede_spec.lua`, `hex_spec.lua`, `jackpot_spec.lua`, `siphon_spec.lua`, `avalanche_spec.lua`, `hunt_spec.lua`, `soar_spec.lua`, `caravan_spec.lua`, `tangle_spec.lua`, `glaze_spec.lua`, `genie_spec.lua`, `expose_spec.lua`, `gilt_spec.lua`, `zephyr_spec.lua` and `tempest_spec.lua` do the same for
  `themes/next/Forge.lua` (Races - Dwarf), `Bloom.lua` (Races - Night Elf), `Gizmo.lua` (Races - Gnome), `Prism.lua`
  (Races - Draenei), `Howl.lua` (Races - Worgen), `Rift.lua` (Races - Void Elf), `Beacon.lua` (Races - Lightforged Draenei), `Magma.lua` (Races - Dark Iron Dwarf), `Tide.lua` (Races - Kul Tiran), `Scrap.lua` (Races - Mechagnome), `Brush.lua` (Races - Pandaren), `Hatch.lua` (Races - Dracthyr), `Chisel.lua` (Races - Earthen), `Sunfire.lua` (Races - Blood Elf), `Wardrum.lua` (Races - Orc), `Grave.lua` (Races - Undead), `Stampede.lua` (Races - Tauren), `Hex.lua` (Races - Troll), `Jackpot.lua` (Races - Goblin), `Siphon.lua` (Races - Nightborne), `Avalanche.lua` (Races - Highmountain), `Hunt.lua` (Races - Mag'har Orc), `Soar.lua` (Races - Zandalari Troll), `Caravan.lua` (Races - Vulpera), `Tangle.lua` (Races - Haranir), `Glaze.lua` (Aero Glass), `Genie.lua` (MacOS - Light, and MacOS - Dark's close), `Expose.lua` (MacOS - Dark's open), `Gilt.lua` (Art Deco), `Zephyr.lua` (Races - High Order Skyborne) and `Tempest.lua` (Races - Windshaper Skyborne).
- `forge_dump.lua`, `bloom_dump.lua`, `gizmo_dump.lua`, `prism_dump.lua`, `howl_dump.lua`, `rift_dump.lua`, `beacon_dump.lua`, `magma_dump.lua`, `tide_dump.lua`, `scrap_dump.lua`, `brush_dump.lua`, `hatch_dump.lua`, `chisel_dump.lua`, `sunfire_dump.lua`, `wardrum_dump.lua`, `grave_dump.lua`, `stampede_dump.lua`, `hex_dump.lua`, `jackpot_dump.lua`, `siphon_dump.lua`, `avalanche_dump.lua`, `hunt_dump.lua`, `soar_dump.lua`, `caravan_dump.lua`, `tangle_dump.lua`, `glaze_dump.lua`, `genie_dump.lua`, `expose_dump.lua`, `gilt_dump.lua`, `zephyr_dump.lua` and `tempest_dump.lua` are not tests: they dump the quads an engine draws for its theme, for a storyboard.
- `herald_hooks_spec.lua` builds BetterBags' real backpack and bank panels (its harness is a copy of BetterBags'
  `spec/next/theme_panel_spec.lua` setup) and loads every engine (`Herald.lua`, `Forge.lua`, `Bloom.lua`, `Gizmo.lua`,
  `Prism.lua`, `Howl.lua`, `Rift.lua`, `Beacon.lua`, `Magma.lua`, `Tide.lua`, `Scrap.lua`, `Brush.lua`, `Hatch.lua`, `Chisel.lua`, `Sunfire.lua`, `Wardrum.lua`, `Grave.lua`, `Stampede.lua`, `Hex.lua`, `Jackpot.lua`, `Siphon.lua`, `Avalanche.lua`, `Hunt.lua`, `Soar.lua`, `Caravan.lua`, `Tangle.lua`, `Glaze.lua`, `Genie.lua`, `Expose.lua`, `Gilt.lua`, `Zephyr.lua`, `Tempest.lua`) and `HeraldHooks.lua` the way the TOC does: every engine through the hooks.

BetterBags' own checks of this addon's Next themes (every theme file in the TOC loaded, `Check` clean on every client,
every theme drawn on open bags) are in BetterBags' `tools/next_theme_check/` (its README).

Lint: `luacheck themes/next tools/spec` from this folder (`.luacheckrc`).
