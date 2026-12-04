---
paths:
  - "themes/next/Herald.lua"
  - "themes/next/HeraldHooks.lua"
  - "tools/spec/herald_spec.lua"
  - "tools/spec/herald_hooks_spec.lua"
  - ".luacheckrc"
  - "themes/next/Human.lua"
  - "tools/next_human.py"
---
## 26. The Races - Human theme's engine (`themes/next/Herald.lua`, `themes/next/HeraldHooks.lua`)

What the Races - Human theme needed of an engine. Asked (the user): "make it really glam like the others, with cool open
and close animations (maybe open is a heraldic banner unfurling with a trumpet-flare of gold light, and close is the
drawbridge slamming shut and the portcullis dropping?) be super creative here. go nuts." BetterBags' themes' engines
(its next-themes-*.md §21 to §25, copied into this folder) live in BetterBags; **this one lives in this addon**, which
adds no code to BetterBags (asked: the theme goes in BetterBags - Themes, not BetterBags). So it is two parts: an
engine of its own (`ns.Herald`), and hooks that drive it from BetterBags' panels from the outside (`ns.HeraldHooks`).
All of it is data a theme gives (`Panel.Herald`), none of it Races - Human's alone.

The theme was first named Lionheart; asked, it was renamed "Races - Human" (key `RacesHuman`), as the other race themes are named, and its files with it: `themes/next/Human.lua`, `textures/next/Human/`, `fonts/human/`, `tools/next_human.py`, its texture names `Human...`. A player who picked it under the old key falls back to Default and picks it again.

References below to `next/panel.lua`, `next/tween.lua`, `next/style.lua` and `sonata/*.lua` are BetterBags' files (its
checkout as of this work); line numbers drift.

### The stone: dark slate, ivory text (`themes/next/Human.lua`, `tools/next_human.py`)

Asked, seeing the settings window on the first stone: "make the backdrop darker? It's kinda hard to read some of these
things because of the brick texture". The body was pale limestone with dark ink text, its joints about as dark as the
text. Four samples were drawn from the real texture and Cinzel (now, softened light stone, dark slate with ivory text,
dusk stone with ivory text); the player picked dark slate.

- **The art**: `DARK_STONE` in the generator is the limestone ramp pulled toward its average to 0.45 of its contrast,
  then down to 0.3 of its brightness with a cool cast (0.92, 0.97, 1.12). `body.png` (every surface: the bags, the
  settings window, menus, dialogs, dock cards, the tracker) and `button_stone.png` (the plain buttons) use it; the
  frame (parapet, string course, band, turrets) stays pale limestone, so the bag reads as a dark room in a white wall.
  `body.png` averages (0.226, 0.235, 0.259), the palette's `Body` and `Stone`.
- **The text**: every role that was ink is ivory (`Ivory`, `IvorySoft`, `IvoryMuted`; `Text` and `Muted` follow), every
  text accent that was royal blue is gold (recent items, links, dialog titles, the chosen page tab, settings headings),
  and every role carries the dark shadow (the pale "carved" shadow is gone). Warnings and prices out of reach are
  `Alarm`, a red that reads on the dark (crimson stays for fills); gains a lighter green.
- **Lines and lights**: brass lines and royal selections became gold (lines at 0.3 to 0.5, selected fills at 0.12);
  the tints that were ink at a few percent are ivory at the same; fields are darker stone (`ControlFill` 0.13), the
  switch's empty track lighter (0.34); item niches darker (0.07, 0.08, 0.12) so they still sink into the stone.
- Checked: the generator's seam and edge checks, the theme checks (Check clean, every theme drawn on the panels, on
  whole pixels) and mockups of a full and small backpack drawn from the real textures. Not seen in game.

### The data (`Panel.Herald`)

