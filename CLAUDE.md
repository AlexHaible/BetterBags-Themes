# Claude

BetterBags-Themes is a theme pack for the BetterBags addon (github.com/Cidan/BetterBags). These rules are adapted from BetterBags' own CLAUDE.md for a theme addon. The theme-making rules BetterBags documents are copied into `.claude/rules/` (see "The copied rules").

## How this repo works

- **Classic Sonata themes:** `themes/*.lua`, each built by `themes/Shared.lua` (`ns.Framed`), with art in `textures/*.png`. Border generators: `tools/classic_borders.py` and `tools/classic_races/*.py` (one script per race).
- **BetterBags Next themes:** `themes/next/*.lua`, registered through `themes/next/Shared.lua` (`ns.RegisterNextTheme`), with art in `textures/next/<Name>/`. Ornament generator: `tools/next_ornaments.py`.
- **TOCs:** `BetterBags-Themes.toc` and `BetterBags-Themes_Camelot.toc` list every file that loads. A new theme file must be added to both where it applies.
- **Packaging:** `.pkgmeta`. Its `ignore:` list keeps `tools`, `.claude`, `CLAUDE.md` and other dev files out of the shipped addon.
- **Fonts:** `fonts/`.

### Running BetterBags' theme checks

This repo has no tests of its own. BetterBags ships specs in `tools/next_theme_check/` that load our Next themes the way our TOC does and run BetterBags' own checks on them. They need a BetterBags checkout with its libs installed (run its `install-deps.sh`); they cannot run from this repo alone.

