# thurbox-doom

DOOM in a [thurbox](https://github.com/Thurbeen/thurbox) pane: a terminal DOOM
engine, two WADs and the pane that runs them.

![DOOM in thurbox's standalone Doom pane, in the Doom theme](https://github.com/Thurbeen/thurbox-doom/releases/download/v0.8.0/demo.gif)

The demo is the pane in thurbox's built-in Doom theme: F5, then E1M1 and its
automap.

## Install

```sh
thurbox-cli mod install git+https://github.com/Thurbeen/thurbox-doom
thurbox-cli mod check
```

`thurbox-cli mod update` fetches a newer version. `RECIPE.md` tells the agent
that installs the mod what it needs and offers.

The mod carries binary game data, so install it from git as above. A bare
`thurbox-cli mod install doom` fails: bare names reach only thurbox's examples.

The pane runs a program, so it declares the `program` capability. thurbox
3.33.0 and later hold it as soon as the mod loads. On older thurbox, grant it
once: `Ctrl+,`, then `]`, then `thurbox-doom/plugins/40_doom.lua`, then `t`.
Until then the pane shows the command it would run and these steps.

## Keys

| Key | What it does |
|---|---|
| `F5` | Show or hide the Doom pane (global) |
| `Ctrl+Alt+R` | Restart the game |
| `Ctrl+Alt+X` | Stop the game |

While the pane has focus, the game gets the keys. The controls row under the
game lists them:

| Key | In the game |
|---|---|
| Arrows or `wasd` | Move |
| `f` | Fire |
| `Space` | Use |
| `r` | Run |
| `,` `.` | Strafe |
| `1`-`7` | Weapon |
| `Tab` | Automap |
| `Esc` | Menu |

Mouse: click **Doom** in the action band to open the pane.

## Settings

Set these in the Interface settings tab (`Ctrl+,`), on
`thurbox-doom/plugins/40_doom.lua`.

| Setting | Default | Meaning |
|---|---|---|
| `doom.program` | empty | The terminal DOOM to run. Empty runs the bundled `engine/bin/linux-x86_64/doom`. An absolute path is used as given; a relative one resolves inside the mod's clone. |
| `doom.wad` | `wad/doom1.wad` | The WAD, passed as the last argument. A relative path resolves inside the mod's clone. `wad/freedoom1.wad` also ships. |
| `doom.args` | `-iwad` | Arguments before the WAD, split on spaces. The bundled engine needs `-iwad`. |
| `doom.footer` | `true` | Show the controls row under the game. |

Any IWAD you own works too, such as `doom2.wad` or `plutonia.wad`.

## Remove

```sh
thurbox-cli mod remove git+https://github.com/Thurbeen/thurbox-doom
```

## Requirements

- thurbox 3.24.0 or later.
- The `program` capability, to run the engine in the pane.
- Linux x86_64 for the bundled engine. On other platforms, build one with
  `cd engine/src && make` (it writes `engine/src/doom`) and set
  `doom.program` to its path, or to any DOOM that paints text cells and reads
  keys from stdin.

## Interface

The pane knows no other mod. This is everything it reads and offers, for
anyone wiring it to something else.

Reads:

| Input | Shape |
| --- | --- |
| Setting `doom.program` | string, default empty |
| Setting `doom.wad` | string, default `wad/doom1.wad` |
| Setting `doom.args` | string, default `-iwad` |
| Setting `doom.footer` | boolean, default `true` |
| `thurbox.ui_dir` | the interface directory; paths resolve inside its `thurbox-doom/` clone |
| `thurbox.platform.os`, `.arch` | picks the bundled engine, which ships for `linux-x86_64` only |
| `thurbox.granted.program` | whether the `program` capability is granted |
| `thurbox.commands` | the error of the last `program` ask, if any |
| `thurbox.registry.keys` | the chord bound to `doom.restart`, for the hint |
| `state.released` | its own flag, set by `doom.release` |

Offers:

| Output | Shape |
| --- | --- |
| Pane | `doom`, center slot, switch mode, focusable, keys go to the game |
| Actions | `doom.open`, `doom.restart`, `doom.release` |
| Keys | F5, global, runs `doom.open`; Ctrl+Alt+R runs `doom.restart`; Ctrl+Alt+X runs `doom.release` |
| Pill | **Doom**, runs `doom.open` |
| Program | `command("program", ...)` runs the engine in a pane named `doom`, with `args` then the WAD; `doom.restart` and `doom.release` close it with `action = "close"` |
| Focus | `command("focus", { text = "doom", toggle = true })` on `doom.open` |

It writes no `store` key and exposes no file or CLI.

## Limits

- Inside thurbox the game draws with half-block text cells. Run standalone, the
  engine uses Kitty graphics or Sixel when the terminal supports them.
- When the host sends key presses without releases, as thurbox does, the
  engine infers releases from timing. Short taps and long holds are then less
  precise than in a terminal that reports releases.
- thurbox does not forward the mouse to the game. Mouse play works only when
  the engine runs standalone: `m` pauses and resumes mouse control.

To run the engine standalone from this checkout:

```sh
./engine/bin/linux-x86_64/doom -iwad wad/doom1.wad -warp 1 1
```

Add `-cells` to force the text renderer thurbox uses.

## Develop

- `bash scripts/check.sh` runs the gate: Lua syntax and formatting,
  shellcheck, the no-committed-media check, the engine and PTY input tests,
  the no-engine panel test, the isolated mod loading tests, and
  `tests/recipe.sh`: mod.toml's [agent] and RECIPE.md follow thurbox's recipe
  contract.
- Demo media live only in release assets, never in the repository.
  `bash demo/record.sh /path/outside/repo/demo.gif` re-records the demo from
  the committed state in the Doom theme and checks its size and gameplay with
  `tests/demo_media.sh`. Publish it with
  `gh release upload <tag> /path/outside/repo/demo.gif --clobber`.
- `cd engine/src && make` rebuilds the engine. `engine/README.md` has its
  provenance, checksums and changes.

## Credits

- **id Software**, for DOOM, and for releasing its source.
- **[doomgeneric](https://github.com/ozkl/doomgeneric)** by ozkl, the portable
  split that makes a frontend this small possible: six functions and a
  framebuffer.
- **[Freedoom](https://freedoom.github.io/)**, for game data anyone may ship.

## Licences

This mod is MIT (see [`LICENSE`](LICENSE)), Copyright (c) 2026 Thurbeen,
matching `Thurbeen/thurbox`.

**`engine/` is GPL-2.0**, not MIT: it is DOOM's source and a binary built from
it. [`engine/LICENSE`](engine/LICENSE) is the licence. `engine/src/` is the
corresponding source that shipping a GPL binary requires: the exact tree the
committed binary was compiled from, based on
[doomgeneric](https://github.com/ozkl/doomgeneric) at `dcb7a8d`.
`engine/src/vendor/zlib/` keeps its own zlib license.

**The WADs are game data and neither is MIT.**
[`wad/NOTICE.md`](wad/NOTICE.md) is the full statement. In short:

- `wad/doom1.wad` is id Software's shareware episode, "Knee-Deep in the Dead",
  unmodified: 4,196,020 bytes, md5 `f0cefca49926d00903cf57551d901abe`, the
  canonical v1.9 shareware WAD, extracted from `doom19s.zip` in the idgames
  archive. It ships under id's terms, not an open licence: the shareware
  episode was released for free redistribution in unmodified form.
  `wad/DOOM1-README.txt` is the README that came with it.
- `wad/freedoom1.wad` is Freedoom Phase 1, 0.13.0, sha256
  `7323bcc1…f9e703d`, verified against Freedoom's published `CHECKSUM`
  manifest. It is under Freedoom's **modified BSD** licence, whose terms
  require `wad/COPYING.txt` and `wad/CREDITS.txt` to travel with it, and
  `wad/CREDITS-MUSIC.txt` stays with them. Removing them would break those
  terms.

So: MIT for the pane, GPL-2.0 for the engine, and for the data one open licence
and one permission. A commercial WAD you supply yourself is your own affair.
