-- The DragonUI skin: offered only with DragonUI's art loaded and complete, its scheme and metrics, the metal window
-- with a title band that meets the title bar's rule, the popup and menu frames, red buttons, dropdowns, checkboxes,
-- sliders, scroll bars, tabs, rows, inputs, progress bars and menu headings, all drawn from DragonUI's atlas.
local S = NS.Style
local parent = CreateFrame("Frame")
local function near(a, b) return math.abs(a - b) < 1e-4 end

-- A stand-in for DragonUI's ForeverUI atlas: the real sizes of the pieces whose size matters, and every piece its
-- own texture coordinates, so a test can tell which one a texture shows.
local SIZES = {
	["ui-frame-metal-cornertopleft"] = { 95, 95 }, ["ui-frame-metal-cornertopright"] = { 95, 95 },
	["ui-frame-metal-cornerbottomleft"] = { 95, 100 }, ["ui-frame-metal-cornerbottomright"] = { 95, 100 },
	["_ui-frame-metal-edgetop"] = { 128, 95 }, ["ui-frame-diamondmetal-cornertopleft"] = { 64, 64 },
	["128-redbutton-left"] = { 114, 128 }, ["128-redbutton-right"] = { 292, 128 },
	["checkbox-minimal"] = { 30, 29 }, ["minimal_sliderbar_left"] = { 11, 17 },
	["minimal_sliderbar_button"] = { 20, 19 }, ["options_tab_left"] = { 7, 23 }, ["options_tab_active_left"] = { 7, 26 },
	["common-search-border-left"] = { 8, 20 }, ["common-dropdown-c-button-slice-left"] = { 12, 39 },
}
local count = 0
local function atlas(missing)
	return setmetatable({}, { __index = function(t, name)
		if name ~= missing then
			count = count + 1
			local size = SIZES[name] or { 20, 20 }
			local entry = { "Interface\\AddOns\\DragonUI\\Textures\\ForeverUI\\sheet", size[1], size[2], count / 1000,
				count / 1000 + 0.0005, 0, 0.5 }
			rawset(t, name, entry)
			return entry
		end
	end })
end
local function listed()
	for _, s in ipairs(S.Skins()) do
		if s.key == "dragonui" then return s end
	end
end
local function shows(tex, name)
	local a = DragonUI.ForeverAtlas[name]
	return tex.texture == a[1] and tex.coords and near(tex.coords[1], a[4])
end

-- Without DragonUI there's no skin to offer, and with a piece missing from its art neither.
LOAD("Skins/DragonUI/Skin.lua")
MOCK.check("not offered without DragonUI", listed() == nil)
DragonUI = { _dir = "Interface\\AddOns\\DragonUI\\Textures\\", ForeverAtlas = atlas("checkbox-minimal") }
LOAD("Skins/DragonUI/Skin.lua")
MOCK.check("not offered with a piece missing", listed() == nil)

-- With all its art it registers under its own label, crediting DragonUI.
DragonUI.ForeverAtlas = atlas()
LOAD("Skins/DragonUI/Skin.lua")
local entry = listed()
MOCK.check("offered with DragonUI", entry and entry.label == "DragonUI" and entry.credit:find("DragonUI"))
S.UseSkin("dragonui")
MOCK.check("scheme and metrics", S.Skin() == "dragonui" and near(S.colors.heading[2], 0.82)
	and near(S.colors.menuHeading[2], 0.82) and S.metrics.edge == 10 and S.metrics.inset == 16)

-- A window: the rock ground in whole 256-unit tiles inside the metal, the last ones cropped.
local win = CreateFrame("Frame", nil, UIParent)
win:SetSize(520, 300)
S.Frame(win, "window")
local rock = win.rock
MOCK.check("rock tiles", #rock == 4 and rock[1].texture == "Interface\\AddOns\\DragonUI\\Textures\\UI\\ui-background-rock"
	and rock[1].width == 256 and rock[2].width == 256 and rock[3].height == 36 and near(rock[3].coords[4], 36 / 256))
-- The metal frame's top pieces are cut across the title band; its plain middle starts at its natural height.
local ring = win.dragonRing
MOCK.check("metal frame", ring and shows(ring.tl[1], "ui-frame-metal-cornertopleft") and ring.tl[1].point[4] == -8
	and ring.tl[1].point[5] == 9 and ring.tl[2].height == 14 and ring.tl[3].height == 61)
