# Skins for MaterialCraftUI Addons

Any addon can add themes to every addon built on MaterialCraftUI: a skin pack that only adds themes, or an addon
that also restyles the rest of the UI and wants ours to match. Players then pick your theme in each addon's Theme
menu, next to Material, Classic, Cognac and the others.

Each addon ships its own copy of MaterialCraftUI, so there's no single library to register with. Instead, skins go
on one shared list, and every copy builds them for itself when it loads.

## A Skin Pack in Two Files

`MySkins.toc`:

```
## Interface: 30300
## Title: My Skins
## LoadOnDemand: 1
## X-MaterialCraftUI-Skins: 1

Skins.lua
```

`Skins.lua`:

```lua
local list = _G.MaterialCraftUISkins or {}
_G.MaterialCraftUISkins = list

list[#list + 1] = {
	key = "midnight",            -- saved in each addon's settings; keep it once released
	label = "Midnight",          -- shown in the Theme menu
	credit = "By You.",          -- the menu's tooltip
	api = 1,                     -- the skin API version you wrote it for
	build = function(S, api)
		return { roles = { primary = "7ab8ff", surface = "0a0f1c" } }
	end,
}
```

That's a whole theme: a palette on Material's own controls. `examples/MaterialCraftUISkinPack` in this repo is a
working pack with two themes (a palette, and one drawing its own windows and buttons from the client's textures);
copy it into `Interface\AddOns` to try it, with the demo addon (`/mcui`) or any addon using the kit.

## How It Loads

- When an addon using MaterialCraftUI applies its saved theme (`S.Settings.Use`, in its `ADDON_LOADED`), its copy
  loads every enabled addon that is Load on Demand and carries `## X-MaterialCraftUI-Skins: 1`, so your pack is
  there before any addon picks its theme, whatever the folder names. Each pack is loaded once a session.
- Then that copy runs `build(S, api)` for every entry on the list, with its own `S`. Your skin is built once per
  addon: never keep `S` or anything from it between calls.
- Entries added after a copy has loaded its themes aren't taken by it, so its Theme menu never offers one that
  wouldn't be there on the next load. An always-loaded addon can still append to the list in its main chunk, but it
  then reaches only the addons that load after it. If your addon does more than add skins, put the skins in a small
  Load on Demand addon of their own (`MyAddon_Skins`), tagged as above.
- Changing theme needs a `/reload`, as for the built-in ones; a new pack needs a full game restart, as every new
  `.toc` does.

## Entries

| Field | |
|---|---|
| `key` | A unique string. The built-in keys (`material`, `classic`, `cognac`, `materialglass`, `dragonui`) can't be used; of two entries with one key, the first listed wins. |
| `label`, `credit` | The menu's name and tooltip; the def `build` returns can set them instead. |
| `api` | The skin API version the entry needs (default 1). A copy with an older `S.SKIN_API` skips it. |
| `build(S, api)` | Returns the skin's def, or nil to leave it out for that addon this session (art from another addon that isn't loaded, say). `api` is the copy's `S.SKIN_API`, so you can use newer hooks only where they exist. |

An error in `build`, a key already taken, or a def that gives half of a family (below) skips the skin and prints
one line in chat, naming the addon and the theme. A player whose saved theme is missing (your pack switched off)
keeps it saved; the addon draws Material until it's back, and its Theme button's tooltip says so.

## The Def

Everything is optional. What you leave out comes from Material.

