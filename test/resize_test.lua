-- Resizing: S.Flex sharing out room in rows and columns, tables and lists taking a new size, and the corner a window
-- is resized by.
local S = NS.Style
local check = MOCK.check

local function region(w, h)
	local f = CreateFrame("Frame")
	f:SetSize(w, h)
	f:Show()
	return f
end
local function at(f, x, y, w, h)
	return f.point[4] == x and f.point[5] == -y and f.width == w and f.height == h
end

-- A row gives fixed items their size and the rest its shares, two to one, and fills its height.
local host = region(300, 100)
local a, b, c = region(1, 1), region(1, 1), region(1, 1)
local flex = S.Flex({ gap = 10, pad = 5 })
flex:Add(a, { size = 60 })
flex:Add(b, { share = 2 })
flex:Add(c, { share = 1 })
flex:Fill(host, 300, 100)
check("fixed and shared lengths", at(a, 5, 5, 60, 90) and at(b, 75, 5, 140, 90) and at(c, 225, 5, 70, 90))

-- It follows its frame's size, and odd units go to the first item that shares.
host.scripts.OnSizeChanged(host, 331, 120)
check("follows the frame", at(b, 75, 5, 161, 110) and at(c, 246, 5, 80, 110))
-- The zeros a frame reports before its first layout change nothing.
host.scripts.OnSizeChanged(host, 0, 0)
check("zero size ignored", flex.width == 331 and b.width == 161)

-- A hidden item gives up its room and its gap.
a:Hide()
flex:Layout()
check("hidden items take no room", at(b, 5, 5, 208, 110) and c.width == 103)
a:Show()

-- An item isn't squeezed under its minimum; the others share what's left.
local least = S.Flex({ gap = 0 })
least:Add(b, { share = 1 })
least:Add(c, { share = 1, min = 150 })
least:Fill(region(200, 20), 200, 20)
check("minimum kept", b.width == 50 and c.width == 150)
-- With no room at all, lengths stop at zero rather than going below it.
least:SetSize(100, 20)
check("never below zero", b.width == 0 and c.width == 150)

-- A column, with an item at its own height, a space, a nested row, and items kept to their own size across it.
local name, search, button = region(80, 14), region(120, 24), region(90, 24)
local bar = S.Flex({ gap = 8 })
bar:Add(name, { align = "center" })
bar:Add(nil, { share = 1 })
bar:Add(button, { align = "end" })
local page = S.Flex({ column = true, gap = 8, pad = 12 })
page:Add(search, { align = "start" })
page:Add(b, { share = 1 })
page:Add(bar, { size = 30 })
page:Fill(region(424, 200), 424, 200)
check("own size kept", at(search, 12, 12, 120, 24))
check("column share", at(b, 12, 44, 400, 106))
check("nested row", at(name, 12, 166, 80, 14) and at(button, 322, 164, 90, 24))

-- A table grows into more rows and its stretch column takes the width; shrinking hides rows and reuses them.
local items = {}
for i = 1, 30 do items[i] = { n = "Item " .. i } end
local function cell(item, key) return key == "n" and item.n or "x" end
local t = S.Table.New(UIParent, nil, 300, 125, { columns = { { key = "n", width = 100, stretch = true }, { key = "b", width = 70 } },
	cell = cell })
t:SetItems(items)
check("rows before", t.visible == 5 and #t.rows == 5)
t:SetSize(400, 225)
check("grows", t.visible == 10 and t.rows[10].shown and t.rows[10].cells[1].text == "Item 10" and t.columns[1].width == 328
	and t.columns[2].x == 328 and t.bar.maxValue == 20 and t.frame.width == 400)
t:SetSize(400, 125)
check("shrinks", t.visible == 5 and #t.rows == 10 and t.rows[5].shown and not t.rows[6].shown and t.bar.maxValue == 25)
-- Scrolled to the end, a taller table still ends on the last item.
t:ScrollTo(25)
t:SetSize(400, 225)
check("stays at the end", t.offset == 20 and t.rows[10].cells[1].text == "Item 30")
-- A table in a flex is sized with its rows.
local tables = S.Flex({ gap = 0 })
-- (the mock's frames start hidden, unlike the client's)
t:Show()
tables:Add(t, { share = 1 })
tables:Fill(region(300, 125), 300, 125)
check("table in a flex", t.visible == 5 and t.frame.width == 300 and t.frame.point[4] == 0)

-- A list takes a new size, its rows still using the scroll bar's gutter while the bar is hidden.
local list = S.List.New(UIParent, "ResizeTestList", 200, 100, nil, 10)
list:SetSize(260, 140)
check("list resizes", list.scroll.width == 270 and list.content.width == 270 and list.scroll.height == 140)
list.scroll.scrollRange = 40
list:SetSize(260, 90)
check("with its bar showing", list.scroll.width == 260 and list.scroll.height == 90)

-- Laying out makes no garbage, so a drag doesn't either.
host.scripts.OnSizeChanged(host, 300, 100)
for _, r in ipairs({ a, b, c }) do r.SetPoint = function() end end
collectgarbage()
collectgarbage("stop")
local before = collectgarbage("count")
for i = 1, 200 do flex:SetSize(300 + i, 100) end
local grown = collectgarbage("count") - before
collectgarbage("restart")
check("no garbage", grown < 0.1)

-- The corner drags the window between its limits, reports the size it's left at, and lets go of the client's own
-- saved spot for it.
local window = region(500, 400)
local calls = {}
for _, method in ipairs({ "SetMinResize", "SetMaxResize", "StartSizing", "StopMovingOrSizing", "SetUserPlaced" }) do
	window[method] = function(_, ...) calls[method] = { ... } end
end
local stopped, reset, started = nil, 0, 0
local sizer = S.Sizer(window, { limits = function() return 300, 200, 250, 900 end,
	onStart = function() started = started + 1 end,
	onStop = function(w, h) stopped = { w, h } end, onReset = function() reset = reset + 1 end, tooltip = "Drag" })
sizer.scripts.OnMouseDown(sizer, "LeftButton")
check("drag starts", started == 1 and calls.StartSizing[1] == "BOTTOMRIGHT" and calls.SetMinResize[1] == 300
	and calls.SetMaxResize[1] == 300 and calls.SetMaxResize[2] == 900)
window:SetSize(640.4, 480.6)
sizer.scripts.OnMouseUp(sizer, "LeftButton")
check("drag ends", stopped[1] == 640 and stopped[2] == 481 and calls.StopMovingOrSizing and calls.SetUserPlaced[1] == false)
-- Hiding the window mid-drag ends it, once.
sizer.scripts.OnMouseDown(sizer, "LeftButton")
stopped = nil
sizer.scripts.OnHide(sizer)
local ended = stopped
stopped = nil
sizer.scripts.OnMouseUp(sizer, "LeftButton")
check("hiding ends the drag", ended ~= nil and stopped == nil)
-- A right-click resets the size and starts no drag.
sizer.scripts.OnMouseDown(sizer, "RightButton")
sizer.scripts.OnMouseUp(sizer, "RightButton")
check("right-click resets", reset == 1 and started == 2)