Kept in the theme, as BetterBags' own engines' parts are (`Panel.Beam`, `Panel.Paper`): BetterBags resolves a theme by
merging tables key by key and keeps keys it does not know (`resolve.Merge`, `sonata/resolve.lua:69-82`), and `Check`
walks the whole theme generically (`sonata/next.lua:577-608`), so every `Texture` in it must name one of the theme's
`Textures` (or be a path) and every `Color` one of its `Palette`, and nothing else is flagged. The engine reads it from
`style.Theme.Panel.Herald` (NextStyle's view of the theme in use, the player's Animation switches laid over it). Every
texture is a `Textures` name or a file, every color a palette name (`style:TexturePath`, `style:RGBA`); each light part
takes `BlendMode` (ADD unless set), and every part `Alpha`. Lengths are in the body's units, scaled by the panel's scale;
times in seconds from the phase's start.

```lua
Herald = {
  Open = {
    Reveal = { from, to },              -- the panel shown over it (smoothstep); `to` is OpenLock and OpenTime
    Banner = {                          -- optional
      Texture, Color, Alpha, Rows,      -- Rows strips of the art down the banner (12 unset)
      Inset = { Inner, Outer, Top, Bottom },  -- in from the body (Inner: away from the screen edge)
      In,                               -- seconds its rod and roll fade in over (0: at once)
      Unfurl = { from, to },            -- unrolling down, eased out
      Roll = { Texture, Color, Alpha, Height, Shrink },   -- the rolled cloth riding the reveal line
      Rod = { Texture, Color, Alpha, Height, Overhang },  -- across its top
      Ripple = { Amplitude, Waves, Speed, Decay, Shade }, -- a travelling, dying ripple, shading the strips
      Sway = { Amount, Rate },          -- units at the hem, swings a second
      Away = { from, to }, Lift,        -- fading out and rising Lift units
    },
    Flare = {                           -- optional
      At, Center = { across, down },    -- shares of the banner (of the body without one), across from its inner side
      Core = { Texture, Color, Alpha, BlendMode, Size, Time },
      Ring = { Texture, Color, Alpha, BlendMode, From, To, Time },
      Rays = { Texture, Color, Alpha, BlendMode, Count, Length, Width, Spin, Time, Vary },
      Motes = { Texture, Color, Alpha, BlendMode, Count, Speed = { , }, Life = { , }, Size = { , }, Gravity },
    },
  },
  Close = {
    Hide,                               -- the panel's part: it hides then (CloseTime)
    Fade = { from, to },                -- the gate fading out
    Drawbridge = { Texture, Color, Alpha, Raise = { from, to }, Lean, Lit, Margin },
    Portcullis = { Texture, Color, Alpha, Drop = { from, to }, Bounce, Overshoot, Margin },
    Slam = { Shake, Decay, Rate,
      Dust = { Texture, Color, Alpha, BlendMode, Count, Size = { , }, Drift = { , }, Life = { , } },
      Glint = { Texture, Color, Alpha, BlendMode, Size, Time } },
  },
}
```

The keys of each part are `ns.Herald.KEYS`, `OPEN_KEYS`, `BANNER_KEYS`, `INSET_KEYS`, `ROLL_KEYS`, `ROD_KEYS`,
`RIPPLE_KEYS`, `SWAY_KEYS`, `FLARE_KEYS`, `CORE_KEYS`, `RING_KEYS`, `RAYS_KEYS`, `MOTES_KEYS`, `CLOSE_KEYS`,
`DRAWBRIDGE_KEYS`, `PORTCULLIS_KEYS`, `SLAM_KEYS`, `DUST_KEYS`, `GLINT_KEYS` (a spec checks every key the test theme
gives is listed). BetterBags' `Check` does not read them (it knows nothing of this engine): **`ns.Herald:Check(spec)`**
does, returning `"Panel.Herald.<path>: problem"` for a key no part has, a part that is no table; for every value given,
its kind (each part's `kinds`: a number; a window, two numbers the first earlier, for `Reveal`, `Unfurl`, `Away`,
`Fade`, `Raise` and `Drop`, which the engine divides by their length; a range, two numbers in order, one number twice
allowed, for what a value is picked from; a point, two numbers in any order, for `Flare.Center`); and for what a run needs and lacks: `Open.Reveal`, `Banner.Unfurl`, `Motes.Speed` and `Life`,
`Portcullis.Drop`, `Dust.Size`, `Drift` and `Life`; `Flare.At`; each flash's `Time` and `Close.Hide` more than nothing
(`Portcullis.Bounce`, `Slam.Decay` when given); `Reveal` ending by `BUDGET`. Only the parts a herald has are checked. Why: an unknown key is silently ignored, and a missing one fails inside a run, which
turns the hooks off for the session (below). `tools/spec/herald_spec.lua` runs it on every theme the TOC loads.

