-- An example skin pack for addons built on MaterialCraftUI (docs/SKINS.md). It adds two themes to the shared
-- MaterialCraftUISkins list; every addon using the kit builds them with its own copy when it loads this pack.
-- Midnight is a palette on MaterialCraftUI's own controls. Slate draws its windows, popups, menus, wells and buttons
-- from textures the client ships, so the pack has no art of its own, and leaves the rest to Material.
local list = _G.MaterialCraftUISkins or {}
_G.MaterialCraftUISkins = list

list[#list + 1] = {
	key = "midnight",
	label = "Midnight",
	credit = "From the MaterialCraftUI example skin pack.",
	api = 1,
	build = function()
		return {
			roles = {
				surfaceLowest = "05080f", surface = "0a0f1c", surfaceLow = "101728", surfaceContainer = "151d31",
				surfaceHigh = "1e2840", onSurface = "dfe6f5", onSurfaceVariant = "aab6cf", outline = "6f7d9a",
				outlineVariant = "2c3852", primary = "7ab8ff",
			},
		}
	end,
}

local TOOLTIP_BG = "Interface\\Tooltips\\UI-Tooltip-Background"
local TOOLTIP_EDGE = "Interface\\Tooltips\\UI-Tooltip-Border"
local EDGE = 5

list[#list + 1] = {
	key = "slate",
	label = "Slate",
	credit = "From the MaterialCraftUI example skin pack.",
	api = 1,
	build = function(S)
		-- the tooltip border's art, which every frame and button here is drawn with
		local function bordered(f, fill, border)
			f:SetBackdrop({ bgFile = TOOLTIP_BG, edgeFile = TOOLTIP_EDGE, edgeSize = 12,
				insets = { left = 3, right = 3, top = 3, bottom = 3 } })
			f:SetBackdropColor(unpack(fill))
			f:SetBackdropBorderColor(unpack(border))
		end
		local SLATE = { 0.16, 0.18, 0.2, 0.96 }
		local WELL = { 0.06, 0.07, 0.08, 0.9 }
		local STONE = { 0.55, 0.58, 0.62, 1 }
		local BUTTON = { 0.24, 0.27, 0.3, 1 }
		local BUTTON_HOVER = { 0.3, 0.34, 0.38, 1 }
		local PRIMARY = { 0.2, 0.36, 0.5, 1 }
		local PRIMARY_HOVER = { 0.25, 0.44, 0.6, 1 }
		local DISABLED_FILL = { 0.14, 0.15, 0.16, 1 }
		local CLEAR = { 0, 0, 0, 0 }
		return {
			roles = { primary = "9cc8e8", surface = "1c1f22", surfaceLow = "22262a", surfaceContainer = "262b30",
				surfaceHigh = "30363c", outlineVariant = "48505a" },
			metrics = { edge = EDGE, inset = S.PAD + 2, menuInset = 4, wellInset = 2 },
			frame = function(f) bordered(f, SLATE, STONE) end,
			well = function(f) bordered(f, WELL, STONE) end,
			button = function(b)
				b:SetBackdrop({ bgFile = TOOLTIP_BG, edgeFile = TOOLTIP_EDGE, edgeSize = 10,
					insets = { left = 2, right = 2, top = 2, bottom = 2 } })
			end,
			-- ghost buttons stay bare until hovered; disabled ones are dim whatever their kind
			paintButton = function(b, enabled)
				local primary, ghost = b.kind == "primary", b.kind == "ghost"
				local fill = not enabled and DISABLED_FILL or primary and (b.hovered and PRIMARY_HOVER or PRIMARY)
					or ghost and (b.hovered and BUTTON or CLEAR) or b.hovered and BUTTON_HOVER or BUTTON
				b:SetBackdropColor(unpack(fill))
				b:SetBackdropBorderColor(unpack(ghost and not b.hovered and CLEAR or STONE))
				b.label:SetTextColor(unpack(enabled and S.colors.text or S.colors.disabled))
			end,
		}
	end,
}