-- A title bar's rule is the band's bronze rail, and the band grows to meet it: 10 down, 36 tall.
local bar = CreateFrame("Frame", nil, win)
bar:SetPoint("TOPLEFT", 10, -10)
bar:SetHeight(36)
local rule = S.Rule(bar, "BOTTOM")
MOCK.check("rule is the rail", rule.height == 4 and rule.texture:find("ForeverUI"))
MOCK.check("band meets the rule", near(ring.band, 32.5) and near(ring.tl[2].height, 32.5) and near(ring.tr[2].height, 32.5))
-- The rail hangs below the bar, so the bar's middle is the band's.
MOCK.check("rail below the bar", rule.point[1] == "BOTTOMRIGHT" and rule.point[3] == -4)
-- A taller title bar stretches it further; a footer's rule leaves it alone.
bar:SetHeight(46)
bar.scripts.OnSizeChanged(bar)
local footer = CreateFrame("Frame", nil, win)
footer:SetPoint("BOTTOMLEFT", 10, 10)
footer:SetHeight(30)
S.Rule(footer, "TOP")
MOCK.check("band follows the bar", near(ring.band, 42.5))
-- Other dividers are DragonUI's thin options divider, and a vertical one turns it on end.
local divider, thickness = S.Divider(parent)
MOCK.check("divider", thickness == 1 and shows(divider, "options_horizontaldivider"))
local _, splitW = S.VerticalDivider(parent)
MOCK.check("split", splitW == 1)

-- A popup is near-black in the diamond-studded frame, drawn at half size; a menu is the dropdown panel, hanging
-- past the menu's edges.
local pop = S.Frame(CreateFrame("Frame"), "popup")
MOCK.check("popup fill", pop.fill and pop.fill.vertex[4] > 0.9 and pop.fill.point[2] == -7)
local menuF = CreateFrame("Frame")
menuF:SetSize(160, 80)
S.Frame(menuF, "menu")
MOCK.check("menu art", menuF.dragonRing == nil and menuF.rock == nil)
-- Menu rows sit 10 in, as DragonUI's own menus do, so their hover stays inside the art's border.
local dd0 = S.Dropdown(parent, 140, function() end)
dd0:SetOptions({ { value = 1, text = "Tank" }, { value = 2, text = "Healer" } })
local firstItem = dd0.items[1]
MOCK.check("menu rows inside the art", S.metrics.menuInset == 10 and firstItem.point[4] == 10
	and firstItem.point[5] == -10 and dd0.menu:GetHeight() == 2 * S.CONTROL_H + 20)

-- A button is the red button, its caps scaled to its height and cut down evenly when it's narrow.
local b = S.Button(parent, "Go", "secondary", 120)
b:SetHeight(22)
b.scripts.OnSizeChanged(b)
MOCK.check("red button", shows(b.face[1], "128-redbutton-left") and shows(b.face[2], "_128-redbutton-center")
	and near(b.face[1].width, 114 * 22 / 128) and b.label.color[2] == 0.82)
local x = S.Button(parent, "X", "ghost", 24)
x:SetHeight(22)
x.scripts.OnSizeChanged(x)
local k = 24 / ((114 + 292) * 22 / 128)
MOCK.check("narrow caps cut", near(x.face[1].width + x.face[3].width, 24) and near(x.capL, k))
-- Pressed and the selected segment show the pressed face, disabled the disabled one with a gray label.
b.scripts.OnMouseDown(b)
MOCK.check("pressed face", shows(b.face[1], "128-redbutton-left-pressed"))
b.scripts.OnMouseUp(b)
local seg = S.Button(parent, "On", "secondary", 80)
seg:SetKind("selected")
MOCK.check("selected pressed", shows(seg.face[3], "128-redbutton-right-pressed") and seg.label.color[1] == 1
	and seg.label.color[3] == 1)
b:Disable()
b.scripts.OnDisable(b)
MOCK.check("disabled face", shows(b.face[2], "_128-redbutton-center-disabled") and b.label.color[1] == 0.5)

-- A dropdown is DragonUI's dark dropdown button: its own face in place of the red one, lit on hover, a white
-- label and a gold arrow.
local dd = S.Dropdown(parent, 140, function() end)
MOCK.check("dropdown face", dd.drop and shows(dd.drop[1], "common-dropdown-c-button-slice-left")
	and not dd.face[1].shown and dd.label.color[1] == 1 and dd.arrow.vertex[2] == 0.82)
-- The body in the art, 48 of its 78 rows, is as tall as a red button's, 60 of 64.
MOCK.check("dropdown as tall as a button", near(dd.drop[1].height * 48 / 78, dd:GetHeight() * 60 / 64)
	and near(dd.drop[1].width / dd.drop[1].height, 12 / 39))
dd.scripts.OnEnter(dd)
MOCK.check("dropdown hover", shows(dd.drop[2], "common-dropdown-c-button-hover-1-slice-middle"))
dd.scripts.OnLeave(dd)
-- Its menu headings are gold, with the options divider running from them.
dd:SetOptions({ { heading = "Group" }, { value = 1, text = "One" } })
local heading = dd.items[1]
MOCK.check("menu heading", near(heading.text.color[2], 0.82) and shows(heading.rule, "options_horizontaldivider"))

