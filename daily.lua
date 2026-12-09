-- daily.lua -- which game is today's Daily Challenge, and whether it is done.
--
-- Pure logic, no KOReader dependency. The puzzle itself comes from the game
-- (game-common's DailySeed seeds its generator); this only picks the game.

local Daily = {}

Daily.AUTO = "auto"

-- A day number that goes up by exactly one every local calendar day, so the
-- rotation below never skips or repeats a game at a month or year boundary
-- (year * 1000 + yday, DailySeed.today()'s value, jumps by ~635 on 1 January).
-- `t` is an os.date("*t") table; noon keeps DST shifts away from midnight.
function Daily.dayNumber(t)
    local noon = os.time{ year = t.year, month = t.month, day = t.day, hour = 12 }
    -- Days since 1970-01-01 local noon, independent of the timezone offset.
    local epoch = os.time{ year = 1970, month = 1, day = 2, hour = 12 } - 86400
    return math.floor((noon - epoch) / 86400 + 0.5)
end

-- The pool to pick from, sorted by id so the pick does not depend on the
-- filesystem's listing order:
--   * `shown` nil (the player has never chosen which games the dashboard
--     shows): every daily-capable installed game. The default shown set is
--     sudoku/2048/minesweeper/mastermind, of which only sudoku has a daily
--     mode -- drawing from it made the Daily Challenge sudoku every day.
--   * `shown` given (an explicit choice): the daily-capable games among
--     those, or every daily-capable game when none of them has a daily mode,
--     so the tile is never empty just because the player's favourites are
--     all board games.
function Daily.candidates(games, shown)
    local fav, all = {}, {}
    for _, g in ipairs(games) do
        if g.daily then
            all[#all + 1] = g
            if shown and shown(g.id) then fav[#fav + 1] = g end
        end
    end
    local pool = #fav > 0 and fav or all
    table.sort(pool, function(a, b) return a.id < b.id end)
    return pool
end

-- The `shown` filter for candidates(): nil while the player has not chosen
-- the dashboard's games (`saved_shown`, the shown_games setting, is nil), so
-- the rotation goes through every daily-capable game; `shown` once they have.
function Daily.shownFilter(saved_shown, shown)
    if saved_shown == nil then return nil end
    return shown
end

-- Today's game. `chosen` is the daily_game setting: AUTO (or nil) rotates
-- through the pool, one game a day, every game once before any repeats
-- (7919 is a prime larger than any pool, so stepping by it modulo n visits
-- every slot); a game id pins that game while it is installed and daily-
-- capable, and falls back to the rotation otherwise.
function Daily.pick(pool, day, chosen, all_games)
    if chosen and chosen ~= Daily.AUTO then
        for _, g in ipairs(all_games or pool) do
            if g.id == chosen and g.daily then return g end
        end
    end
    local n = #pool
    if n == 0 then return nil end
    return pool[(day * 7919) % n + 1]
end

-- Was today's challenge already launched (the daily_done setting, which
-- kept its name from when launching was all it recorded)? `record` is the saved
-- { day = <dayNumber>, id = <game id> }. Tied to the game too: if the player
-- pins another game after launching today's, the new one is not done.
function Daily.isDone(record, day, id)
    return type(record) == "table" and record.day == day and record.id == id
end

-- The Daily Challenge streak shown on the tile: days in a row with a Daily
-- Challenge solved, in any game (game_stats.lua's "_daily_challenge" row,
-- written by game-common's puzzle_stats.lua: { day, streak, best }). Still
-- alive the day after the last one, so it shows before today's is solved.
Daily.STATS_ROW = "_daily_challenge"

function Daily.streak(row, day)
    if type(row) ~= "table" then return 0 end
    local last, n = tonumber(row.day), tonumber(row.streak)
    if not last or not n or day - last > 1 or day < last then return 0 end
    return n
end

-- The tile's state for game `g` today. `record` is the daily_done setting
-- (launched), `stats` game_stats.lua's rows. A game that reports its solves
-- (g.solves) writes `daily_day` into its row once today's puzzle is solved;
-- for one that does not, launched is all there is to know, as before.
--   { game, launched, solved, done, streak }
function Daily.status(g, day, record, stats)
    stats = type(stats) == "table" and stats or {}
    local launched = Daily.isDone(record, day, g.id)
    local row = stats[g.id]
    local solved = type(row) == "table" and tonumber(row.daily_day) == day
    return {
        game     = g,
        launched = launched,
        solved   = solved,
        done     = solved or (launched and not g.solves),
        streak   = Daily.streak(stats[Daily.STATS_ROW], day),
    }
end

return Daily