### The engine (`ns.Herald`, `themes/next/Herald.lua`)

The same contract as BetterBags' NextPaper and NextBeam, so the hooks are shaped as BetterBags' `paperIn`/`beamIn`:

- `Init()` (run at load; gives back what lingers, keeps the pool, stops the driver), `Random` (replaced by the specs),
  `Spec()`, `Opens()`, `Closes()`, `OpenLock()` and `OpenTime()` (`Open.Reveal[2]`), `CloseTime()` (`Close.Hide`),
  `ClearTime(phase)` (the latest end of its parts), `BUDGET` (0.95), `Layer()`, `Begin(panel, "Open"|"Close")`,
  `ReleasePanel(panel)` (gives back that panel's lingering runs), `Step(elapsed)`, `OnError` (told of a lingering run
  whose draw failed; the client's error handler without one), `Check(spec)`, `living`, `pool`.
- **The driver is guarded**: `Step` draws each lingering run in `pcall`, over a list made first (as NextTween's `Step`
  does: a failure's report may give back every run while the table is walked). A run whose draw fails is given back and
  reported once (`OnError`); the others go on, and the driver stops with the last.
- A run: `Draw(t)` draws t seconds into its phase and returns the panel's alpha; `Unfold(t)` (the open's panel part)
  and `Raise(t)` (the close's) are it by name. `Linger(t)` hands it to the layer's driver from t (the panel's part
  when not given), given back once its last part has gone out (at once if it already has). `Release()` at any time,
  twice is nothing; a released run draws nothing. A run gives back every texture it took (`taken`), so a `Begin` that
  fails part way (a part it cannot read) gives back what it took before the error goes on.
- **The layer**: a frame over the whole screen in the `DIALOG` strata at level 25 (over BetterBags' smoke 10, beam 15,
  paper and bats 20), taking no mouse, with its own driver frame, made the first time.
- **Every part is a pooled quad**: a 1 x 1 texture at the layer's bottom left whose four corners are moved with
  `SetVertexOffset` (as BetterBags' NextPaper, `next/paper.lua` `take` and `quad`), drawn without the client's
  sharpening, so strips ripple, a drawbridge leans and rays turn with no `SetRotation`. Both wrap modes are set every
  time a texture is painted (`SetTexture(textureAsset, wrapModeHorizontal, wrapModeVertical, filterMode)`,
  SimpleTextureBaseAPIDocumentation; `CLAMP` and `REPEAT` are the client's `WRAPMODE` values, Blizzard_SharedXML/UI.xsd):
  `CLAMP` both ways, the roll `REPEAT` down it, so a pooled texture never keeps another part's. A quad turned the other way round
  swaps its sides, its corners keeping their place on the art, so the client never culls it.
- **The body's rect** only through `panel:BodyRect()` (left, top, height, width, scale; `next/panel.lua`
  `panelProto:BodyRect`), read at `Begin`.
- **Mirrored** on a panel on the left of the screen (`panel.side == "LEFT"`, the bank, vendor and guild bank): every
  corner reflected about the body's middle, the art turning over with it, as BetterBags mirrors ornaments and frame
  art for that side (`next/panel.lua`: `mirrored = self.side == "LEFT"`). Art is drawn for a panel on the right of the
  screen (the backpack: its inner side on the left).
- **A run keeps its theme**: its spec, art paths and colors are read at `Begin` and kept, so a theme going under it
  (another theme, the Animation switches) is no error: `style:RGBA` raises on a palette name the theme in use lacks
  (`next/style.lua` `style:RGBA`), as BetterBags' paper resolves its colors at Begin for the same reason.
- **Without BetterBags' NextStyle** (a BetterBags without Next; a harness loading this addon's themes before it) the file
  defines nothing and raises nothing.

**Opening** (`Unfold`):
- The banner unrolls down over its rect from the top over `Unfurl` (`1 - (1 - x)^2` of the way), its `Rows` strips
  showing the art from its top to the reveal line, the strip there cut where the line is (never stretched). Each strip's
  corners move across by the ripple, `Amplitude * v * e^(-Decay * t) * sin(2 pi (Waves * v - Speed * t))`, and the sway,
  `Amount * v * sin(2 pi Rate t)` (v from 0 at the rod to 1 at the hem, t from `Unfurl[1]`), still at the rod; each
  strip is shaded by up to `Shade` where the ripple turns from the light, less as it dies.
- The roll rides the reveal line, `Height` thinning by `Shrink` as it lets cloth out, its art scrolling down it (loaded
  with REPEAT vertically) a turn for each length of its own round let out; gone once unrolled. The rod lies across the
  top, `Overhang` past the cloth each side.
- The flare from `At`, from `Center`: a core flashing up over its first 0.15 of `Time` and dying away; a ring thrown
  out from `From` to `To` across (eased out), fading; `Count` rays fanned evenly from a random start, each its own
  length (down to `1 - Vary` of `Length`), growing out over the first 0.3 of `Time`, turning `Spin` degrees a second,
  flashing as the core; `Count` motes each at its own speed, angle, life and size, pulled down by `Gravity`, fading and
  shrinking to half over their life.
- The panel's alpha is `smoothstep(Reveal)`: none before, whole at `Reveal[2]`. Over `Away` the banner, roll and rod
  fade out and rise `Lift` units.

**Closing** (`Raise`, then `Linger`):
- The drawbridge, `Margin` past the body, hinged on its bottom edge, swings up over `Raise` (hauled faster and faster):
  its angle from lying flat toward the viewer to upright, its far edge `cos` of its height up and wider by `Lean * sin`
  (nearer the viewer), shaded from `Lit` to full as it stands. The panel's alpha is `1 - x^2` (x through `Raise`): gone
  under it as it stands, and the panel hides at `Hide`.
- The portcullis, `Margin` past the body, drops out of a slot at the top over `Drop` (fallen `x^2` of its height, the
  bottom of its art, its spikes, first), then past its rest by up to `Overshoot` and back up once over `Bounce`
  (`-Overshoot * sin(2 pi s / Bounce) * (1 - s / Bounce)`), in front of the drawbridge.
- The slam (when the portcullis lands; when the drawbridge stands without one): the gate (both) shaken along a line up
  to 45 degrees off upright, at most `Shake` units, less and less over `Decay`, `Rate` swings a second; `Count` puffs
  of dust (the first two at the foot's corners, the rest along it) drifting out and a little up at their own speeds,
  growing and fading over their own lives; a glint sweeping along the spikes from the inner side over its `Time`.
- Over `Fade` the gate fades out (the dust keeps its own lives).

**The budget:** a bank waits for its panel to say it has shown before it loads, a second at most (BetterBags'
refresh-scheduler.md §11). The panel's part of the open is `Reveal[2]` (`OpenTime`), which must stay under `BUDGET`
(0.95); the banner going and the flare's last light run after it on the layer.

### The hooks (`ns.HeraldHooks`, `themes/next/HeraldHooks.lua`)

Since the Races - Dwarf theme the hooks drive any of this addon's engines (`ns.PanelEngines`: the herald, then `ns.Forge`), the first whose theme part takes the phase; what follows says "the herald" for whichever it is (next-themes-dwarf.md §27).

BetterBags' panels all inherit from one prototype, `NextPanel.proto` (`next/panel.lua:333-334`, `Extend` :375, `Create`
:384), and every open and close of every panel goes through two of its methods. Installed at load (BetterBags is a
dependency, so its modules exist), the hooks wrap them, keeping the originals on the prototype
(`proto._betterBagsThemesHerald`, so loaded again they wrap the originals, never their own wrappers):

- **`moveIn(from, to, duration, ease, delay)`** (`next/panel.lua:726-782`): `Show` (:5289) and a chained bag's `Enter`
  (:1479) come in through it, and its plain slide ends in `tween:Play(self, {...})` (:764-779) whose `onDone` sets the
  panel's level, says it has shown (`finishShowing`, :644-656) and couples the chain. Under a herald the original is
  asked to hold the panel where it rests (`from = to`) for `OpenTime`, linear; the tween it started is then taken over:
  - BetterBags keeps a key's tween in `tween.tweens[key]` and reads its options afresh every frame (`next/tween.lua`:
    `Init` :89-94, `Play` :101-119, `Step` :173-200), so its `onUpdate`, `onDone`, `onStop` and `smooth` are changed
    in place once it has started. Each frame runs the original (`setOffset(to)`, which also sets a small panel's alpha
    by its place, `next/panel.lua:583`), then sets the panel's alpha from the run (`Unfold(elapsed - delay)`), the run
    begun over the body once the delay is up. Its end lets the run linger and puts the panel at full strength, then runs
    the original end: the panel says it has shown at `OpenTime`, as it always does.
  - Its threads and sections cascade on BetterBags' own timing (`OpenCascadeDelay` after the delay), under the banner
    while the panel is still unseen. BetterBags' own engines wait for their lock; this addon cannot move that call.
- **`Hide(ctx)`** (`next/panel.lua:5361-5435`): its plain slide out ends in `tween:Play(self, {..., onDone = slidOut})`
  (:5424-5434), `slidOut` (:5384-5393) hiding the panel and putting back its level and the chain. The bank's, vendor's
  and guild bank's `Hide` call the prototype's (`next/bank.lua:609-610`, `next/vendor.lua:340-341`,
  `next/guildbank.lua:483-484`). Under a herald the run is begun where the panel stands, the original runs (`closing`,
  the sound, the chain, its threads unravelling over `Time.Close`), and its tween is taken over: `CloseTime` long,
  linear, every frame holding the panel where it stood and setting its alpha from the run (`Raise`); at its end the run
  lingers, the panel is put where the slide would have left it (the original `onUpdate(to)`), the original end hides it,
  and the panel is put back at full strength for its next open. The close fades from the alpha the panel had as it began
  (read before the original `Hide` replaces the tween: an open it cuts short puts the panel at full strength as it stops),
  so a half-shown panel never flashes full.
- **A bag never seen closes without a gate**: a `Hide` whose panel's alpha is under 0.01 as it begins (shown and hidden
  at once, closed under the banner before it showed, a chained bag in its delay) runs BetterBags' plain slide, kept
  unseen every frame (a small panel's place sets its alpha) and at full strength once hidden or stopped; no run begins.
  A close whose theme goes part way keeps the panel at the alpha it began closing at, never full.
- **A panel's lingering runs go when it opens or closes again**: a run knows its panel, and `moveIn` (herald or not) and
  a `Hide` that will close the panel give back that panel's lingering runs (`ReleasePanel`) before anything else. A
  `Hide` that does nothing (the panel hidden or already closing) leaves them to finish.
- **Stopped part way**: anything that ends the panel's tween (BetterBags' `OnHidden` stops it, `next/panel.lua:5498`:
  Escape, a design switch's `Deactivate` :5536-5541; a reopen mid-close replacing it, `tween:Play` calling the old
  `onStop`; a flight, a placement) runs the taken-over `onStop`: the run is given back, the panel at full strength. A
  theme going mid-open shows the panel plainly and it still says it has shown; mid-close it closes plainly at the end.
