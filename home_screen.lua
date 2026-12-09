-- home_screen.lua -- the full-screen dashboard.
--
--   title bar  (menu | Dashboard [page x/y] | close)
--   Continue reading: <book>            -- hidden when there is no last book
--   <book> · 42 %                       -- the other books in progress, if shown
--   Resume | Daily Challenge | Try       -- each hidden when it has nothing
--   game grid, by category, paged
--   footer: < | All games | Choose games | >   (Statistics: title-bar menu)
--
-- Landscape moves the cards into a left column and gives the grid the rest.
-- E-ink first: no animation, black on white, thick borders, every target at
-- least a finger wide; a page flip rebuilds the widgets and repaints once.
--
-- The screen owns no data: `dash` (the Dashboard plugin instance) builds the
-- model on every rebuild (dash:buildModel()) and performs every action.

local Blitbuffer      = require("ffi/blitbuffer")
local Button          = require("ui/widget/button")
local ButtonDialog    = require("ui/widget/buttondialog")
local Device          = require("device")
local Font            = require("ui/font")
local Geom            = require("ui/geometry")
local GestureRange    = require("ui/gesturerange")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local HorizontalSpan  = require("ui/widget/horizontalspan")
local InputContainer  = require("ui/widget/container/inputcontainer")
local LeftContainer   = require("ui/widget/container/leftcontainer")
local ProgressWidget  = require("ui/widget/progresswidget")
local Size            = require("ui/size")
local TextBoxWidget   = require("ui/widget/textboxwidget")
local TextWidget      = require("ui/widget/textwidget")
local TitleBar        = require("ui/widget/titlebar")
local UIManager       = require("ui/uimanager")
local VerticalGroup   = require("ui/widget/verticalgroup")
local VerticalSpan    = require("ui/widget/verticalspan")
local T               = require("ffi/util").template
local _               = require("i18n")

local Screen = Device.screen

-- Loaded through main.lua's lrequire-style loader so these resolve to this
-- plugin's copies; passed in by main.lua.
local Layout, Format, Widgets
local makeCard

-- ---------------------------------------------------------------------------
-- HomeScreen
-- ---------------------------------------------------------------------------

local HomeScreen = InputContainer:extend{
    dash  = nil,  -- Dashboard plugin instance
    page  = 1,
    covers_fullscreen = true,
}

-- Font sizes (Font:getFace scales them by the screen DPI).
local SZ_CAPTION = 16
local SZ_TITLE   = 23
local SZ_DETAIL  = 17
local SZ_TILE    = 20
local SZ_HEADER  = 17

function HomeScreen.setModules(layout, format, widgets)
    Layout, Format, Widgets = layout, format, widgets
    makeCard = widgets.card
end

function HomeScreen:init()
    self.dimen = Geom:new{ x = 0, y = 0, w = Screen:getWidth(), h = Screen:getHeight() }
    if Device:hasKeys() then
        self.key_events = {
            Close    = { { Device.input.group.Back } },
            NextPage = { { Device.input.group.PgFwd } },
            PrevPage = { { Device.input.group.PgBack } },
        }
    end
    self.ges_events = {
        Swipe = { GestureRange:new{ ges = "swipe", range = function() return self.dimen end } },
    }
    self:rebuild()
end

function HomeScreen:rebuild()
    self.model = self.dash:buildModel()
    self:buildLayout()
end

function HomeScreen:isLandscape()
    return self.dimen.w > self.dimen.h
end

-- ---------------------------------------------------------------------------
-- Cards
-- ---------------------------------------------------------------------------

local function percentText(p)
    return math.floor(p * 100 + 0.5) .. "\u{202F}%"
end

