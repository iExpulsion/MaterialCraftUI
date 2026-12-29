-- S.Settings.WindowPanel: a window placed by an anchor and offsets, typed numbers held to the screen, the anchor grid,
-- numbers that follow a drag, Lock Window and Reset, and the title bar's Window button.
local S = NS.Style
local check = MOCK.check
local function near(a, b) return math.abs(a - b) < 1e-6 end

UIParent.scale = 1
UIParent:SetSize(1800, 1000)

-- A window that works out its edges from where it was last placed, as the client does.
local win = CreateFrame("Frame", nil, UIParent)
win:SetSize(1000, 600)
local function share(point)
	return point:find("LEFT") and 0 or point:find("RIGHT") and 1 or 0.5,
		point:find("BOTTOM") and 0 or point:find("TOP") and 1 or 0.5
end
function win:GetLeft()
	local fx = share(self.point[1])
	return 1800 * share(self.point[3]) / self:GetEffectiveScale() + self.point[4] - self.width * fx
end
function win:GetBottom()
	local _, fy = share(self.point[1])
	local _, sy = share(self.point[3])
	return 1000 * sy / self:GetEffectiveScale() + self.point[5] - self.height * fy
end
function win:GetRight() return self:GetLeft() + self.width end
function win:GetTop() return self:GetBottom() + self.height end

local db = { pixelScale = false }
local saved, locked, resets = {}, false, 0
S.Settings.Use(db, { name = "Test Addon", onRescaled = function() S.PlaceWindow(win, saved) end })
S.Settings.PixelScale(win, function() S.PlaceWindow(win, saved) end)
S.PlaceWindow(win, saved)

local bar = CreateFrame("Frame", nil, win)
local label = "Size"
local controls, last = S.Settings.TitleBar(bar, CreateFrame("Frame", nil, bar), {
	frame = win,
	spot = function() return saved end,
	setSpot = function(spot) saved = spot S.PlaceWindow(win, saved) end,
	size = function() return win.width, win.height end,
	limits = function() return 560, 600, 1760 / win:GetScale(), 960 / win:GetScale() end,
	setSize = function(w, h) win:SetSize(w, h) S.PlaceWindow(win, saved) end,
	sizeLabel = function() return label end,
	locked = function() return locked end,
	setLocked = function(on) locked = on end,
	reset = function() resets = resets + 1 saved = {} S.PlaceWindow(win, saved) end,
})
local panel = controls.panel
local fields = panel.fields

local function type(key, text)
	local e = fields[key]
	e:SetFocus()
	e:SetText(text)
	e.scripts.OnEnterPressed(e)
end

-- The Window button takes the place of Size and Snap to Pixels, and opens the panel with the default spot's numbers.
check("window button", last == controls.window and controls.size == nil and controls.snap == panel.snap
	and not panel:IsShown())
controls.window.scripts.OnClick(controls.window)
check("opens with the numbers", panel:IsShown() and controls.window.kind == "selected" and fields.x.text == "0"
	and fields.y.text == "-128" and fields.width.text == "1000" and fields.height.text == "600"
	and fields.scale.text == "100" and panel.anchors.TOP.kind == "selected")
-- Opening it focuses nothing.
check("no focus taken", not fields.x.focused and not fields.width.focused)

-- Another anchor leaves the window where it is and counts X and Y from there.
local left, top = win:GetLeft(), win:GetTop()
panel.anchors.BOTTOMRIGHT.scripts.OnClick(panel.anchors.BOTTOMRIGHT)
check("anchor keeps the window's place", near(win:GetLeft(), left) and near(win:GetTop(), top)
	and saved.anchor == "BOTTOMRIGHT" and fields.x.text == "-400" and fields.y.text == "272"
	and panel.anchors.BOTTOMRIGHT.kind == "selected" and panel.anchors.TOP.kind == "secondary")
-- That point stays put when the size changes.
local right, bottom = win:GetRight(), win:GetBottom()
type("width", "800")
check("anchored point stays put", win.width == 800 and near(win:GetRight(), right) and near(win:GetBottom(), bottom))

-- Typed numbers move the window; ones past the screen's edge stop at it.
type("x", "-100")
check("x typed", near(win:GetRight(), 1700) and near(win:GetBottom(), bottom))
type("x", "50")
check("x held to the screen", saved.x == 0 and fields.x.text == "0")
type("y", "5000")
check("y held to the screen", near(win:GetTop(), 1000) and fields.y.text == "400")
-- Sizes stop at the least and at the screen's room.
type("width", "10")
check("width held to the least", win.width == 560 and fields.width.text == "560")
type("height", "9999")
check("height held to the room", win.height == 960 and fields.height.text == "960")
type("height", "600")
-- The scale goes from 50% to as far as the least size still fits, and the anchored point stays put.
type("y", "0")
type("scale", "120")
check("scale typed", near(db.windowScale, 1.2) and near(win:GetRight() * 1.2, 1800) and near(win:GetBottom(), 0))
type("scale", "300")
check("scale held to the room", near(db.windowScale, 1.6) and fields.scale.text == "160")
type("scale", "1")
check("scale held to the least", near(db.windowScale, 0.5) and fields.scale.text == "50")
type("scale", "100")

-- Text that isn't a number changes nothing and is put back, and so does Escape.
type("width", "wide")
check("not a number", win.width == 560 and fields.width.text == "560")
fields.width:SetFocus()
fields.width:SetText("900")
fields.width.scripts.OnEscapePressed(fields.width)
check("escape cancels", win.width == 560 and fields.width.text == "560")

-- The numbers follow a drag, but not into a box being typed in.
fields.y:SetFocus()
fields.y:SetText("12")
win.point = { "TOPLEFT", UIParent, "BOTTOMLEFT", 100, 900 }
panel.scripts.OnUpdate(panel)
check("follows a drag", fields.x.text == "-1140" and fields.y.text == "12")
fields.y.scripts.OnEscapePressed(fields.y)
-- An open panel makes no garbage while the window is still.
panel.scripts.OnUpdate(panel)
win.GetLeft, win.GetTop = function() return 1 end, function() return 2 end
panel.scripts.OnUpdate(panel)
collectgarbage()
collectgarbage("stop")
local before = collectgarbage("count")
for _ = 1, 500 do panel.scripts.OnUpdate(panel) end
local grown = collectgarbage("count") - before
collectgarbage("restart")
check("no garbage while still", grown < 0.1)

-- The checkboxes show and set their settings.
panel.snap.scripts.OnClick(panel.snap)
check("snap to pixels", db.pixelScale == true and panel.snap.on)
panel.lock.scripts.OnClick(panel.lock)
check("lock window", locked and panel.lock.on)
-- Reset asks the addon to put everything back and shows it.
label = "Size (Wide Only)"
panel.reset.scripts.OnClick(panel.reset)
check("reset", resets == 1 and fields.x.text == "0" and fields.y.text == "-128" and panel.anchors.TOP.kind == "selected")
check("size heading", panel.sizeHeading.text == "Size (Wide Only)")

-- In a narrow window the button goes behind Settings with Theme, and the panel opens under that.
controls.SetCompact(true)
check("gathered", controls.window:GetParent() == controls.more.popover and panel.point[2] == controls.more
	and panel:IsShown())
controls.SetCompact(false)
check("back", controls.window:GetParent() == bar and controls.window:GetWidth() == 72
	and panel.point[2] == controls.window)
-- A second click closes it.
controls.window.scripts.OnClick(controls.window)
check("closes", not panel:IsShown() and controls.window.kind == "secondary")