- **Every other theme falls straight through**: the wrappers call the originals untouched unless the theme in use has a
  herald for that phase and none of BetterBags' own engines takes the phase (`NextGlitch`, `NextShatter`, `NextSmoke`,
  `NextBeam`, `NextPaper` for an open; `NextGlitch`, `NextShatter`, `NextBats`, `NextBeam`, `NextPaper` for a close),
  as `moveIn` and `Hide` try them first.
- **Failure**: every line of this addon's own runs in `pcall`, and a lingering run's draw on the layer's driver is
  guarded by the engine, which tells the hooks (`ns.Herald.OnError`, set at install). The first failure reports once
  through the client's error handler (`geterrorhandler()`), gives back every run the hooks hold and every run lingering
  (`ns.Herald:Init`, which also stops the driver), puts every panel it was drawing at full strength, and sets `broken`:
  from then on every panel opens and closes as BetterBags has it. A BetterBags whose prototype lacks `moveIn`
  or `Hide`, or whose `NextTween` has no `tweens`, is not wrapped at all (`InstallOn` returns false). `UninstallFrom`
  takes its `OnError` off the engine too (only its own: another install's is left).

**Not available from outside BetterBags**: an Animation switch (BetterBags' `ANIMATION_OFF`, `sonata/next.lua:271-321`,
lists its own engines; a player cannot turn the herald off but by another theme), and BetterBags' `Check` looking at
the herald's numbers (it does not; `ns.Herald:Check` does, in this addon's spec, not in the client).

