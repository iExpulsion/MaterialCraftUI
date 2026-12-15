-- The style kit loaded by an addon: its addon table, font names, buttons, dropdowns, inputs, popups, colors.
local S = NS.Style

-- The kit sits on the addon table and names its fonts after the addon.
MOCK.check("kit on the addon table", S ~= nil and S.Button ~= nil)
MOCK.check("fonts named after the addon", _G.TestAddonFontSmall ~= nil and _G.TestAddonFontNormal ~= nil)

-- Counts and color text.
MOCK.check("count", S.Count(1, "item") == "1 item" and S.Count(3, "item") == "3 items")
MOCK.check("hex", S.Hex({ 1, 0, 0 }, "x") == "|cffff0000x|r")

-- A button's SetText changes its label and keeps its width; SetLabel grows it to fit.
local parent = CreateFrame("Frame")
local b = S.Button(parent, "Old", "secondary", 80)
b:SetText("New")
MOCK.check("button SetText sets the label", b.label.text == "New")

-- AddArrow gives a button a dropdown's arrow and left-aligned label.
local arrowed = S.AddArrow(S.Button(parent, "Pick", "secondary", 120))
MOCK.check("arrow added", arrowed.arrow ~= nil)

-- A dropdown lists its options and reports the pick.
local picked
local d = S.Dropdown(parent, 120, function(v) picked = v end)
d:SetOptions({ { value = 1, text = "One" }, { value = 2, text = "Two" } })
d.items[2].scripts.OnClick(d.items[2])
MOCK.check("dropdown pick", picked == 2)
d:SetText("Two")
MOCK.check("dropdown text", d.label.text == "Two")

-- Headings label the options under them: shorter than an option, dim with a rule, and not clickable.
local grouped = S.Dropdown(parent, 160, function(v) picked = v end)
grouped:SetOptions({ { heading = "On You" }, { value = "buff", text = "Buff" }, { heading = "On the Target" },
	{ value = "debuff", text = "Debuff" } })
local head, first = grouped.items[1], grouped.items[2]
MOCK.check("heading drawn", head.text.text == "On You" and head.rule and head.rule.shown
	and head:GetHeight() == S.MENU_HEADING_H and head.mouse == false)
MOCK.check("heading dim", head.text.color and head.text.color[1] == S.colors.outline[1])
MOCK.check("option after a heading", first.text.text == "Buff" and first.mouse == true
	and -first.point[5] == S.metrics.menuInset + S.MENU_HEADING_H)
MOCK.check("menu fits its headings", grouped.menu:GetHeight()
	== 2 * S.MENU_HEADING_H + 2 * S.CONTROL_H + 2 * S.metrics.menuInset)
grouped.items[4].scripts.OnClick(grouped.items[4])
MOCK.check("option under a heading picked", picked == "debuff")
-- The same menu given plain options again drops the headings' look.
grouped:SetOptions({ { value = 1, text = "One" }, { value = 2, text = "Two" } })
MOCK.check("headings cleared", not head.rule.shown and head.mouse == true and head:GetHeight() == S.CONTROL_H
	and head.text.color[1] == S.colors.text[1] and not grouped.items[3].shown)
MOCK.check("menu clamped to the screen", grouped.menu.clamped == true)