-- A checkbox is the minimal box, its art a little larger than the box; checked shows the gold tick, and one that
-- can't be changed the gray tick.
local cb = S.Check(parent, 16)
MOCK.check("checkbox", shows(cb.box, "checkbox-minimal") and near(cb.box.width, 16 * 1.15) and not cb.tick.shown)
cb:SetChecked(true)
MOCK.check("ticked", cb.tick.shown and shows(cb.tick, "checkmark-minimal"))
cb:SetEnabled(false)
MOCK.check("tick disabled", shows(cb.tick, "checkmark-minimal-disabled") and cb.box.alpha == 0.5)

-- A slider is the minimal bar and its diamond handle, which dims when disabled.
local sl = S.Slider(parent, 120, 0, 10, 1)
local thumb = sl:GetThumbTexture()
MOCK.check("slider", shows(thumb, "minimal_sliderbar_button") and thumb.width == 20 and shows(sl.bar[1], "minimal_sliderbar_left")
	and sl.bar[1].height == 17)
sl:SetEnabled(false)
MOCK.check("slider disabled", thumb.vertex[1] == 0.45)

-- A scroll bar is the minimal track and its capped thumb, which lights on hover.
local scroll = CreateFrame("ScrollFrame", "DragonUITestScroll", parent)
local sb = S.ScrollBar(scroll, "DragonUITestScroll")
MOCK.check("scroll bar", shows(sb.track[1], "minimal-scrollbar-track-top") and shows(sb.thumbParts[2], "minimal-scrollbar-small-thumb-middle")
	and sb.thumbParts[1].height == 6)
-- The template's named thumb stays the thumb: the stock scroll handler looks it up by name on every range change.
MOCK.check("named thumb kept", _G.DragonUITestScrollScrollBarThumbTexture ~= nil
	and sb:GetThumbTexture() == _G.DragonUITestScrollScrollBarThumbTexture)
sb.scripts.OnEnter(sb)
MOCK.check("scroll thumb lit", shows(sb.thumbParts[1], "minimal-scrollbar-small-thumb-top-over"))
sb.scripts.OnLeave(sb)
MOCK.check("scroll thumb rests", shows(sb.thumbParts[3], "minimal-scrollbar-small-thumb-bottom"))

-- A tab is DragonUI's options tab along its bottom, the taller active one while selected.
local tab = CreateFrame("Button", nil, parent)
tab:SetSize(80, 32)
S.Tab(tab, "Page")
MOCK.check("tab inactive", tab.inactive[1].shown and not tab.active[1].shown and tab.inactive[1].height == 23)
tab:SetSelected(true)
MOCK.check("tab active", tab.active[2].shown and not tab.inactive[2].shown and shows(tab.active[2], "options_tab_active_middle"))

-- Navigation entries and rows light with the category list's hover, and show its active bar while selected.
local nav = S.NavEntry(CreateFrame("Button", nil, parent), "Page")
nav:SetSelected(true)
MOCK.check("nav selected", nav.selectedTex.shown and shows(nav.selectedTex, "options_list_active"))
local row = S.Row(CreateFrame("Button", nil, parent), true)
MOCK.check("row", not row.selectedTex.shown)
S.PaintRow(row, true)
MOCK.check("row selected", row.selectedTex.shown)

-- A one-line field is the search box border, lit while hovered and gold while focused; a tall one an options box.
local e = S.Input(parent, nil, 120)
MOCK.check("search border", shows(e.border[1], "common-search-border-left"))
e:SetFocus()
MOCK.check("input focused", e.border[2].vertex[3] == 0.4)
e:ClearFocus()
local tall = S.Input(parent, nil, 200, nil, nil, 4)
MOCK.check("tall input", tall.border and tall.border.tl ~= nil)

-- A well and a sidebar are drawn too.
MOCK.check("well", S.Well(CreateFrame("Frame")) ~= nil)
MOCK.check("sidebar", S.Sidebar(CreateFrame("Frame")) ~= nil)

-- A progress bar fills in gold, green once complete.
local pb = S.ProgressBar(parent, 100, 6)
pb:SetValue(1, 2)
MOCK.check("progress gold", near(pb.fill.vertex[2], 0.82))
pb:SetValue(2, 2)
MOCK.check("progress complete", pb.fill.vertex[2] == S.colors.good[2])
-- One too thin for a frame has a plain track.
MOCK.check("progress track", pb.backdrop ~= nil and S.ProgressBar(parent, 100, 3).backdrop == nil)

-- Its theme preview card builds.
S.UseSkin("material")
MOCK.check("preview", S.SkinPreview("dragonui") ~= nil and S.Skin() == "material")