### Coverage

- `tools/spec/herald_spec.lua` (72): `Check` (a whole herald clean, unknown keys, Reveal and Hide, every window
  and range, flash times, numbers and pairs of the wrong kind, a place in any order, a herald with few parts, every theme
  the TOC loads: Races - Human's checks clean); the bug review's (each run's panel and `ReleasePanel`, a failing lingering
  run given back and reported once while another goes on, wrap modes on pooled textures); the second review's (a part
that is no table, windows with equal ends and ranges of one number, a failed `Begin` giving back what it took); the
theme's say, times, budget, clear times, keys; the layer; every part on it,
  unseen until drawn; the banner rolled at its rod, unrolling with the art where it lies and never stretched, the roll on
  the reveal line, whole once unrolled, the ripple and sway exactly, still at the rod, shading, the roll's scroll and
  thinning, lifting and fading away, `In`, the panel's alpha, quads the right way round, the panel's scale; the flare
  nothing before `At`, its colors and blend, the core's flash, the ring's growth and fade, rays from the core turning by
  `Spin`, each its own length and `Width` across, spread evenly, motes flying out and fading, `Gravity`, without a
  banner, without a flare; mirrored about the body's middle exactly for both phases, the art turned over; lingering to
  its clear time and the driver stopping, a theme going under it; the drawbridge flat, swinging up exactly with `Lean`
  and `Lit`, standing over the body, `Margin`, the panel fading; the portcullis dropping with gravity from its slot,
  slamming, overshooting once and bouncing once, at rest; the shake within `Shake`, dying, the drawbridge with it; dust at
  the slam, corners first, drifting out and fading; the glint; the fade and the hand-off; without a portcullis or a slam;
  pools, Release at any time, `Init`; loading without NextStyle.
