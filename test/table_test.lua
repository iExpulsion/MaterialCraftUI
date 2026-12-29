-- S.Table: column layout (stretching, hidden columns, header widths), items, sorting, selection and scrolling, and
-- its contents sitting inside the skin's well border.
local S = NS.Style
local function cell() return "" end

-- With no column marked stretch, the first (the primary one) takes the spare width; hiding a column gives it its
-- width too, and the last shown column keeps the scroll bar inset. Showing it again restores the layout.
local t = S.Table.New(UIParent, nil, 300, 200, { columns = {
	{ key = "a", width = 100 }, { key = "b", width = 50 }, { key = "c", width = 60 },
}, cell = cell })
local a, b, c = t.columns[1], t.columns[2], t.columns[3]
MOCK.check("first column stretches", a.width == 188 and b.x == 188 and c.x == 238 and c.width == 60 and c.barInset ~= nil)
t:SetColumnShown("c", false)
MOCK.check("hidden column gives its width away", c.hidden and a.width == 248 and b.width == 50 and b.barInset ~= nil
	and c.barInset == nil)
t:SetColumnShown("c", true)
MOCK.check("shown again", not c.hidden and a.width == 188 and b.barInset == nil and c.width == 60 and a.x == 0)

-- Cells keep to one line: text too long for its column is cut rather than wrapped inside the row.
local makeText, wraps = S.Text, {}
S.Text = function(...)
	local fs = makeText(...)
	fs.SetWordWrap = function(self, on) wraps[self] = on end
	return fs
end
local w = S.Table.New(UIParent, nil, 300, 200, { columns = { { key = "a", width = 100 }, { key = "b", width = 50 } },
	cell = cell })
S.Text = makeText
MOCK.check("cells don't wrap", wraps[w.rows[1].cells[1]] == false and wraps[w.rows[1].cells[2]] == false)

-- A column marked stretch takes the spare width instead of the first.
local s = S.Table.New(UIParent, nil, 300, 200, { columns = {
	{ key = "a", width = 100 }, { key = "b", width = 50, stretch = true }, { key = "c", width = 60 },
}, cell = cell })
local sa, sb, sc = s.columns[1], s.columns[2], s.columns[3]
MOCK.check("stretch column takes the spare width", sa.width == 100 and sb.width == 138 and sc.x == 238
	and sc.width == 60 and sc.barInset ~= nil)
s:SetColumnShown("c", false)
MOCK.check("a hidden column's width goes to the stretch column", sa.width == 100 and sb.width == 198
	and sb.barInset ~= nil)

-- A column too narrow for its header (mock labels measure 60px) widens to fit it, scroll bar gap included, and
-- the stretch column gives up the difference.
local h = S.Table.New(UIParent, nil, 300, 200, { columns = {
	{ key = "a", label = "Item", width = 100, stretch = true }, { key = "b", label = "Sources", width = 50 },
}, cell = cell })
local ha, hb = h.columns[1], h.columns[2]
MOCK.check("narrow column fits its header", hb.width == 60 + 24 + 10 and ha.width == 298 - hb.width)
-- A header's label fits beside the sort arrow on its right.
local hh = h.headers[2]
MOCK.check("header label leaves room for the arrow", hh.label.point[1] == "RIGHT" and hh.label.point[2] == -16 - 10)

-- Items fill the rows with each cell's text and color; rows past the items hide; an empty list shows its text.
local items = { { n = "One" }, { n = "Two" }, { n = "Three" } }
local list = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 } },
	cell = function(item) return item.n, S.colors.muted end,
	isSelected = function(item) return item.n == "Two" end,
})
MOCK.check("rows fit the height", list.visible == math.floor((140 - 2 - 23) / 20))
list:SetItems(items)
MOCK.check("cells filled", list.rows[1].cells[1].text == "One" and list.rows[1].shown and not list.rows[4].shown)
MOCK.check("selection shown", list.rows[2].selectedTex.shown and not list.rows[1].selectedTex.shown)
list:SetItems({}, "Nothing Here")
MOCK.check("empty text", list.empty.text == "Nothing Here")

