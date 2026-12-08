# doom

DOOM in a thurbox pane: a terminal engine, two WADs and the pane that runs them.

## What you see

A focusable `doom` pane in the center slot, in switch mode, that runs the
game. A controls row sits under it. `F5` shows or hides it from anywhere, and
the **Doom** pill in the action band opens it too. While the pane has focus,
the game gets the keys.

## Interface

- Reads: the settings `doom.program` (string, default empty: the bundled
  engine), `doom.wad` (string, default `wad/doom1.wad`), `doom.args` (string,
  default `-iwad`) and `doom.footer` (boolean, default `true`).
  `thurbox.ui_dir` (relative paths resolve inside its `thurbox-doom/` clone),
  `thurbox.platform.os` and `.arch` (to pick the bundled engine),
  `thurbox.granted.program`, `thurbox.commands` (the error of the last
  program ask) and `thurbox.registry.keys` (the chord bound to
  `doom.restart`).
- Runs: the engine, `engine/bin/linux-x86_64/doom -iwad wad/doom1.wad` from
  the clone unless `doom.program` names another, in a program pane named
  `doom`. It declares the `program` capability for that.
- Exposes: no `store` key, no `user.*` event and no file. Its settings are the
  four above. Its actions are `doom.open`, `doom.restart` and `doom.release`.
- Keys: `f5` runs `doom.open` (global). `ctrl+alt+r` restarts the game and
  `ctrl+alt+x` stops it (while focused).

## Setup

1. Run `thurbox-cli mod check`.
2. On thurbox older than 3.33.0, grant the `program` capability: `Ctrl+,`,
   then `]`, select `thurbox-doom/plugins/40_doom.lua`, press `t`, then `t`
   again to confirm. A `mod update` that changes that file needs the grant
   again. From 3.33.0 the mod holds it as soon as it loads.
3. On any machine but Linux x86_64, build the engine with
   `cd engine/src && make` inside the clone (it needs `make` and a C
   compiler, and writes `engine/src/doom`), then set `doom.program` to
   `engine/src/doom`, or to the path of any DOOM that paints text cells and
   reads keys from stdin.

## Integration

This mod provides no topic and accepts none.

## Watch out

- Install it only with `git+https://github.com/Thurbeen/thurbox-doom`. The
  clone holds a 1.5 MB engine binary and over 30 MB of WADs, and runs that
  binary once the pane opens. A bare `thurbox-cli mod install doom` fails.
- The bundled engine is for Linux x86_64 only. Elsewhere the pane says so
  until `doom.program` is set.
- The WADs are not MIT: `wad/NOTICE.md` gives their terms, and `engine/` is
  GPL-2.0.
- Another mod may claim `F5`. `mod check` names a clash.

## Remove

`mod remove` deletes the clone, the engine you built in it included. Clear
any `doom.*` setting you changed, if the user wants it gone: they stay
under `settings` in `ui.json` after the mod is removed.

## Done when

`thurbox-cli mod check` exits 0, and `F5` shows the game running in the pane.