- `tools/spec/herald_hooks_spec.lua` (30), on BetterBags' real backpack and bank: installed on the prototype; unfurling
  in place, unseen then shown, saying it has shown at `OpenTime`; Escape and a theme going mid-open; the drawbridge where
  it stands, hidden at `CloseTime`, the gate lingering, the panel at full strength after and where the slide leaves it; a
  reopen mid-close; a theme going mid-close; the bank mirrored; a small panel's body; a theme without a herald (never
  called), and one with BetterBags' beam (the beam runs both ways, the herald never); a theme with only an Open, and one
  with only a Close; failures as the panel opens (it slides out plainly after), as it closes and as the open ends (still
  shown), each reported once; the last close's gate given back on a reopen (herald or plain) and the banner on a close; a
  lingering run's error turning the hooks off with the driver stopped; a close mid-open fading from where it was; `Fail`
  giving back what lingers; the bank's, vendor's and guild bank's `Hide` calling the prototype's (read from BetterBags'
  files: those panels need too much of the addon to build here); a bag shown and hidden at once, and one closed before
  the banner showed it, going unseen with no gate; a part-shown bag kept as it was when its theme goes mid-close; a
  prototype lacking what it wraps; installing twice and coming off, its `OnError` with it.
- BetterBags' own checks of this addon's themes (`tools/next_theme_check/` there) pass with the TOC listing both files
  and Races - Human: Check 3/0/0, every theme on the panels 182/0/0, on whole pixels 103/0/0.