-- Scrolling moves the window over the items and stops at the last full page.
local many = {}
for i = 1, 10 do many[i] = { n = "Item " .. i } end
list:SetItems(many)
list:ScrollTo(100)
MOCK.check("scroll clamps", list.offset == 10 - list.visible and list.rows[1].cells[1].text == "Item " .. (list.offset + 1))

-- Clicking a header sorts by it, again reverses it, and reports the change.
local sorted
local byName = S.Table.New(UIParent, nil, 300, 100, {
	columns = { { key = "n", label = "Name", width = 100 } }, cell = cell,
	onSort = function(key, desc) sorted = { key, desc } end,
})
byName.headers[1].scripts.OnClick(byName.headers[1])
MOCK.check("sorts", sorted[1] == "n" and sorted[2] == false and byName.headers[1].arrow.shown)
byName.headers[1].scripts.OnClick(byName.headers[1])
MOCK.check("reverses", sorted[2] == true)

-- In a skin with a framed well, the contents sit inside its border and the columns share what's left.
LOAD("Skins/Classic/Skin.lua")
S.UseSkin("classic")
local framed = S.Table.New(UIParent, nil, 300, 200, { columns = { { key = "a", width = 100 } }, cell = cell })
local inset = 1 + S.metrics.wellInset
MOCK.check("inside the well border", framed.content.point[1] == "BOTTOMRIGHT" and framed.content.point[2] == -inset
	and framed.columns[1].width == 300 - 2 * inset
	and framed.frame.backdrop.edgeFile:find("Tooltip"))
S.UseSkin("material")

-- A plain list has no well frame and no header: its rows start at the top and fill the whole width.
local plain = S.Table.New(UIParent, nil, 200, 100, { plain = true, columns = { { key = "a", label = "", width = 50 } }, cell = cell })
MOCK.check("plain list", plain.frame.backdrop == nil and plain.bodyTop == 0 and plain.columns[1].width == 200
	and not plain.headers[1].shown and plain.visible == 5)

-- Dragging rows to reorder, through S.Reorder: the drop gap under the cursor, the dimmed row and drop line, edge
-- scrolling, and the move reported on release.
local moved
local drag = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 } },
	cell = function(item) return item.n end,
	onClick = function(item) moved = { click = item.n } end,
	onMove = function(from, to) moved = { from, to } end,
})
local dragItems = {}
for i = 1, 10 do dragItems[i] = { n = "Item " .. i } end
drag:SetItems(dragItems)
-- the mock has no layout, so the rows and the body get the places the client would give them
local TOP = 400
for i, row in ipairs(drag.rows) do
	row.GetTop = function() return TOP - drag.bodyTop - (i - 1) * drag.rowH end
	row.GetBottom = function() return TOP - drag.bodyTop - i * drag.rowH end
end
drag.content.GetTop = function() return TOP end
drag.content.GetBottom = function() return TOP - drag.bodyTop - drag.visible * drag.rowH end
local layer = drag.reorder.layer
local function cursorAt(gap) MOCK.cursorY = TOP - drag.bodyTop - gap * drag.rowH end
local function update() layer.scripts.OnUpdate(layer, 0) end
local function release()
	MOCK.mouseDown = false
	update()
end
-- a table without onMove has no reorder and its rows don't drag
MOCK.check("no drag without onMove", list.reorder == nil and list.rows[1].scripts.OnDragStart == nil)

-- Dragging the second row below the fourth moves it to index 4, dims it while held and shows the drop line.
MOCK.mouseDown = true
cursorAt(1)
drag.rows[2].scripts.OnDragStart(drag.rows[2])
MOCK.check("drag starts on the row", drag.reorder.from == 2 and drag.rows[2].alpha == 0.4 and drag.reorder.ghost.shown
	and drag.reorder.ghost.text.text == "Item 2")
