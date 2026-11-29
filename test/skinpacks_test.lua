-- Skins from other addons: the shared MaterialCraftUISkins list reaching two copies of the kit, Load on Demand
-- packs found by their .toc tag, API versions, bad entries, Material's fallbacks by family, missing saved skins,
-- atlases from another addon's folder, and the example skin pack's two themes.
local A = NS.Style

local function readFile(rel)
	local f = assert(io.open(ROOT .. "/" .. rel, "rb"))
	local src = f:read("*a")
	f:close()
	return src
end
local function runFile(rel, addon, ns)
	local chunk = assert(loadstring(readFile(rel), rel))
	chunk(addon, ns)
end

local builds = {}
local function counted(key, def)
	return { key = key, label = key:gsub("^%l", string.upper), api = 1, build = function(S, api)
		builds[key] = (builds[key] or 0) + 1
		def.api = api
		return def
	end }
end

-- appended before any copy looks, as an always-loaded addon that loads first would
MaterialCraftUISkins = { counted("early", { roles = { primary = "ff8800" } }) }
local entries = MaterialCraftUISkins
entries[#entries + 1] = { key = "future", api = 99, build = function() builds.future = true return {} end }
entries[#entries + 1] = { key = "absent", api = 1, build = function() return nil end }
entries[#entries + 1] = { key = "broken", api = 1, build = function() error("no art") end }
entries[#entries + 1] = { key = "material", api = 1, build = function() return {} end }
entries[#entries + 1] = counted("early", {})
entries[#entries + 1] = { key = "halfway", api = 1, build = function() return { check = function() end } end }

-- the installed addons: the example pack (Load on Demand and tagged), an untagged one, and a disabled pack
MOCK.addons = {
	{ name = "MaterialCraftUISkinPack", enabled = true, loadOnDemand = true, meta = { ["X-MaterialCraftUI-Skins"] = "1" },
		load = function() runFile("examples/MaterialCraftUISkinPack/Skins.lua", "MaterialCraftUISkinPack", {}) end },
	{ name = "SomeOtherAddon", enabled = true, loadOnDemand = true, meta = {} },
	{ name = "SwitchedOff", enabled = false, loadOnDemand = true, meta = { ["X-MaterialCraftUI-Skins"] = "1" },
		load = function() error("loaded a disabled addon") end },
}

local messages = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) messages[#messages + 1] = msg end }
local function said(text)
	for _, m in ipairs(messages) do
		if m:find(text, 1, true) then return true end
	end
	return false
end

-- The first copy picks a pack skin saved last session: the pack is loaded and its skin applied.
local dbA = { skin = "midnight" }
A.Settings.Use(dbA, { name = "Addon A" })
MOCK.check("pack loaded once", MOCK.loads == 1 and MOCK.addons[1].loaded and not MOCK.addons[2].loaded)
MOCK.check("saved pack skin applied", A.Skin() == "midnight" and math.abs(A.colors.accent[1] - 0x7a / 255) < 1e-4)

local function keys(S)
	local set = {}
	for _, s in ipairs(S.Skins()) do set[s.key] = s end
	return set
end
local listedA = keys(A)
-- Every usable entry is listed, with the label and credit the entry gives.
MOCK.check("listed", listedA.early and listedA.midnight and listedA.slate and listedA.slate.label == "Slate"
	and listedA.midnight.credit:find("example", 1, true))
-- A newer API than this copy's is skipped without building; nil from build is skipped quietly.
MOCK.check("newer api skipped", not listedA.future and not builds.future)
MOCK.check("nil build skipped", not listedA.absent and not said("absent"))
-- An error in build, a built-in key, a repeated key and a half family each skip with a chat line.
MOCK.check("broken reported", not listedA.broken and said("couldn't load the broken theme") and said("no art"))
MOCK.check("built-in key kept", said("skipped another addon's material theme") and listedA.material.label == "Material")
MOCK.check("first of a key wins", builds.early == 1 and said("skipped another addon's early theme"))
MOCK.check("half family refused", not listedA.halfway and said("check without paintCheck"))
-- build gets the copy's API version
MOCK.check("api passed", A.SKIN_API == 1 and entries[1].build and listedA.early ~= nil)

-- Entries added after a copy has loaded its skins aren't taken by it.
entries[#entries + 1] = counted("late", {})
A.LoadOutsideSkins()
MOCK.check("late entry ignored", not keys(A).late and not builds.late)

-- A second copy (another addon) builds every entry again against its own kit, without loading the pack again.
local nsB = {}
runFile("Style.lua", "AddonB", nsB)
local B = nsB.Style
local dbB = { skin = "gone" }
B.Settings.Use(dbB, { name = "Addon B" })
MOCK.check("second copy builds its own", builds.early == 2 and MOCK.loads == 1 and keys(B).slate and keys(B).late)

-- A saved skin that isn't installed draws Material, stays saved, and the title bar's Theme tooltip names it.
MOCK.check("missing skin kept", B.Skin() == "material" and dbB.skin == "gone" and B.Settings.MissingSkin() == "gone"
	and A.Settings.MissingSkin() == nil)
local bar = CreateFrame("Frame")
local controls = B.Settings.TitleBar(bar, bar)
local shown
GameTooltip.SetText = function(_, text) shown = text end
controls.theme.scripts.OnEnter(controls.theme)
MOCK.check("missing skin tooltip", shown and shown:find("gone", 1, true) and shown:find("Material", 1, true))

-- A palette-only skin draws every family with Material's own functions.
B.UseSkin("early")
local parent = CreateFrame("Frame")
local plain = B.Button(parent, "Go", "secondary", 80)
MOCK.check("palette skin draws Material", plain.backdrop ~= nil and plain.plate == nil
	and B.Check(parent).skin == plain.skin)

-- An atlas can point at another addon's texture.
B.RegisterAtlas("pack", "Pack", { face = { 0, 0.5, 0, 0.5, 0, 0, 0, 0, 64, 64 } }, "Interface\\AddOns\\Pack\\Art")
local tex = parent:CreateTexture()
B.Art(tex, "pack", "face")
MOCK.check("atlas from another folder", tex.texture == "Interface\\AddOns\\Pack\\Art")

-- Both example skins build and paint every control, Slate with its own frames and buttons.
for _, key in ipairs({ "midnight", "slate" }) do
	B.UseSkin(key)
	local win = B.Frame(CreateFrame("Frame"), "window")
	local b = B.Button(parent, "Go", "primary", 100)
	b.scripts.OnEnter(b)
	b.scripts.OnLeave(b)
	b.scripts.OnDisable(b)
	local ghost = B.Button(parent, "X", "ghost", 24)
	local dd = B.Dropdown(parent, 120, function() end)
	dd:SetOptions({ { value = 1, text = "One" } })
	local cb = B.Check(parent)
	cb:SetChecked(true)
	local e = B.Input(parent, nil, 120)
	e.scripts.OnEnter(e)
	local tab = CreateFrame("Button", nil, parent)
	B.Tab(tab, "Page")
	tab:SetSelected(true)
	local row = B.Row(CreateFrame("Button", nil, parent), true)
	B.PaintRow(row, true)
	B.ProgressBar(parent, 100, 6):SetValue(1, 2)
	MOCK.check(key .. " builds", win ~= nil and ghost ~= nil and B.Well(CreateFrame("Frame")) ~= nil
		and B.Sidebar(CreateFrame("Frame")) ~= nil and B.NavEntry(CreateFrame("Button", nil, parent), "Nav") ~= nil)
	if key == "slate" then
		MOCK.check("slate frames", win.backdrop and win.backdrop.edgeFile:find("Tooltip") and b.backdrop.edgeSize == 10
			and B.metrics.edge == 5)
	end
	-- painting a button over and over allocates nothing (on a stub: the mock's own setters allocate)
	local function noop() end
	local stub = { kind = "primary", label = { SetTextColor = noop }, SetBackdropColor = noop,
		SetBackdropBorderColor = noop }
	local paint = b.skin.paintButton
	local kinds = { "primary", "secondary", "ghost" }
	local function paints()
		for _, kind in ipairs(kinds) do
			stub.kind = kind
			stub.hovered = true
			paint(stub, true)
			stub.hovered = false
			paint(stub, true)
			paint(stub, false)
		end
	end
	for _ = 1, 10 do paints() end
	collectgarbage("collect")
	collectgarbage("stop")
	local before = collectgarbage("count")
	for _ = 1, 500 do paints() end
	local grew = collectgarbage("count") - before
	collectgarbage("restart")
	MOCK.check(key .. " paints without garbage", grew < 1)
end
B.UseSkin("material")
