-- S.Popover: a button opening a panel of controls it takes over and gives back, a dropdown inside it, closing on a
-- click elsewhere, the title bar settings gathered behind one, and S.Flex's Place.
local S = NS.Style

local home = CreateFrame("Frame", nil, UIParent)
local pop = S.Popover(home, "Filters", 80, { menuWidth = 200 })
local kind = S.Dropdown(home, 100, function() end)
kind:SetOptions({ { value = 1, text = "One" }, { value = 2, text = "Two" } })
local box, gone = S.Check(home), S.Button(home, "Gone", "secondary", 60)
kind:Show()
box:Show()
gone:Hide()
pop:Take({ { gone }, { kind, label = "Kind" }, { box, label = "Only Mine", own = true } })
local boxW = box:GetWidth()

-- A click opens it with the shown controls under each other; hidden ones take no room.
pop.scripts.OnClick(pop)
local _, _, _, _, kindY = kind:GetPoint(1)
local _, _, _, _, boxY = box:GetPoint(1)
MOCK.check("opens", pop.popover:IsShown() and kind:GetParent() == pop.popover)
MOCK.check("hidden control skipped", kindY - boxY == S.CONTROL_H + S.GAP
	and pop.popover:GetHeight() == 2 * (S.metrics.menuInset + S.GAP) + 2 * S.CONTROL_H + S.GAP)
-- A control fills the width beside the labels, unless it keeps its own size.
MOCK.check("fills the width", kind:GetWidth() ~= 100 and kind:GetWidth() < 200 and box:GetWidth() == boxW)

-- A dropdown in it opens without closing it, and a click in that dropdown's menu isn't a click elsewhere.
kind.scripts.OnClick(kind)
MOCK.check("dropdown inside keeps it open", kind.menu:IsShown() and pop.popover:IsShown())
MOCK.mouseOver = kind.menu
S.ClickedAway()
MOCK.check("menu click keeps it open", kind.menu:IsShown() and pop.popover:IsShown())
MOCK.mouseOver = pop.popover
S.ClickedAway()
MOCK.check("popover click closes only the menu", not kind.menu:IsShown() and pop.popover:IsShown())
MOCK.mouseOver = nil
S.ClickedAway()
MOCK.check("click elsewhere closes it", not pop.popover:IsShown())

-- Opening another menu closes it, and a second click on the button does too.
pop.scripts.OnClick(pop)
pop.scripts.OnClick(pop)
MOCK.check("second click closes", not pop.popover:IsShown())
pop.scripts.OnClick(pop)
local other = S.Dropdown(home, 100, function() end)
other.scripts.OnClick(other)
MOCK.check("another menu closes it", not pop.popover:IsShown())
S.CloseMenus()

-- A picker opened from inside keeps it open too, and picking in it isn't a click elsewhere.
local pick = S.PickerButton(home, 100, function() return { items = { { value = 1, text = "One" } } } end)
pick:Show()
local menu = S.Popover(home, "More", 80, { up = true })
menu:Take({ { pick } })
menu.scripts.OnClick(menu)
pick.scripts.OnClick(pick)
local picker = _G.TestAddonPicker
MOCK.check("picker inside keeps it open", picker:IsShown() and menu.popover:IsShown())
MOCK.mouseOver = picker
S.ClickedAway()
MOCK.check("picker click keeps it open", picker:IsShown() and menu.popover:IsShown())
MOCK.mouseOver = nil
S.CloseMenus()
-- With `up` it opens above its button.
MOCK.check("opens upward", (menu.popover:GetPoint(1)) == "BOTTOMRIGHT")
-- A button repainted while it's in there stays above the popover's own frame.
local level
menu.popover.GetFrameLevel = function() return 40 end
pick.SetFrameLevel = function(_, to) level = to end
pick:SetKind("selected")
MOCK.check("repainted button stays on top", level == 42)

-- Giving the controls back closes it.
pop.scripts.OnClick(pop)
pop:Give(home)
MOCK.check("gives back", kind:GetParent() == home and box:GetParent() == home and not pop.popover:IsShown())

-- The title bar's settings go behind one button and come back where they were.
S.Settings.Use({}, { onChange = function() end })
local bar = CreateFrame("Frame", nil, UIParent)
local controls, last = S.Settings.TitleBar(bar, CreateFrame("Frame", nil, bar))
controls.SetCompact(true)
MOCK.check("settings gathered", controls.more:IsShown() and controls.theme:GetParent() == controls.more.popover
	and not last:IsShown())
controls.SetCompact(false)
MOCK.check("settings back", not controls.more:IsShown() and controls.theme:GetParent() == bar
	and controls.theme:GetWidth() == 96 and controls.size:GetWidth() == 64 and last:IsShown())

-- Place lays a flex out at a size without following the frame.
local row, a, b = S.Flex(), CreateFrame("Frame", nil, home), CreateFrame("Frame", nil, home)
a:Show()
b:Show()
row:Add(a, { share = 1 })
row:Add(b, { size = 50 })
row:Place(home, 200, 24)
MOCK.check("flex placed", a:GetWidth() == 200 - 50 - S.GAP and not home.scripts.OnSizeChanged)