update()
MOCK.check("no line where the row already is", not drag.reorder.line.shown and drag.rows[1].alpha == 1)
cursorAt(4)
update()
local point = drag.reorder.line.point
MOCK.check("drop line on top of the fifth row", drag.reorder.line.shown and point[2] == drag.rows[5] and point[3] == "TOPRIGHT")
release()
MOCK.check("moved down", moved[1] == 2 and moved[2] == 4 and not drag.reorder.from and not layer.shown
	and drag.rows[2].alpha == 1)
-- The release that ends a drag doesn't also click the row.
moved = nil
drag.rows[2].scripts.OnClick(drag.rows[2], "LeftButton")
MOCK.check("drop isn't a click", moved == nil)
MOCK.time = MOCK.time + 1
drag.rows[2].scripts.OnClick(drag.rows[2], "LeftButton")
MOCK.check("later clicks still select", moved and moved.click == "Item 2")

-- Dragging up to the top gap moves to index 1; letting go where it started reports nothing.
MOCK.mouseDown = true
drag.rows[3].scripts.OnDragStart(drag.rows[3])
cursorAt(0.2)
update()
release()
MOCK.check("moved to the top", moved[1] == 3 and moved[2] == 1)
moved = nil
MOCK.mouseDown = true
drag.rows[3].scripts.OnDragStart(drag.rows[3])
cursorAt(2.6)
update()
release()
MOCK.check("dropping in place reports nothing", moved == nil)

-- Holding at the bottom edge scrolls down a row at a time, and the drop can reach the end of the list.
MOCK.mouseDown = true
drag.rows[1].scripts.OnDragStart(drag.rows[1])
for _ = 1, 20 do
	MOCK.time = MOCK.time + 1
	MOCK.cursorY = drag.content.GetBottom() + 2
	update()
end
MOCK.check("edge scrolls to the end", drag.offset == 10 - drag.visible and drag.reorder.slot == 10)
release()
MOCK.check("moved to the bottom", moved[1] == 1 and moved[2] == 10)

-- Hiding the table mid-drag cancels it without a move.
moved = nil
MOCK.mouseDown = true
drag.rows[1].scripts.OnDragStart(drag.rows[1])
layer.scripts.OnHide(layer)
MOCK.check("hiding cancels", moved == nil and not drag.reorder.from and not drag.reorder.ghost.shown)

-- Group header rows don't drag.
local tipped, clickedItem = {}, {}
local grouped = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 } }, cell = cell,
	header = function(item) return item.group end, onMove = function() end,
	tooltip = function(_, item) tipped[#tipped + 1] = item end,
	onClick = function(item) clickedItem[#clickedItem + 1] = item end,
})
grouped:SetItems({ { group = "Group" }, { n = "A" } })
grouped.rows[1].scripts.OnDragStart(grouped.rows[1])
MOCK.check("headers don't drag", grouped.reorder.from == nil and grouped.rows[2].moveIndex == 2)
MOCK.mouseDown, MOCK.cursorY = false, nil
-- Header rows get no tooltip and no clicks; item rows below them get both
for i = 1, 2 do
	grouped.rows[i].scripts.OnEnter(grouped.rows[i])
	grouped.rows[i].scripts.OnClick(grouped.rows[i], "LeftButton")