| Field | |
|---|---|
| `roles` | A scheme of Material 3 roles, as `S.SetTheme` takes them (`"rrggbb"` or `{ r, g, b }`): `surfaceLowest`, `surface`, `surfaceLow`, `surfaceContainer`, `surfaceHigh`, `onSurface`, `onSurfaceVariant`, `outline`, `outlineVariant`, `primary`, `onPrimary`, `error`, `errorContainer`, `success`, `warning`, `red`, `blue`, `green`, `yellow`. Without `roles`, the skin uses the addon's own scheme (its accent color). |
| `colors(c, M3)` | Runs after the scheme fills `S.colors` (`c`), to set colors apart from it: `rowHover`, `rowSelected`, `navSelected`, `menuHeading`, `arrow`, `scrollThumb`, `scrollThumbHover`, `scrollTrack`, or any other role in the README's color table. |
| `metrics` | Overrides `S.metrics`: `edge` (how far in from a window's edges its content starts), `inset` (padding inside a popup), `navInset`, `wellInset`, `menuInset`, `tabPad`. |

### Drawing Functions

They come in families: a builder, run once when a control is made, and its painter, run on every state change.
Give both of a family or neither; a family you leave out is drawn by Material. Builders make textures; painters
only show, hide and color what the builder made, and must not allocate (no new tables, closures or strings): they
run on every hover.

| Family | Called with |
|---|---|
| `button(b)`, `paintButton(b, enabled)` | `b.kind` (`"primary"`, `"secondary"`, `"ghost"`, `"danger"`, `"selected"`), `b.hovered`, `b.down`, `b.label`. |
| `frame(f, role)` | `role`: `"window"` (a main window; keep its border inside `metrics.edge`), `"popup"` or `"menu"`. |
| `well(f)` | A sunken area holding text or a list. |
| `line(parent, kind, where)` | Returns a texture, its thickness and, if it should sit outside the bar rather than along its inside edge, how far it hangs past that edge. `kind`: `"rule"` (under a title bar or header), `"tabs"` (under a tab bar), `"header"` (under table headers), `"heading"` (beside a section heading). `where`: the edge it runs along, `"BOTTOM"` or `"TOP"`, when there is one. |
| `split(holder)` | Returns a width; a vertical divider between two panes. Without it, `line` stood on end. |
| `sidebar(side)` | A navigation sidebar's background and edge. |
| `highlight(f)` | The hover look for a clickable row, menu item or column heading. |
| `navEntry(b)`, `paintNav(b, on)` | A sidebar entry, `b.label`. |
| `tab(b)`, `paintTab(b, on)` | A tab, `b.label` `metrics.tabPad` in from its left. |
| `input(e, tall)`, `paintInput(e)` | `e.focused`, `e.hovered`; a tall one draws on `e.box`. |
| `check(b)`, `paintCheck(b)` | `b.on`, `b.usable`, `b.hovered`. |
| `slider(s)`, `paintSlider(s)` | `s.usable`, `s.hovered`; the handle is `s:GetThumbTexture()`. |
| `progressBar(p)`, `paintProgress(p)` | A bar filled to `SetValue(done, total)`. |
| `row(r, bar)`, `paintRow(r, on)` | A list or table row's hover and selected look; `bar` asks for an accent bar on the selected row. |
| `scrollBar(bar)`, `paintScrollBar(bar, hovered)` | A vertical Slider already given its width. |
| `dropdown(b)` | Restyles a button given an arrow (`b.arrow`), before it's painted again. |

`Skins/Classic/Skin.lua` (stock textures only) and `Skins/Cognac/Skin.lua` (painted art) are full examples.

## Art

Draw stock textures directly, or ship your own in the pack. For several pieces packed into one texture,
`tools/pack_art.py` from this repo packs them and writes the table (give its `pieces.json` a `path`, see the
script's help); in `build`, register it with that copy and draw with `S.Art` / `S.PlaceArt`:

```lua
local _, P = ...   -- the pack's own addon table, where the generated Atlas.lua put P.atlases
-- in build(S):
local atlas = P.atlases.night
S.RegisterAtlas("night", nil, atlas.pieces, atlas.path)
```

Keep textures power-of-two sized; the client draws TGA art without mipmaps, so shrink pieces close to the size
they're drawn at.

## Skin API Versions

`S.SKIN_API` goes up by one whenever the contract gains something: a family, a color role, a metric, or a field on
what's painted. Nothing is renamed or removed, so a skin written for an older version keeps working.

| API | MaterialCraftUI | Added |
|---|---|---|
| 1 | 1.11.0 | The shared list, every family above, Material fallbacks per family. |

## Testing

- Check every control in the demo addon (`/mcui`): its pages show each one, and its Theme menu lists your theme.
- Pick your theme, `/reload`, then switch the pack off and `/reload` again: the addon should draw Material and keep
  your theme saved.
