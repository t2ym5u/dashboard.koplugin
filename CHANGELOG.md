# Changelog

All notable changes to this project will be documented in this file.

Reconstructed from this repository's git history: each release lists the
feature and fix commits it carried. Version bumps, screenshot additions
and CI syncs are left out.

## [1.10.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.10.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: thick lines from the Display setting reach
  more boards, the board zoom keeps clue bands on every side, and board
  refreshes go through the screen.

## [1.10.0] - 2026-12-09

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.
- The Daily Challenge is marked done once today's puzzle is solved, no longer
  as soon as it is opened, for every game that reports its solves (game-common
  records, sudoku); started but not solved, the tile says "In progress". A
  game that does not report its solves keeps the old rule (done on launch).
  Reopening today's challenge still resumes it rather than dealing it again.

### Added
- A gesture action "Dashboard" (Gesture manager → General) opens the
  games' home screen from anywhere, in the file browser or while reading.
- The Daily Challenge tile shows the streak of days in a row with a Daily
  Challenge solved (in any game), while it lasts.

## [1.9.2] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.9.1] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30 (Dot, Irregular, Odd-Even and XV Sudoku, Chinese Checkers,
  Havannah, Y), so they are filed under their category even on a copy
  that does not declare it.

## [1.9.0] - 2026-12-02

### Added
- A "Try a game" card next to Resume and the Daily Challenge: a game never
  played, or one of the least played, changing every day. Settings: "Suggest
  a game to try" turns it off.
- Game order: "Least played first" -- never played games first, then the
  fewest sessions.

### Changed
- In portrait, Resume, the Daily Challenge and Try a game share one row; their
  last line may wrap onto a second line instead of being cut.

## [1.8.4] - 2026-12-01

### Fixed
- A game newer than the Dashboard's category table no longer lands under
  "Other": the Dashboard takes the category the game declares in its
  main.lua (Irregular Sudoku, Odd-Even Sudoku, Dot Sudoku, XV Sudoku,
  Chinese Checkers, Y, Havannah). The table still decides for every game it
  knows.

## [1.8.3] - 2026-11-30

### Changed
- Picks up game-common 1.22.0: grid topology and hexagon drawing for the new
  board variants, and the Daily Challenge's board of the day. No change to
  this game.

## [1.8.2] - 2026-11-26

### Changed
- Plugin Manager shows this plugin's description in French, Spanish and
  German: its translations are now in i18n_fr.lua, where the catalogue
  (manifest.json) picks them up.

## [1.8.1] - 2026-11-24

### Changed
- Picks up game-common 1.20.0: a deferred action no longer runs once the
  game is closed or a new game has started, and the game is saved a few
  seconds after a move instead of after every one, and at once on close,
  suspend or power-off.

## [1.8.0] - 2026-11-24

### Added
- Up to three books in progress (Tools → Dashboard → Books in progress
  shown: 1, 2 or 3; 1 by default, as before). The last book keeps its
  card; the next books of the reading history still being read (started,
  not finished, not on hold) follow, one compact card each with the title
  (two lines at most) and the progress. In landscape they go in the side
  column only while it has room.
- Picks up game-common 1.19.0: every game's title bar shows a house that
  goes back to the Dashboard.

## [1.7.4] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.7.3] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.7.2] - 2026-11-10

### Added
- The "Two readers" category (FR « À deux liseuses ») has its French,
  Spanish and German name in the game grid.

## [1.7.1] - 2026-11-04

### Fixed
- The tool no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.7.0] - 2026-11-04

### Added
- **Multiplayer tiles**: every installed game with a mode for several
  players (the ones listed again as "· multiplayer" / « · à plusieurs »
  under Tools → Games) can have a second tile, "Wordle · multiplayer", that
  opens that mode directly. They are hidden by default — tick them in
  **Choose games** or hold them in **All games** — and sit under Party &
  quiz. The tile shows the game's name with the mode on a second line.

### Changed
- The two tiles of such a game no longer share one "last played": the
  multiplayer tile uses the last multiplayer session, the game's own tile
  the last one-player session, so **Last played first** and **Resume**
  follow the mode actually played (Resume reopens that mode).
- A game's own tile, Resume, the Daily Challenge, the statistics page and
  the simpleui row always open the one-player mode, even right after a
  multiplayer game (the game used to remember the mode last opened).
- Long game names on tiles shrink a little, then wrap onto two lines,
  instead of being cut off with "…".
- Which games have a multiplayer mode is remembered with the daily-mode
  answer in `settings/dashboard_daily_cache.lua`; the cache from 1.6.0 is
  read again once.
- Spanish and German for "Home button → Dashboard" now use the dashboard's
  own name ("Panel", "Übersicht").
- Uses less memory: the All games and Choose games screens load when you
  open them, not when KOReader starts.

### Fixed
- "Update plugins" in the menu now starts Plugin Manager's update (it
  called a function that does not exist and did nothing).

## [1.6.0] - 2026-11-04

### Changed
- Faster first opening: to find which games have a Daily Challenge, the
  dashboard read every game's main.lua and screen.lua (about 2 MB across
  the collection, most of a second on a Kobo) each time KOReader started.
  It now remembers the answer in `settings/dashboard_daily_cache.lua` and
  only reads a game's files again when its version or those files change:
  the scan went from about 25-35 ms to about 5 ms on a desktop, and reads
  about 20 KB instead of 2 MB. The list of daily games is the same.