end
MOCK.check("headers have no tooltip or click", #tipped == 1 and tipped[1].n == "A"
	and #clickedItem == 1 and clickedItem[1].n == "A", #tipped .. "/" .. #clickedItem)

-- With headerClicks, header rows get their tooltip and click too, so a group can collapse
local headTips, headClicks = {}, {}
local collapsing = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 } }, cell = cell, headerClicks = true,
	header = function(item) return item.group end,
	tooltip = function(_, item) headTips[#headTips + 1] = item end,
	onClick = function(item) headClicks[#headClicks + 1] = item end,
})
collapsing:SetItems({ { group = "Group" }, { n = "A" } })
collapsing.rows[1].scripts.OnEnter(collapsing.rows[1])
collapsing.rows[1].scripts.OnClick(collapsing.rows[1], "LeftButton")
MOCK.check("headerClicks gives headers a tooltip and click", #headTips == 1 and headTips[1].group == "Group"
	and #headClicks == 1 and headClicks[1].group == "Group", #headTips .. "/" .. #headClicks)

-- A grip is two columns of three 2px dots in the muted color, and SetColor recolors every dot.
local grip = S.Grip(UIParent)
MOCK.check("grip dots", #grip.dots == 6 and grip.width == 6 and grip.height == 12 and grip.dots[6].point[2] == 4
	and grip.dots[6].point[3] == -10 and grip.dots[1].vertex[1] == S.colors.muted[1])
grip:SetColor(S.colors.text)
MOCK.check("grip recolors", grip.dots[4].vertex[1] == S.colors.text[1])

-- Sticky headers: once a group's header scrolls off, the top row shows it (with a rule under it) over the group's
-- rows; a header that's already on top, or a table without the option, draws as usual.
local grouped = {}
for g = 1, 3 do
	grouped[#grouped + 1] = { head = "Group " .. g }
	for i = 1, 5 do grouped[#grouped + 1] = { n = g .. "-" .. i } end
end
local function groupedTable(sticky)
	local t = S.Table.New(UIParent, nil, 300, 140, {
		columns = { { key = "n", label = "Name", width = 100 } },
		cell = function(item) return item.n end,
		header = function(item) return item.head end,
		stickyHeaders = sticky,
	})
	t:SetItems(grouped)
	return t
end
local sticky = groupedTable(true)
-- at the top, the first row is the group's own header
MOCK.check("own header on top", sticky.rows[1].headerText.text == "Group 1" and not sticky.rows[1].stickyRule.shown
	and sticky.rows[2].cells[1].text == "1-1")
sticky:ScrollTo(3)
-- scrolled into a group, the top row holds its header and the rows below go on with the group
MOCK.check("header held on top", sticky.rows[1].headerText.shown and sticky.rows[1].headerText.text == "Group 1"
	and sticky.rows[1].item == grouped[1] and sticky.rows[1].stickyRule.shown and sticky.rows[1].moveIndex == nil
	and sticky.rows[2].cells[1].text == "1-4")
sticky:ScrollTo(6)
-- the next header reaching the top replaces it
MOCK.check("next header takes over", sticky.rows[1].headerText.text == "Group 2" and not sticky.rows[1].stickyRule.shown)
sticky:ScrollTo(8)
MOCK.check("second group held", sticky.rows[1].headerText.text == "Group 2" and sticky.rows[2].cells[1].text == "2-3")
-- without the option the top row is just the next item
local loose = groupedTable(false)
loose:ScrollTo(3)
MOCK.check("no sticky without the option", not loose.rows[1].headerText.shown and loose.rows[1].cells[1].text == "1-3"
	and loose.rows[1].stickyRule == nil)

-- Header colors: a group header takes its color on the label and a rule under it; one without a color keeps the
-- heading color and no rule; the theme's group hues are there to use.
local colored = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 } },
	cell = function(item) return item.n end,
	header = function(item) return item.head end,
	headerColor = function(item) return item.head == "Group 1" and S.colors.red or nil end,
})
colored:SetItems(grouped)
local r1 = colored.rows[1]
MOCK.check("theme has group hues", S.colors.red and S.colors.blue and S.colors.green and S.colors.yellow)
MOCK.check("colored header", r1.headerText.color[1] == S.colors.red[1] and r1.headerRule.shown
	and r1.headerRule.vertex[1] == S.colors.red[1])
colored:ScrollTo(6)
MOCK.check("uncolored header", colored.rows[1].headerText.color[1] == S.colors.heading[1]
	and not colored.rows[1].headerRule.shown)
-- a table without headerColor makes no rules
MOCK.check("no rules without the option", sticky.rows[1].headerRule == nil)

