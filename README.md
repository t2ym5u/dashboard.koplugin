# dashboard.koplugin

A full-screen home screen for [KOReader](https://github.com/koreader/koreader):
pick up your book, resume your game or play today's challenge in one tap.

## Screenshot

![Dashboard](images/dashboard.png)

## Concept

One screen that answers "what do I do now?" — instead of digging through the
file browser and the Tools menu. It can open by itself when KOReader starts,
and it replaces the former **Startup Menu** plugin (`startmenu.koplugin`),
whose settings it takes over (see [Migrating from Startup Menu](#migrating-from-startup-menu)).

Designed for e-ink: no animation, black on white, thick borders, big tap
targets, one repaint per page.

## Features

- **Continue reading** — the last book you opened (title, author, progress
  bar); one tap reopens it. Hidden when there is no last book or the file is
  gone. Optionally up to two more books in progress below it, the next ones
  of your reading history (finished and on-hold books are left out).
- **Back from a game** — while the Dashboard is installed, the house at the
  top right of every game brings you back here.
- **Gesture** — the action **Dashboard** (*Gesture manager → General*)
  opens this screen from anywhere, in the file browser or while reading.
- **Resume** — the game you played most recently, with when you last played
  (in the mode you last played it: alone, or with friends).
- **Daily Challenge** — today's puzzle in one of your puzzle games. The game
  changes every day (every game of the pool once before any repeats), or you
  pin one in the settings. A ✓ shows once you have started today's challenge;
  tapping it again reopens the game without regenerating the puzzle.
- **Try a game** — a game you have never played, or once you have played
  them all, one of those you have played the least (with how many times).
  It changes every day and is drawn from every installed game, on the grid
  or not, other than the ones Resume and the Daily Challenge already offer.
  In portrait, Resume, the Daily Challenge and this card sit side by side.
  It can be turned off in the settings.
- **Game grid** — your chosen games as large tiles (2–3 columns depending on
  the screen width), grouped by category (Logic puzzles, Sudoku, Word games,
  Board games, Card & dice games, Classic puzzles, Party & quiz, Other), paged
  with ◀ ▶ or a horizontal swipe (or the page-turn keys).
- **Multiplayer tiles** — a game with a mode for several players around one
  reader (Wordle, Hangman, Boggle, Mental Math…, the ones listed again as
  "· multiplayer" under Tools → Games) can also have its own tile,
  "Wordle · multiplayer", that opens that mode directly. These tiles are
  hidden until you tick them in **Choose games** (or hold them in **All
  games**); they sit under Party & quiz. The game's own tile still opens
  the one-player game, and each tile keeps its own "last played", so
  **Last played first** sorts them apart (**Least played first** gives them
  their game's session count, which is not kept per mode).
- **All games** — every installed game, one category at a time: pick a
  category, then tap a game to play it, or hold it to add it to the grid (or
  take it off — a ✓ marks the games on it).
- **Choose games** — a full-screen list of every installed game (and every
  multiplayer mode), grouped like the grid: tap a game to show or hide it,
  ▲ ▼ to change its place.
- **Statistics** (title bar menu ☰) — the former dashboard list: reading
  history, recent games, sessions and play time per game, and quick actions
  (update plugins, back to the library).
- **Portrait and landscape** — in landscape the cards move to a left column
  and the grid takes the rest of the screen.
- **Home-button shortcut** — optionally bind the device home button (while
  reading) to open the dashboard.
- **simpleui homescreen row** — when simpleui is installed, a "Games
  (Dashboard)" module with your recent games and a suggestion.

## Settings

Open **Tools → Dashboard**:

| Setting | Description |
|---------|-------------|
| Open Dashboard | Show the dashboard now |
| Show automatically | **At KOReader launch only** (default), **Every time the file browser opens** (also after closing a book), or **Never**; plus the startup delay (0.5 / 1 / 2 s). It never opens over a book. |
| All games | Browse every installed game by category |
| Choose games | Which games the grid shows, and their order |
| Game order | **Custom order** (set in Choose games), **Last played first** or **Least played first** (never played games first, then the fewest sessions); **Group by category** on/off |
| Daily Challenge game | **Automatic** (a different game every day) or one game of your choice |
| Books in progress shown | **1** (default), **2** or **3**: the last book, then the next books in progress of your reading history |
| Suggest a game to try | Show the **Try a game** card (on by default) |
| Home button → Dashboard | While reading, the home button opens the dashboard |

Which games show by default: Sudoku, 2048, Minesweeper and Mastermind plus
your six most recently played games — until you change anything in **Choose
games**, which then fixes the list. A game installed later is hidden unless
it is one of those defaults. Multiplayer tiles are never added on their own:
you pick them.

The Daily Challenge is always a one-player puzzle: it opens the game's own
mode, never the multiplayer one.

The Daily Challenge is drawn from every installed game that has a daily mode
(the ones with **Daily Challenge** in their own menu). Once you have chosen
your games in **Choose games**, it is drawn from the ones on your dashboard
that have a daily mode instead; if none of them has one, from every installed
game that does. Either way it is the same game all day, and every game of the
pool comes up once before any repeats.

## Migrating from Startup Menu

Startup Menu is retired: its features are part of the dashboard. On its first
start, this version reads `settings/startmenu.lua` once (without changing it):

- the games you had ticked in Startup Menu become the games on the dashboard
  (unless you had already chosen games in the dashboard);
- if you had switched Startup Menu's prompt off — and had not turned on the
  dashboard's own "Show at startup" — the dashboard does not open by itself
  either; otherwise it opens at KOReader launch.

The dashboard's former "Show at startup" checkbox is carried over the same
way (on → at launch, off → never). After that, uninstall Startup Menu, or both
will appear at startup.

## Installation

1. Download `dashboard.koplugin.zip` from the [latest release](../../releases/latest).
2. Extract into the `plugins/` folder of your KOReader data directory.
3. Restart KOReader.

## License

GPL-3.0 — see [LICENSE](LICENSE).