## [1.5.1] - 2026-11-03

### Fixed
- The new utilities (Calculator, Unit converter, Stopwatch & timer,
  Calendar, Quick reference) and Book Drop are not offered as games in the
  game grid or the recently played list.

## [1.5.0] - 2026-11-03

### Changed
- **Daily Challenge**: until you choose your games in **Choose games**, the
  automatic rotation now goes through every installed game that has a daily
  mode — one a day, each once before any repeats — instead of being Sudoku
  every day (the default dashboard games had no other daily game). A list of
  games you chose yourself, or a game pinned in the settings, is kept as it is.

## [1.4.1] - 2026-11-02

### Changed
- Picks up game-common 1.10.0: the shared Tools → Games menu also lists
  the games' new "· multiplayer" entries under Party & quiz.

## [1.4.0] - 2026-11-02

### Added
- **All games**: every installed game, one category at a time — a tile per
  category with its game count, then that category's games as tiles. Tap a
  game to play it, hold it to add it to the dashboard grid or take it off (a
  ✓ marks the ones on it). In the home screen's footer and in Tools →
  Dashboard.

### Changed
- **Statistics** moved from the footer to the title bar's menu (☰), to make
  room for **All games**.
- Categories come from game-common's `game_categories.lua`, generated from the
  fleet-wide `categories.json`: the 17 games released since 1.3.0 (Traffic
  Jam, Pass the Word, Werewolf, Gamebooks, …) were filed under "Other".
- Game names sort without regard to case or accents ("Échecs" among the e's).

## [1.3.0] - 2026-10-30

### Added
- The dashboard is now a full-screen home screen built for e-ink: **Continue
  reading** (last book, with progress), **Resume** (last game played),
  **Daily Challenge** (today's puzzle in one of your puzzle games, with a ✓
  once started today), and a paged grid of large game tiles grouped by
  category. Landscape puts the cards in a side column.
- Everything Startup Menu did: open automatically **at KOReader launch only**
  (new default), **every time the file browser opens**, or **never**; choose
  which games show. The game list is a full-screen, category-grouped
  **Choose games** screen with show/hide and ▲ ▼ ordering, plus a **Last
  played first** order and a **Group by category** switch.
- **Daily Challenge game** setting: automatic (a different game every day) or
  a fixed game.
- One-time migration of `settings/startmenu.lua` (its game list and its
  on/off switch) and of the former "Show at startup" checkbox.
- Specs for the game model (ported from Startup Menu), startup trigger,
  migration, daily pick, category grouping and paging.

### Changed
- The former dashboard list is now the **Statistics** page, reached from the
  home screen's footer.
- Game names are shown translated, and the statistics list shows game names
  rather than plugin ids.

### Fixed
- Games whose `_meta.lua` writes its name as `_([[Sudoku]])` were labelled
  with the next quoted string in the file -- their version number ("2.5.0").
  The same bug is in Startup Menu.

## [1.2.18] - 2026-10-01

### Fixed
- KOReader offered no way to delete this plugin's settings. The settings path
  was computed inline rather than stored on the instance, and `PluginLoader`
  reads `instance.settings_file` to decide whether to show "Delete plugin
  settings" at all (2026.07, PR #15240). The option simply never appeared, and
  deleting the plugin left ``dashboard.lua`` behind.

## [1.2.17] - 2026-09-30

### Fixed
- The games section was empty. Installed plugins were identified by a `name`
  field read out of their `_meta.lua` -- a field none of these plugins
  declares, and which KOReader 2026.03 (PR #15096) deprecated in favour of the
  directory name. Games are now found by directory name, and told apart from
  KOReader's own plugins by the shared library they ship. 69 games are
  discovered where 1 was before.

## [1.2.16] - 2026-09-30

### Changed
- `reltime` and `fmt_seconds` move to `format.lua`, unchanged except that
  `reltime` now takes the current time as an argument so it can be asked about
  a fixed instant.

### Added
- A spec pinning the four relative-time boundaries -- two minutes, one hour,
  one day, one week -- the rounding direction, so a row never claims more time
  has passed than actually has, and a timestamp from the future, which a device
  with a jumped clock produces.

## [1.2.15] - 2026-08-05

### Added
- Add ES and DE translations

## [1.2.14] - 2026-08-05

### Changed
- Add issue/PR templates and CONTRIBUTING.md

### Fixed
- Use English source string for _meta.lua description

## [1.2.12] - 2026-08-04

### Added
- Surface a Games row on simpleui's homescreen

## [1.2.11] - 2026-08-04

### Changed
- Symlink common/ to shared game-common

### Fixed
- Define missing local lrequire, fixes plugin load crash
- Drop deprecated name field from _meta.lua

## [1.2.6] - 2026-07-28

### Changed
- Add GPL-3.0 LICENSE
- Add README

## [1.2.3] - 2026-07-21

### Added
- Own translations locally instead of via game-common

## [1.2.1] - 2026-07-15

### Added
- Fix Device/Screen require pattern + bump to v1.2.0

### Changed
- Remove ../game-common/ fallback from package.path

### Fixed
- Vendor common/i18n.lua (missing dependency)

## [1.2.0] - 2026-07-10

### Added
- I18n + play-stats section + reltime in English — v1.2.0

## [1.1.0] - 2026-07-08

### Added
- I18n FR/EN translation + bump to 1.1.0

## [1.0.0] - 2026-07-07

### Added
- Initial Dashboard plugin v1.0.0