-- A column marked check shows a checkbox on each row checked() gives a state for, none where it gives nil, and none
-- on group headers or past the items; clicking one reports its item and column, and hiding the column hides them.
local toggled = {}
local boxed = S.Table.New(UIParent, nil, 300, 140, {
	columns = { { key = "n", label = "Name", width = 100 },
		{ key = "ask", label = "Ask", width = 40, check = true, checkTooltip = "Ask them." } },
	cell = function(item) return item.n end,
	header = function(item) return item.head end,
	checked = function(item) return item.ask end,
	onCheck = function(item, key) toggled[#toggled + 1] = item.n .. ":" .. key end,
})
boxed:SetItems({ { head = "Group" }, { n = "On", ask = true }, { n = "Off", ask = false }, { n = "None" } })
local box2, box3 = boxed.rows[2].checks[2], boxed.rows[3].checks[2]
MOCK.check("checkbox states", box2.shown and box2.on and box3.shown and not box3.on)
MOCK.check("no box where checked is nil, on headers or empty rows", not boxed.rows[4].checks[2].shown
	and not boxed.rows[1].checks[2].shown and not boxed.rows[5].checks[2].shown)
MOCK.check("check column has no text", boxed.rows[2].cells[2].text == "" and boxed.rows[2].cells[1].text == "On")
MOCK.check("box sits in its column", box2.point[1] == "LEFT" and box2.point[4] == boxed.columns[2].x + 6
	and box2.tooltipText == "Ask them.")
box3.scripts.OnClick(box3)
MOCK.check("click reports item and column", toggled[1] == "Off:ask")
boxed:SetColumnShown("ask", false)
MOCK.check("hidden column hides its boxes", not box2.shown)
boxed:SetColumnShown("ask", true)
MOCK.check("shown again", box2.shown)

-- Group headers with an arrow and a count, and rows indented under another: the arrow points right when the group is
-- folded, the count sits on the right, and an indent moves the checkbox, icon and name together.
local folded = {}
local tree = S.Table.New(UIParent, nil, 300, 200, {
	columns = { { key = "on", label = "", width = 26, sortable = false, check = true },
		{ key = "n", label = "Name", width = 100, stretch = true, sortable = false },
		{ key = "r", label = "Rank", width = 90, justify = "RIGHT", sortable = false } },
	cell = function(item, key) return key == "n" and item.n or "" end,
	icons = true, icon = function(item) return item.tex end,
	header = function(item) return item.head end,
	headerStatus = function(item) return item.count end,
	collapsed = function(item) return folded[item.head] end,
	indent = function(item) return item.indent end,
	checked = function(item) return item.on end,
})
local treeItems = { { head = "Group", count = "1 / 2" }, { n = "Set" }, { n = "In Set", tex = "x", on = true, indent = 12 },
	{ n = "Loose", tex = "x", on = false } }
tree:SetItems(treeItems)
local nameX = tree.columns[2].x + 6
MOCK.check("header count and open arrow", tree.rows[1].headerStatus.shown and tree.rows[1].headerStatus.text == "1 / 2"
	and tree.rows[1].fold.shown and #tree.rows[1].fold.coords == 4)
MOCK.check("no count or arrow on rows", not tree.rows[2].headerStatus.shown and not tree.rows[2].fold.shown)
MOCK.check("no icon, name at the icon's place", tree.rows[2].cells[2].point[4] == nameX and not tree.rows[2].icon.shown)
MOCK.check("indent moves box, icon and name", tree.rows[3].checks[1].point[4] == 6 + 12
	and tree.rows[3].icon.point[4] == nameX + 12 and tree.rows[3].cells[2].point[4] == nameX + 12 + 20)
MOCK.check("no indent", tree.rows[4].checks[1].point[4] == 6 and tree.rows[4].cells[2].point[4] == nameX + 20)
-- a label in a column that can't sort ends where its cells do
MOCK.check("unsortable label inset", tree.headers[3].label.point[2] == -6 - 10 and tree.headers[2].label.point[2] == -6)
folded.Group = true
tree:SetItems({ treeItems[1] })
MOCK.check("folded arrow", tree.rows[1].fold.shown and #tree.rows[1].fold.coords == 8)
-- a redraw reuses its rows: moving a row out of the indent puts it back
tree:SetItems({ treeItems[4], treeItems[4], treeItems[4] })
MOCK.check("indent undone", tree.rows[3].checks[1].point[4] == 6 and not tree.rows[1].fold.shown)