Run them from the BetterBags checkout root with `BETTERBAGS_THEMES` pointing at this repo (BetterBags' default is `../BetterBags-Themes`), using busted on Lua 5.1 (never 5.4; WoW runs 5.1):

```bash
BETTERBAGS_THEMES=/path/to/this/repo ~/.local/lua51/bin/busted tools/next_theme_check/check_spec.lua
BETTERBAGS_THEMES=/path/to/this/repo ~/.local/lua51/bin/busted tools/next_theme_check/panel_spec.lua
BETTERBAGS_THEMES=/path/to/this/repo ~/.local/lua51/bin/busted tools/next_theme_check/pixel_spec.lua
```

- `check_spec`: loads through our TOC; every theme checks clean on every client, and every file it names ships as a power-of-two RGBA PNG.
- `panel_spec`: every theme is applied to open, drawn bags at both sizes without an error.
- `pixel_spec`: everything sits on whole pixels at rest, at both sizes.

Read `tools/next_theme_check/README.md` in that checkout for the current commands before relying on the above; BetterBags may have changed them. Run the checks after every Next theme change.

## PRIME DIRECTIVE: Document Changes in Rules Files

All system refactors, major additions, structural changes or new patterns (a new theme family, a new animation, a generator change, a new texture convention) must be documented in a rules markdown file under `.claude/rules/` (or an existing one updated): what we are doing, why, how it works, and any API contracts. Rules copied from BetterBags stay verbatim; our own additions go in new files or clearly marked sections.

Every rules file starts with a `paths:` block naming the files it documents, so it loads only when an agent reads one of them:

```
---
paths:
  - "themes/next/*.lua"
  - "tools/next_ornaments.py"
---
```

1. **Name what it documents.** The code the file explains and the tools that produce its art, as globs from the repository root (`**` spans folders, `{a,b}` picks either). Every glob must match a file in the repository.
2. **Keep it narrow.** A file whose globs reach every Lua file is loaded into every session again.
3. **Keep it current.** When a change documents files a rules file's `paths:` does not name, add them in the same change.
4. **Only a rule for every change goes without `paths:`.**
5. **Split a file that outgrows one area** (past about 40 KB covering more than one area) into one file per area, each with its own `paths:`.

## PRIME DIRECTIVE #1: Test-First TDD

Where code is testable, write the test first.
1. Write a failing test that reproduces the bug or simulates the feature.
2. Run it and observe the failure.
3. Write the implementation.
4. Run it and confirm it passes.

What is testable here: Lua engine or animation code (specs under `tools/spec/`, run with busted on Lua 5.1 against a BetterBags checkout), and every Next theme through BetterBags' `tools/next_theme_check` specs (check, panel, pixel; see above). For a Next theme change, first show the check fail (a missing file, a `Point` that is no place) or add the check that would, then fix. Generators and pure art have no test; for those, run the generator and the theme checks, and look at the result.

## PRIME DIRECTIVE #2: Bug Review

Every behaviour change gets a bug review before it is reported as done: a sub-agent that reads the change and looks for logic bugs, race conditions and drawing bugs in the feature or fix being built. Skip it only for changes that alter no behaviour (docs, comments, renames, regenerating art unchanged), or when the user says to skip it.

- **Scope: the change, never a sweep.** The reviewer covers the code the change adds or alters and what it does where it runs. A bug that was there before and that the change does not touch is out of scope: one line in its report, nothing more unless the user asks.
- **The brief.** The sub-agent cannot see the conversation: give it the repo, how to run the checks, the problem, what changed (files and functions), what is out of scope, and what to look for (logic bugs, races, drawing bugs: what ends up on screen wrong, stale, misplaced or left behind). Tell it not to edit the repo and to confirm findings by reproducing them. Name decisions the user already approved. Have it check the change's tests too.
- **Acting on it.** Reproduce each finding and weigh it: a bug a player can hit gets fixed test-first. A finding that needs something nobody has seen is reported to the user, not built for. A finding left unfixed goes in the rules file with why, and in the report. Never drop one silently.
- **Again.** When the fixes add state or touch shared paths, review those fixes alone.
- **The report.** Tell the user what the reviews found, what changed, and what was left and why.

## Evidence

Never make a change without directly confirming that the functions, code and APIs you use exist by observing them. A BetterBags API (a theme key, an ornament field, an engine module) is confirmed by reading it in a BetterBags checkout; a WoW API by reading the WoW API documentation (warcraft.wiki.gg, or Blizzard's `wow-ui-source`). Never guess or rely on memory. Show your work in plans and cite every API call, internal and external, with where you read it.

## Never edit base BetterBags from this repo's work

This addon extends BetterBags; it does not change it. Themes, and any animation or engine-like code a theme needs, live in this addon. If BetterBags itself seems to need a change, report it to the user instead of editing the checkout. Never write into the BetterBags checkout while working here (throwaway specs and scripts go in a scratch folder).

## Standing preferences

- Commit or push only when the user asks.
- Light comes from the top left in all art.
- Next textures are power-of-two RGBA PNGs (both sides powers of two, with an alpha channel); `check_spec` enforces it.

## The copied rules

`.claude/rules/` holds BetterBags' theme-making rules, copied verbatim from github.com/Cidan/BetterBags `.claude/rules/` at commit 6a0109d, each with a provenance line and `paths:` globs rewritten to our files. Their references to engine files (`sonata/`, `next/`, `spec/`, `tools/textures/`) point into BetterBags, not this repo. Read the ones that load when you touch a theme, and follow them:

- Classic (Sonata): `sonata.md`, `patterns-ui-themes.md`, `texture-sharpening.md`.
- Text and fonts: `patterns-ui-text.md`.
- Next, pixels and panels: `next-pixel-perfect.md`, `patterns-ui-next.md`, `next-controls.md`.
- Next themes: `next-themes.md`, `next-themes-art.md`, `next-themes-ornaments.md`, `next-themes-animation.md`, `next-themes-menubutton.md`, `next-themes-shipped.md`.
- Per-theme engine docs: `next-themes-frost.md`, `-glitch.md`, `-halloween.md`, `-makeitso.md`, `-papercraft.md`, `-plain.md`.

When BetterBags updates these rules, re-copy them and bump the commit in each provenance line.