### The bug review

An independent review of `Herald.lua` and `HeraldHooks.lua` (its repro: R1 to R4). Each finding was fixed test-first.

1. **The last close's gate drew over the next open.** A close run lingers about a second after the panel hides, and
   nothing gave it back when the same panel opened (or closed) again: both drew. Now a run knows its panel and the hooks
   give back that panel's lingering runs as it opens (herald or plain) or closes. BetterBags' own beam has the same gap;
   not ours to fix.
2. **An error in a lingering run escaped every guard.** `Step` ran on the layer's driver unguarded: a theme number that
   is no number (`Slam.Shake = "2x"`, which `Check` passed) raised on every frame. Now `Step` guards each draw, gives the
   run back and reports it once (the hooks turn themselves off); `Check` checks every value's kind.
3. **Closing mid-open flashed the half-shown panel full.** The open's `onStop` puts the panel at full strength, and the
   close faded from there. Now the close fades from the alpha read before `Hide` (the banner is simply given back).
4. **Wrap modes on pooled textures** were left to a nil after the roll's `REPEAT`; now set both ways on every paint.
5. **`Fail` left lingering runs and the driver going**; now it gives them back and stops it (`ns.Herald:Init`).
6. **Tests that asserted less than they said**: the failure test's "no gate begun" could not fail (now the plain slide
   is asserted by the panel moving), "leaves its own engines" did not see the beam run (now it does, both ways), the
   key-table test was renamed to what it checks, and the missing cases were added (above).
7. A comment in `Human.lua` called the engine BetterBags'; it is this addon's.

Left as they are: the vendor and guild bank are covered by reading BetterBags' files rather than by building them (they
need far more of the addon than this harness stubs); the cascade under the banner (below).

**Round two** (a second review, of the fixes alone; its repros N1, N2). Each fixed test-first:

1. **A gate over a bag never seen** (N1): a bag shown and hidden in the same frame, closed in the banner's first 0.55 s
   or a chained bag mid-delay began a close at alpha 0, and the drawbridge and portcullis drew over nothing. Now a close
   from under 0.01 goes plainly and unseen (above).
2. **A theme going mid-close put the panel at full strength** (N2), a part-shown one flashing full; now it stays at the
   alpha the close began from.
3. **`Check` passed a part that is no table** (`Banner = true`, `Slam = 5`); now named.
4. **`Check` passed a window with equal ends**, which the engine divides by its length; windows now need the first
   earlier. Ranges (`Speed`, `Life`, `Size`, `Drift`) may be one number twice.
5. Also fixed, as they were small: a `Begin` that failed part way kept the textures it had taken (older than these
   reviews; found by its test to include the one taken just before the error, so every run now notes each texture it
   takes); `UninstallFrom` left the engine's `OnError` set (it mattered only in specs).

### Failure modes and risks

- **Depending on BetterBags' internals**: the hooks rely on `NextPanel.proto.moveIn`/`Hide` and their tween being one
  `tween:Play(self, ...)` with `onUpdate`/`onDone`, on `NextTween.tweens` and its per-frame read of the options, on
  `panel.frame`, `panel.closing`, `panel.side` and `panel:BodyRect()`. A BetterBags that renames or reshapes them
  degrades to plain opens and closes (a missing method is never wrapped; anything that throws turns the hooks off after
  one report). Something that changes behaviour without throwing (a new tween order, a moveIn that no longer ends in one
  tween, a `Hide` that plays its tween before setting `closing`) would not be caught: rerun `herald_hooks_spec.lua`
  against each BetterBags release.
- **The cascade under the banner** (above): BetterBags times it from `moveIn`'s delay.
- **Seen in game: not yet.** To check: a bag opening and closing at full size and small, chained both ways, the bank
  (does it say it has shown under the second?), a vendor and the guild bank, Escape and a reopen mid-close,
  `SetVertexOffset` on every client, the cost of a run (about 60 quads for an open with Races - Human's numbers).