function HomeScreen:bookCard(b, w)
    local detail = {}
    if b.authors and b.authors ~= "" then detail[#detail + 1] = b.authors end
    if b.percent then detail[#detail + 1] = percentText(b.percent) end
    local lines = {
        { text = _("Continue reading"), size = SZ_CAPTION },
        { text = b.title, size = SZ_TITLE, bold = true, max_lines = 2 },
    }
    if #detail > 0 then
        lines[#lines + 1] = { text = table.concat(detail, " · "), size = SZ_DETAIL }
    end
    if b.percent then
        lines[#lines + 1] = { widget = function(iw)
            return ProgressWidget:new{
                width = iw, height = Screen:scaleBySize(7),
                percentage = b.percent, margin_h = 0, margin_v = 0,
                radius = 0, bordersize = Size.border.thin,
                fillcolor = Blitbuffer.COLOR_BLACK,
            }
        end }
    end
    return makeCard(w, nil, lines, function() self.dash:openBook(b.file) end)
end

-- Another book in progress: its title, wrapping onto a second line at most
-- (the landscape column is narrow), then its progress.
function HomeScreen:smallBookCard(b, w)
    return makeCard(w, nil, {
        { widget = function(iw)
            local pct = b.percent and TextWidget:new{
                text = " · " .. percentText(b.percent), face = Widgets.face(SZ_DETAIL),
            }
            local title_w = iw - (pct and pct:getSize().w or 0)
            local title = TextBoxWidget:new{
                text = b.title, face = Widgets.face(SZ_DETAIL), bold = true, width = title_w,
            }
            if #title.vertical_string_list > 2 then
                local line_h = title.line_height_px
                title:free()
                title = TextBoxWidget:new{
                    text = b.title, face = Widgets.face(SZ_DETAIL), bold = true, width = title_w,
                    height = 2 * line_h, height_overflow_show_ellipsis = true,
                }
            elseif #title.vertical_string_list == 1 then
                -- One line: as wide as its text, so the progress follows it.
                title:free()
                title = TextWidget:new{ text = b.title, face = Widgets.face(SZ_DETAIL), bold = true }
            end
            return HorizontalGroup:new{ align = "center", title, pct }
        end },
    }, function() self.dash:openBook(b.file) end)
end

function HomeScreen:resumeCard(w, h)
    local r = self.model.resume
    -- "1 h" must not break between the number and its unit in a narrow card.
    local when = Format.reltime(r.ts):gsub(" ", "\u{00A0}")
    return makeCard(w, h, {
        { text = _("Resume"), size = SZ_CAPTION },
        { text = r.game.label, size = SZ_TITLE, bold = true, max_lines = 2 },
        { text = T(_("Last played: %1"), when), size = SZ_DETAIL, max_lines = 2 },
    }, function() self.dash:launchGame(r.game) end)
end

-- Solved (or, for a game that does not report its solves, launched) today:
-- a check mark. Started but not solved yet: "In progress". Below, the
-- streak of days with a Daily Challenge solved, while it lasts.
function HomeScreen:dailyCard(w, h)
    local d = self.model.daily
    local state
    if d.solved then
        state = "\u{2713} " .. _("Solved today")
    elseif d.done then
        state = "\u{2713} " .. _("Started today")
    elseif d.launched then
        state = _("In progress")
    else
        state = _("New puzzle today")
    end
    local lines = {
        { text = _("Daily Challenge"), size = SZ_CAPTION },
        { text = d.game.label, size = SZ_TITLE, bold = true, max_lines = 2 },
        { text = state, size = SZ_DETAIL, bold = d.done, max_lines = 2 },
    }
    if (d.streak or 0) > 0 then
        lines[#lines + 1] = { text = d.streak == 1 and _("Streak: 1 day") or T(_("Streak: %1 days"), d.streak),
                              size = SZ_DETAIL, max_lines = 2 }
    end
    return makeCard(w, h, lines, function() self.dash:launchDaily(d.game, d.launched or d.done) end)
end

-- A game never played, or one of the least played (Games.leastPlayed).
function HomeScreen:tryCard(w, h)
    local t = self.model.try
    local detail
    if t.sessions == 0 then
        detail = _("Never played")
    elseif t.sessions == 1 then
        detail = _("Played once")
    else
        detail = T(_("Played %1 times"), t.sessions)
    end
    return makeCard(w, h, {
        { text = _("Try a game"), size = SZ_CAPTION },
        { text = t.game.label, size = SZ_TITLE, bold = true, max_lines = 2 },
        { text = detail, size = SZ_DETAIL, max_lines = 2 },
    }, function() self.dash:launchGame(t.game) end)
end

-- Cards for the top of page 1 (portrait) or the side column (landscape),
-- in display order, built at width `w`. Each card is as tall as its text;
-- the portrait row of Resume / Daily Challenge / Try cards (up to three
-- side by side) shares the tallest one's height, and their detail line may
-- wrap onto a second line there.
-- The landscape column does not page: the other books in progress go in it
-- only while it has room (`max_h`, cards `vgap` apart) after the others.
function HomeScreen:buildCards(w, landscape, max_h, vgap)
    local gap = Size.span.horizontal_default
    local cards = {}
    local m = self.model
    if landscape then
        if m.books[1] then cards[#cards + 1] = self:bookCard(m.books[1], w) end
        if m.resume then cards[#cards + 1] = self:resumeCard(w) end
        if m.daily then cards[#cards + 1] = self:dailyCard(w) end
        if m.try then cards[#cards + 1] = self:tryCard(w) end
        local used = -vgap
        for _i, c in ipairs(cards) do used = used + c:getSize().h + vgap end
        for i = 2, #m.books do
            local c = self:smallBookCard(m.books[i], w)
            local h = c:getSize().h + vgap
            if used + h > max_h then c:free(); break end
            table.insert(cards, i, c)
            used = used + h
        end
        return cards
    end
    for i, b in ipairs(m.books) do
        cards[#cards + 1] = i == 1 and self:bookCard(b, w) or self:smallBookCard(b, w)
    end
    -- Resume, Daily Challenge and Try side by side, as tall as the tallest.
    local makers = {}
    if m.resume then makers[#makers + 1] = self.resumeCard end
    if m.daily then makers[#makers + 1] = self.dailyCard end
    if m.try then makers[#makers + 1] = self.tryCard end
    local n = #makers
    if n == 1 then
        cards[#cards + 1] = makers[1](self, w)
    elseif n > 1 then
        local cw = math.floor((w - (n - 1) * gap) / n)
        local h = 0
        for _i, mk in ipairs(makers) do
            local c = mk(self, cw)
            h = math.max(h, c:getSize().h)
            c:free()
        end
        local row = HorizontalGroup:new{ align = "top" }
        for i, mk in ipairs(makers) do
            if i > 1 then
                -- The last gap takes the rounding, so the row is `w` wide.
                local span = i == n and (w - n * cw - (n - 2) * gap) or gap
                row[#row + 1] = HorizontalSpan:new{ width = span }
            end
            row[#row + 1] = mk(self, cw, h)
        end
        cards[#cards + 1] = row
    end
    return cards
end

-- ---------------------------------------------------------------------------
-- Grid
-- ---------------------------------------------------------------------------

function HomeScreen:gridMetrics(w)
    local gap    = Size.span.horizontal_default
    local cols   = Layout.columns(w + gap, Screen:scaleBySize(150) + gap, 2, 3)
    local tile_w = math.floor((w - (cols - 1) * gap) / cols)
    local label_h = Screen:scaleBySize(42)
    local tile_h = label_h + 2 * (Size.padding.button + Size.border.thick)
    local header_h = Widgets.header(w, "Ay", SZ_HEADER):getSize().h
    return {
        gap = gap, cols = cols, tile_w = tile_w, label_h = label_h,
        row_h = tile_h + gap, header_h = self.model.grouped and header_h or 0,
    }
end

function HomeScreen:sectionHeader(w, label)
    return Widgets.header(w, label, SZ_HEADER)
end

function HomeScreen:tile(g, gm)
    if g.party_tile then
        return Widgets.twoLineTile{
            w = gm.tile_w, label_h = gm.label_h, size = SZ_TILE,
            line1 = g.name, line2 = g.mode_text,
            callback = function() self.dash:launchGame(g) end,
        }
    end
    return Button:new{
        text           = g.label,
        width          = gm.tile_w,
        height         = gm.label_h,
        bordersize     = Size.border.thick,
        radius         = Size.radius.button,
        padding_h      = Size.padding.default,
        text_font_size = SZ_TILE,
        -- Long names ("Mots croisés · à plusieurs") shrink a little, then
        -- wrap onto two lines, rather than lose their end to an ellipsis.
        avoid_text_truncation = true,
        callback       = function() self.dash:launchGame(g) end,
    }
end

-- The grid blocks of one page.
function HomeScreen:buildGridPage(w, gm, blocks)
    local vg = VerticalGroup:new{ align = "left" }
    local sections = self.model.sections
    for _i, b in ipairs(blocks) do
        local sec = sections[b.section]
        if sec.category then
            vg[#vg + 1] = self:sectionHeader(w, self.dash:categoryLabel(sec.category))
        end
        local row
        for i = b.first, b.last do
            local col = (i - b.first) % gm.cols
            if col == 0 then
                if row then
                    vg[#vg + 1] = row
                    vg[#vg + 1] = VerticalSpan:new{ width = gm.gap }
                end
                row = HorizontalGroup:new{ align = "top" }
            else
                row[#row + 1] = HorizontalSpan:new{ width = gm.gap }
            end
            row[#row + 1] = self:tile(sec.games[i], gm)
        end
        if row then
            vg[#vg + 1] = row
            vg[#vg + 1] = VerticalSpan:new{ width = gm.gap }
        end
    end
    return vg
end

-- Shown in place of the grid when the player shows no game at all.
function HomeScreen:emptyGrid(w)
    return makeCard(w, Screen:scaleBySize(90), {
        { text = _("No games on the dashboard yet."), size = SZ_DETAIL, bold = true },
        { text = _("Tap here to choose which games to show."), size = SZ_DETAIL, max_lines = 2 },
    }, function() self.dash:showChooseGames(self) end)
end

-- ---------------------------------------------------------------------------
-- Layout
-- ---------------------------------------------------------------------------

function HomeScreen:menuButtons()
    local items = self.dash:homeMenuItems(self)
    return function()
        local dlg
        local buttons = {}
        for _i, it in ipairs(items) do
            local cb = it.callback
            buttons[#buttons + 1] = {{ text = it.text, callback = function()
                UIManager:close(dlg)
                cb()
            end }}
        end
        dlg = ButtonDialog:new{ title = _("Dashboard"), buttons = buttons }
        UIManager:show(dlg)
    end
end

function HomeScreen:buildLayout()
    local W, H = self.dimen.w, self.dimen.h
    local landscape = self:isLandscape()
    local gutter = Size.padding.fullscreen
    local vgap = Size.padding.large
    local content_w = W - 2 * gutter

    -- Footer first: everything else is sized from the room it leaves.
    local footer = Widgets.footer(content_w, {
        { text = "\u{25C0}", weight = 0.6, enabled_func = function() return self.page > 1 end,
          callback = function() self:onPrevPage() end },
        { text = _("All games"), callback = function() self.dash:showAllGames(self) end },
        { text = _("Choose games"), callback = function() self.dash:showChooseGames(self) end },
        { text = "\u{25B6}", weight = 0.6,
          enabled_func = function() return self.page < (self.n_pages or 1) end,
          callback = function() self:onNextPage() end },
    })
    local footer_h = footer:getSize().h

    -- The title bar's height does not depend on the page count text, so a
    -- provisional one is enough to measure.
    local open_menu = self:menuButtons()
    local function titleBar(subtitle)
        return TitleBar:new{
            width            = W,
            fullscreen       = true,
            title            = _("Dashboard"),
            subtitle         = subtitle,
            with_bottom_line = true,
            left_icon        = open_menu and "appbar.menu" or nil,
            left_icon_tap_callback = open_menu,
            close_callback   = function() self:onClose() end,
        }
    end
    local tb_h = titleBar(" "):getSize().h
    local body_h = H - tb_h - footer_h - 2 * vgap

    -- Cards and grid geometry.
    local cards, grid_w, first_avail, avail
    if landscape then
        local side_w = math.floor(content_w * 0.36)
        grid_w = content_w - side_w - gutter
        cards = self:buildCards(side_w, true, body_h, vgap)
        self._side_w = side_w
        first_avail, avail = body_h, body_h
    else
        grid_w = content_w
        cards = self:buildCards(content_w, false)
        local used = 0
        for _i, c in ipairs(cards) do used = used + c:getSize().h + vgap end
        first_avail, avail = body_h - used, body_h
    end
    local gm = self:gridMetrics(grid_w)
    local secs = {}
    for i, s in ipairs(self.model.sections) do secs[i] = { count = #s.games } end
    local pages = Layout.paginate(secs, gm.cols, first_avail, avail, gm.header_h, gm.row_h)
    -- A first page with no grid on it is still a page: the cards are on it.
    self.n_pages = #pages
    self.page = Layout.clampPage(self.page, self.n_pages)

    local grid
    if #self.model.sections == 0 then
        grid = self:emptyGrid(grid_w)
    else
        grid = self:buildGridPage(grid_w, gm, pages[self.page])
    end

    local body
    if landscape then
        local side = VerticalGroup:new{ align = "left" }
        for i, c in ipairs(cards) do
            if i > 1 then side[#side + 1] = VerticalSpan:new{ width = vgap } end
            side[#side + 1] = c
        end
        body = HorizontalGroup:new{
            align = "top",
            side,
            HorizontalSpan:new{ width = gutter },
            grid,
        }
    else
        body = VerticalGroup:new{ align = "left" }
        if self.page == 1 then
            for _i, c in ipairs(cards) do
                body[#body + 1] = c
                body[#body + 1] = VerticalSpan:new{ width = vgap }
            end
        end
        body[#body + 1] = grid
    end

    -- The page line only when there are pages; the room it frees on a
    -- single page goes to the filler, so the footer stays at the bottom.
    local subtitle = self.n_pages > 1 and T(_("Page %1 of %2"), self.page, self.n_pages) or nil
    local title_bar = titleBar(subtitle)
    local filler = math.max(0, H - title_bar:getSize().h - footer_h - 2 * vgap - body:getSize().h)
    self.layout = VerticalGroup:new{
        align = "center",
        title_bar,
        VerticalSpan:new{ width = vgap },
        LeftContainer:new{
            dimen = Geom:new{ w = content_w, h = body:getSize().h },
            body,
        },
        VerticalSpan:new{ width = filler + vgap },
        footer,
    }
    self[1] = self.layout
end

function HomeScreen:paintTo(bb, x, y)
    self.dimen.x, self.dimen.y = x, y
    bb:paintRect(x, y, self.dimen.w, self.dimen.h, Blitbuffer.COLOR_WHITE)
    if self.layout then
        local lw = self.layout:getSize().w
        self.layout:paintTo(bb, x + math.floor((self.dimen.w - lw) / 2), y)
    end
end

function HomeScreen:refresh()
    self:buildLayout()
    UIManager:setDirty(self, function() return "ui", self.dimen end)
end

-- Re-read everything (after choosing games, or coming back from a sub-screen).
function HomeScreen:reload()
    self.model = self.dash:buildModel()
    self:refresh()
end

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------

function HomeScreen:onNextPage()
    if self.page < (self.n_pages or 1) then
        self.page = self.page + 1
        self:refresh()
    end
    return true
end

function HomeScreen:onPrevPage()
    if self.page > 1 then
        self.page = self.page - 1
        self:refresh()
    end
    return true
end

function HomeScreen:onSwipe(_arg, ges)
    if ges.direction == "west" then return self:onNextPage() end
    if ges.direction == "east" then return self:onPrevPage() end
end

function HomeScreen:onClose()
    UIManager:close(self, "flashui")
    return true
end

function HomeScreen:onCloseWidget()
    if self.dash then self.dash:onHomeClosed(self) end
end

-- Rotation: rebuild for the new size.
function HomeScreen:onScreenResize(dimen)
    self.dimen = Geom:new{ x = 0, y = 0, w = dimen and dimen.w or Screen:getWidth(),
                           h = dimen and dimen.h or Screen:getHeight() }
    self:refresh()
end

return HomeScreen