-- A menu too tall for the room below its dropdown opens in columns, each as wide as the dropdown, and no column
-- ends on a heading.
local long = S.Dropdown(UIParent, 150, function() end)
local opts = {}
for g = 1, 4 do
	opts[#opts + 1] = { heading = "Group " .. g }
	for k = 1, 5 do opts[#opts + 1] = { value = g * 10 + k, text = "Option " .. g .. k } end
end
long:SetOptions(opts)
MOCK.check("one column while closed", long.columns == 1)
long.GetBottom = function() return 300 end
long.scripts.OnClick(long)
local m = S.metrics.menuInset
MOCK.check("splits into columns", long.columns > 1 and long.menu:GetHeight() <= 300 - 2 - 8
	and long.menu:GetWidth() == 2 * m + long.columns * (150 - 2 * m) + (long.columns - 1) * m)
local endsOnHeading = false
for i = 1, #opts - 1 do
	local item, nextItem = long.items[i], long.items[i + 1]
	if item.heading and nextItem.point[4] ~= item.point[4] then endsOnHeading = true end
end
MOCK.check("no column ends on a heading", not endsOnHeading)
long.scripts.OnClick(long)
-- With room enough below, the same menu is one column.
long.GetBottom = function() return 2000 end
long.scripts.OnClick(long)
MOCK.check("one column with room", long.columns == 1 and long.menu:GetWidth() == 150)
long.scripts.OnClick(long)
-- Opened from a window scaled 1.5, the menu moves to UIParent at that scale, above dialogs: inside a scroll frame
-- it would stay in the scroll frame's layer, under the controls after it
local scaledParent = CreateFrame("Frame")
scaledParent:SetScale(1.5)
local inScroll = S.Dropdown(scaledParent, 120, function() end)
inScroll:SetOptions({ { value = 1, text = "One" } })
inScroll.scripts.OnClick(inScroll)
MOCK.check("menu out on UIParent", inScroll.menu.parent == UIParent and inScroll.menu.shown
	and math.abs(inScroll.menu:GetEffectiveScale() - 1.5) < 1e-9 and inScroll.menu.strata == "FULLSCREEN_DIALOG")

-- A menu whose items are longer than its dropdown is wide grows to fit the longest one, so no item is cut off.
-- It's measured uncut (S.TextWidth), since the client gives an anchored font string's cut-down width.
local textWidth = S.TextWidth
local widths = { ["Save Filter as Template..."] = 180, ["Attunable (Character)"] = 120, ["Fits"] = 40 }
S.TextWidth = function(text) return widths[text] or 30 end
local narrow = S.Dropdown(parent, 100, function() end)
narrow:SetOptions({ { value = 1, text = "Save Filter as Template..." }, { value = 2, text = "Load" } })
MOCK.check("menu as wide as its longest item", narrow.menu:GetWidth() == 180 + 16 + 2 * m
	and narrow.items[2]:GetWidth() == 180 + 16)

-- Hovering a dropdown whose choice is cut off shows the whole choice in a tooltip. The room is the button's width
-- less the label's insets (100 - 8 - 24): the label itself reports the width of the text it draws, as the client
-- did (a "Cognac" that fit showed the tooltip, 2026-11-28), a hair under S.TextWidth's rounded-up measure.
local tipText
local setText, show = GameTooltip.SetText, GameTooltip.Show
GameTooltip.SetText = function(_, text) tipText = text end
GameTooltip.Show = function() end
narrow:SetText("Attunable (Character)")
narrow.label.width = 67.6
narrow.scripts.OnEnter(narrow)
MOCK.check("cut-off choice in a tooltip", tipText == "Attunable (Character)")
tipText = nil
narrow:SetText("Fits")
narrow.label.width = 39.4
narrow.scripts.OnEnter(narrow)
MOCK.check("no tooltip when the choice fits", tipText == nil)
GameTooltip.SetText, GameTooltip.Show = setText, show
S.TextWidth = textWidth
-- The real measure reads an unanchored font string in the asked size.
MOCK.check("text measured", S.TextWidth("Anything") == 60 and S.TextWidth(nil, "normal") == 60)

-- A slider starts at its minimum, shows its value to its right, and SetValue sets it quietly, on a step.
local changes = {}
local sl = S.Slider(parent, 160, 50, 200, 25, function(v) changes[#changes + 1] = v end,
	function(v) return v .. "%" end)
MOCK.check("slider starts at min", sl:GetValue() == 50 and sl.valueText.text == "50%" and #changes == 0)
MOCK.check("slider value beside it", sl.valueText.point[1] == "LEFT" and sl.valueText.point[3] == "RIGHT"
	and sl.valueText.point[4] == S.GAP)
sl:SetValue(130)
MOCK.check("slider set quietly on a step", sl:GetValue() == 125 and sl.valueText.text == "125%" and #changes == 0)
-- Dragging (the client's own value change) snaps to a step and reports it once, clamped to the range.
sl.scripts.OnValueChanged(sl, 161.2)
sl.scripts.OnValueChanged(sl, 155)
MOCK.check("slider drag snaps", sl:GetValue() == 150 and #changes == 1 and changes[1] == 150)
sl.scripts.OnValueChanged(sl, 999)
MOCK.check("slider clamps", sl:GetValue() == 200 and changes[2] == 200)
-- Fractional steps come out clean.
local fine = S.Slider(parent, 120, 0, 1, 0.05)
fine.scripts.OnValueChanged(fine, 0.6000001)
MOCK.check("fractional step", fine:GetValue() == 0.6 and fine.valueText.text == "0.6")
-- Material draws a track, an accent fill up to the handle, and an accent handle that greys out when disabled.
MOCK.check("slider look", sl.track ~= nil and sl.fill.point[2] == sl:GetThumbTexture()
	and sl:GetThumbTexture().vertex[1] == S.colors.accent[1])
sl:SetEnabled(false)
MOCK.check("slider disabled", sl:GetThumbTexture().vertex[4] == S.colors.disabled[4] and sl.valueText.color[1] == S.colors.disabled[1])

-- A progress bar starts empty, fills to done / total in the accent, and turns the good color once all is done.
local pb = S.ProgressBar(parent, 120)
MOCK.check("progress starts empty", pb.height == 4 and pb:GetValue() == 0 and not pb.fill.shown)
pb:SetValue(47, 51)
MOCK.check("progress fills", pb.fill.shown and math.abs(pb.fill.width - 120 * 47 / 51) < 1e-9
	and pb.fill.vertex[1] == S.colors.accent[1])
pb:SetValue(51, 51)
MOCK.check("progress complete", pb.fill.width == 120 and pb.fill.vertex[1] == S.colors.good[1])
-- Nothing to do counts as empty, and values past the total stay inside the bar.
pb:SetValue(0, 0)
MOCK.check("progress with nothing to do", pb:GetValue() == 0 and not pb.fill.shown)
pb:SetValue(9, 3)
MOCK.check("progress clamps", pb.fill.width == 120)
-- Resizing the bar refits the fill.
pb:SetValue(1, 2)
pb:SetWidth(200)
pb.scripts.OnSizeChanged(pb)
MOCK.check("progress refits", pb.fill.width == 100)

-- A tab in Material has the accent underline only while selected, and its label brightens.
local tabB = S.Tab(CreateFrame("Button", nil, parent), "Actions")
MOCK.check("tab unselected", not tabB.underline.shown and tabB.label.color[1] == S.colors.muted[1])
tabB:SetSelected(true)
MOCK.check("tab selected", tabB.underline.shown and tabB.label.color[1] == S.colors.text[1])

-- A vertical divider in Material is the 1px divider line standing on end.
local split, splitW = S.VerticalDivider(parent)
MOCK.check("vertical divider line", splitW == 1 and split.width == 1)

-- A one-line input keeps its text; a tall one turns line breaks into spaces.
local one = S.Input(parent, nil, 100, "Search")
one:SetText("abc")
MOCK.check("input text", one:GetText() == "abc")
local tall = S.Input(parent, nil, 100, "Notes", 200, 3)
tall:SetText("a\nb")
MOCK.check("tall input flattens line breaks", tall:GetText() == "a b")
-- A tall input's edit box is pinned inside its box, so it can't size itself to its text, and placing it places the
-- box, so what's anchored below it lands below the whole box.
tall:SetPoint("TOPLEFT", parent, "TOPLEFT", 5, -5)
MOCK.check("tall input keeps its height", tall:GetHeight() == 3 * 13 + 12 and tall.box.height == 3 * 13 + 12
	and tall.box.backdrop ~= nil)
MOCK.check("tall input pinned in its box", tall.box.point[2] == parent and tall.box.point[4] == 5
	and rawget(tall, "point")[1] == "BOTTOMRIGHT" and rawget(tall, "point")[2] == tall.box)
-- Hiding and showing it takes its box along.
tall:Hide()
local hidden = not tall.box.shown
tall:Show()
MOCK.check("tall input box follows", hidden and tall.box.shown)

-- A tracked popup closes on a click outside it and its owner, like a dropdown menu.
local popup = CreateFrame("Frame")
popup.owner = CreateFrame("Button")
S.TrackPopup(popup)
popup:Show()
MOCK.mouseOver = nil
S.ClickedAway()
MOCK.check("popup closes on an outside click", not popup:IsShown())
popup:Show()
MOCK.mouseOver = popup.owner
S.ClickedAway()
MOCK.check("popup stays open on its owner", popup:IsShown())

-- Quality colors are made once per quality.
ITEM_QUALITY_COLORS = { [4] = { r = 0.6, g = 0.2, b = 0.9 } }
local epic = S.QualityColor(4)
MOCK.check("quality color", epic[1] == 0.6 and epic[4] == 1)
MOCK.check("quality color reused", S.QualityColor(4) == epic)
MOCK.check("unknown quality falls back to text", S.QualityColor(99) == S.colors.text)

-- Heirloom, which the 3.3.5 client's table leaves out, gets its link color; the client's own entry wins if present.
local heirloom = S.QualityColor(7)
MOCK.check("heirloom without a client color", math.abs(heirloom[1] - 0xe6 / 255) < 0.001 and math.abs(heirloom[3] - 0x80 / 255) < 0.001)
ITEM_QUALITY_COLORS[7] = { r = 0, g = 0.8, b = 1 }
S.SetTheme()
MOCK.check("client heirloom color wins", S.QualityColor(7)[2] == 0.8)
ITEM_QUALITY_COLORS[7] = nil

-- A section heading is a label with a rule beside it.
local label, line = S.SectionHeading(parent, "Loot", 12, -8)
MOCK.check("section heading", label.text == "Loot" and line ~= nil)

-- A theme recolors the roles it names in place, keeps colors an addon added, and reaches new buttons.
local function near(c, r, g, b) return math.abs(c[1] - r) < 0.01 and math.abs(c[2] - g) < 0.01 and math.abs(c[3] - b) < 0.01 end
local colors, defaultText = S.colors, S.colors.text
S.colors.custom = { 0, 1, 0, 1 }
S.SetTheme({ primary = "#3399ff" })
MOCK.check("theme sets the accent", near(S.colors.accent, 0.2, 0.6, 1) and near(S.colors.heading, 0.2, 0.6, 1))
MOCK.check("theme keeps the colors table", S.colors == colors and S.colors.custom ~= nil)
MOCK.check("roles left out keep the default", near(S.colors.text, defaultText[1], defaultText[2], defaultText[3]))
MOCK.check("light accent gets dark text", S.colors.onAccent[1] < 0.2 and S.colors.onAccent[3] < 0.3)
local themed = S.Button(parent, "Go", "primary", 80)
MOCK.check("primary button takes the theme", near(themed.label.color, S.colors.onAccent[1], S.colors.onAccent[2], S.colors.onAccent[3]))
MOCK.check("dark accent gets light text", (function() S.SetTheme({ primary = { 0.2, 0.1, 0.4 } }) return S.colors.onAccent[1] > 0.8 end)())
S.SetTheme({ primary = "112233", onPrimary = "ffffff" })
MOCK.check("given onPrimary is kept", near(S.colors.onAccent, 1, 1, 1))
MOCK.check("unknown role is an error", not pcall(S.SetTheme, { primry = "ff0000" }))
S.SetTheme()
MOCK.check("reset to the baseline scheme", near(S.colors.accent, 0.816, 0.737, 1))
MOCK.check("theme refreshes quality fallback", S.QualityColor(99) == S.colors.text)

-- A navigation entry with an icon puts it where the skin had the label and moves the label right of it; one
-- without has no icon.
local navParent = CreateFrame("Frame", nil, UIParent)
local plainNav = S.NavEntry(CreateFrame("Button", nil, navParent), "Page")
local iconNav = S.NavEntry(CreateFrame("Button", nil, navParent), "Page", "Interface\\Icons\\Spell_Test")
MOCK.check("nav icon placed", iconNav.icon.texture == "Interface\\Icons\\Spell_Test" and iconNav.icon.width == 18
	and plainNav.icon == nil)
MOCK.check("nav label moved past the icon", select(2, iconNav.label:GetPoint()) > select(2, iconNav.icon:GetPoint()))

-- A tooltip is plain text, or a title, a description and a warning, each on its own line and color; any part can
-- be left out. Buttons take either form.
do
	local shown, lines = GameTooltip, {}
	GameTooltip = {
		SetOwner = function() for i = #lines, 1, -1 do lines[i] = nil end end,
		SetText = function(_, text, r) lines[#lines + 1] = { text, r } end,
		AddLine = function(_, text, r) lines[#lines + 1] = { text, r } end,
		Show = function() end, Hide = function() end,
	}
	S.ShowTip(parent, nil, "Plain words.")
	MOCK.check("plain tooltip", #lines == 1 and lines[1][1] == "Plain words.")
	S.ShowTip(parent, nil, { title = "Title", text = "What it does.", warning = "Careful." })
	MOCK.check("three-part tooltip", #lines == 3 and lines[1][1] == "Title" and lines[1][2] == 1
		and lines[2][1] == "What it does." and lines[3][1] == "Careful." and lines[3][2] == S.colors.warn[1])
	S.ShowTip(parent, nil, { text = "Only a description." })
	MOCK.check("a missing title leaves no blank line", #lines == 1 and lines[1][1] == "Only a description.")
	local tipped = S.Button(parent, "Go", "secondary", 80, nil, { title = "Go", text = "Goes." })
	tipped.scripts.OnEnter(tipped)
	MOCK.check("button shows a three-part tooltip", #lines == 2 and lines[2][1] == "Goes.")
	GameTooltip = shown
end
