# MaterialCraftUI

![MaterialCraftUI: Material 3 windows for your addon](docs/images/promo.svg)

A flat dark style kit for World of Warcraft 3.3.5a (Wrath of the Lich King) addons, built on
[Material 3](https://m3.material.io/) color roles. It gives you surfaces, one accent color, 1px borders, hover
and press states, and Material's filled, tonal and text buttons.

It's a single file, `Style.lua`, with no dependencies. Each addon ships its own copy, and nothing is shared at
runtime, so two addons using different versions never affect each other.

![Buttons in the demo window](docs/screenshots/buttons.png)

| Forms | Items |
| --- | --- |
| ![Inputs, dropdowns and checkboxes](docs/screenshots/forms.png) | ![A scrolling list of items](docs/screenshots/items.png) |
| **Popups** | **Color Roles** |
| ![A popup of checkboxes](docs/screenshots/popup.png) | ![Every color role](docs/screenshots/colors.png) |

## Features

- **Color Roles:** window, panel and well surfaces, borders, an accent, text, and good, warning and bad colors.
- **Themes:** swap in your own accent or a whole Material 3 scheme with one call.
- **Skins:** change how the controls are drawn, not just their colors. The flat Material skin is built in, and the
  optional Classic (the default UI's own look), painted Cognac, see-through Material Glass and DragonUI skins come
  in their own folders.
- **Skins from Other Addons:** a skin pack adds themes to every addon built on the kit, with no change to them
  ([docs/SKINS.md](docs/SKINS.md)).
- **Controls:** buttons in five kinds, checkboxes, sliders, dropdowns, and one-line or multi-line inputs with
  placeholders.
- **Text That Fits:** wrapped text and stacked rows, so dialogs grow with their text in any skin or font.
- **Dropdown Behavior:** menus and popups close on a click anywhere else, and inputs give up the keyboard the same
  way. Nothing grabs focus on its own.
- **Fonts Without Shadows:** text uses the client's own fonts, read again when UI addons such as ElvUI restyle them.
- **No Name Clashes:** font objects are named after the addon that loads the kit.

## Requirements

- WoW 3.3.5a (Interface 30300), which runs Lua 5.1.
- To run the tests: Python 3 and [lupa](https://pypi.org/project/lupa/).

## Adding It to an Addon

1. Copy `Style.lua` into your addon, for example as `UI/Style.lua`.
2. List it in your `.toc` before any file that uses it:

   ```
   UI\Style.lua
   UI\MyWindow.lua
   ```

3. Read it from the addon table in your own files:

   ```lua
   local _, NS = ...
   local S = NS.Style
   ```

### Keeping the Copy Up to Date

`tools/sync_style.py` copies `Style.lua` into an addon and stamps its first line with the version it came from,
such as `v1.0.0`, or the tag plus the commits since it (`v1.0.0-2-gabc1234`), so you can always tell which version
an addon ships:

```bash
py -I -X utf8 tools/sync_style.py "<addon repo>" "<addon folder>"
```

It writes `<addon repo>/<addon folder>/UI/Style.lua`. Name skins after the folder to copy them too, such as
`Cognac`; each goes to `UI/Skins/<Skin>`. A small wrapper in the addon's own `tools/` folder makes
this one command. This one assumes MaterialCraftUI is checked out next to the addon's repo, and the
`MATERIALCRAFTUI` environment variable can point it somewhere else:

```python
import os, runpy, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.environ.get('MATERIALCRAFTUI', os.path.join(ROOT, '..', 'MaterialCraftUI'))
sys.argv = [sys.argv[0], ROOT, 'MyAddon']
runpy.run_path(os.path.join(LIB, 'tools', 'sync_style.py'), run_name='__main__')
```

Commit the copy in your addon. Releases then need nothing from this repo.

## Example

```lua
local _, NS = ...
local S = NS.Style
local C = S.colors

local f = CreateFrame("Frame", "MyAddonWindow", UIParent)
f:SetSize(320, 160)
f:SetPoint("CENTER")
S.RefreshFonts()
S.Panel(f, C.window, C.border)

local title = S.Text(f, "large", C.heading)
title:SetPoint("TOPLEFT", S.PAD, -S.PAD)
title:SetText("My Addon")

local name = S.Input(f, "MyAddonName", 180, "Character Name")
name:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -S.GAP)

local mode = S.Dropdown(f, 120, function(value) print("Picked", value) end)
mode:SetOptions({ { value = 1, text = "Fast" }, { value = 2, text = "Thorough", tooltip = "Slower, checks more." } })
mode:SetText("Fast")
mode:SetPoint("LEFT", name, "RIGHT", S.GAP, 0)

local save = S.Button(f, "Save", "primary", 90, function() print(name:GetText()) end, "Save the name.")
save:SetPoint("BOTTOMRIGHT", -S.PAD, S.PAD)

f:SetScript("OnHide", S.Dismiss)
```

## Demo

`demo/MaterialCraftUIDemo` is a small addon that shows every control in one window: each button kind and its
disabled look, a segmented button, a popup, inputs, dropdowns, checkboxes, sliders, a tab bar, a list dragged
into order, single and multi pickers, split panes, a dialog that grows with its text, every color role, and a
scrolling table with a right-click menu. Dropdowns in its title bar switch between a few themes and the Cognac, Classic and Material Glass skins (and DragonUI, with DragonUI loaded, and any skin pack's themes), and
set the window size. Copy the folder into
`Interface\AddOns` and type `/mcui` in game.

Its `UI/Style.lua` and `UI/Skins` are synced copies like any addon's. After changing the kit, refresh them with:

```bash
py -I -X utf8 tools/sync_style.py demo MaterialCraftUIDemo Cognac Classic MaterialGlass DragonUI
```

## Reference

### Colors and Spacing

`S.colors` holds `{ r, g, b, a }` tables, ready for `unpack`:

| Role | Use |
| --- | --- |
| `window`, `sidebar`, `panel`, `well` | Surfaces, from the window background down to sunken areas like inputs and lists |
| `border`, `outline` | The soft 1px border, and the stronger one for hover |
| `accent`, `accentHover`, `onAccent` | The accent fill, its hover, and text on top of it |
| `text`, `heading`, `muted`, `disabled` | Body text, headings (accent), secondary text, disabled text |
| `hover`, `selected` | Translucent layers for hovered and selected controls |
| `rowHover`, `rowSelected` | The same for table and list rows (`hover` and `selected` unless a skin sets them) |
| `navSelected` | The selected entry's label in a navigation sidebar (`heading` unless a skin sets it) |
| `arrow`, `scrollThumb`, `scrollThumbHover` | Dropdown arrows and scrollbar thumbs |
| `menuHeading` | Headings in dropdown menus (`outline` unless a skin sets it) |
| `good`, `warn`, `bad`, `badDim` | Status colors |

Your addon can also add its own colors to `S.colors`. They stay there when the theme changes.

### Themes

The default is Material 3's baseline dark scheme, with a lavender accent on cool dark grays. `S.SetTheme` swaps in
your own colors by Material 3 role name, as `"rrggbb"` hex (with or without `#`) or `{ r, g, b }`. Roles you
leave out keep the default:

```lua
S.SetTheme({ primary = "#7cacf8" })
```

![The baseline scheme, then primary set to ffc400 and 7dd99c](docs/screenshots/themes.png)

| Role | Drives |
| --- | --- |
| `primary`, `onPrimary` | The accent, headings, primary buttons and their text |
| `surfaceLowest`, `surface`, `surfaceLow`, `surfaceContainer`, `surfaceHigh` | Wells, the window, the sidebar, panels, and secondary buttons |
| `onSurface`, `onSurfaceVariant` | Body text and muted text |
| `outline`, `outlineVariant` | The hover border and the resting border |
| `error`, `errorContainer`, `success`, `warning` | `bad`, `badDim`, `good` and `warn` |

If you set `primary` without `onPrimary`, the kit works one out: a dark shade of a light accent, or a light tint
of a dark one. For a full matching scheme from one seed color, generate it with Google's
[Material Theme Builder](https://material-foundation.github.io/material-theme-builder/) and pass in its dark
scheme roles.

Call `S.SetTheme` once, before your addon builds any frames, since frames take their colors when they're made.
`S.SetTheme()` with nothing goes back to the default. Each addon has its own copy of the kit, so a theme only
changes the addon that sets it.

`S.PAD` (12) is the padding inside a panel, `S.GAP` (8) the space between controls, and `S.CONTROL_H` (24) the
height of every button, input and dropdown, so a row of controls lines up.

### Pixels

The client lays out in UI units, and one unit is `effective scale × screen height / 768` screen pixels, rarely a
whole number. So a 1px border or an edge can fall between two rows of pixels and blur, or come out a pixel off from
its neighbor. Give each top-level window, dialog and popup `S.PixelScale(frame)`: it scales the frame so one of its
units is a whole number of screen pixels, the number nearest to the UI scale, and keeps it so when the UI scale or
the screen size changes. Every whole-unit position and size inside it then lands on real pixels. At a UI scale
that's already pixel-perfect (0.71 at 1080p, say) nothing changes size; at others the window comes out a little
larger or smaller. `S.PixelScale(frame, false)` turns the snapping off.

- `S.SetWindowScale(scale)`: sizes every window given `S.PixelScale` up or down from its designed size (1), for
  players who want bigger text on a large screen. Save the player's choice and set it before building windows. A
  snapped window snaps again only when a whole number of pixels per unit is within 5% of the size asked for, so
  most sizes are exact and borders may blur slightly. Each window keeps the point it's anchored by where it is (one pinned by its top right corner grows to the left); popups and
  menus follow the scale of the button they open from.

- `S.PlaceWindow(frame, spot)`: puts a window at the default spot, centered across the screen with its top
  `S.WINDOW_TOP` (128) units below the screen's top, so windows of different heights and different addons line up.
  With `spot = { anchor, x, y }` it goes there instead: the window's anchor point (`"BOTTOMRIGHT"`) that far from the
  same point of the screen. Offsets are in UIParent's units, so they're the same with or without `S.PixelScale`.
- `S.WindowSpot(frame, anchor)`: the x and y of where a window is now by that anchor, to save after a drag.
- `S.Settings.WindowPanel(parent, opts)`: a panel to set a window by numbers: anchor, position, width, height and
  scale, with Snap to Pixels, Lock Window and Reset. The numbers follow a drag. The addon keeps the saved values:
  `opts` has `frame`, `spot()`, `setSpot(spot)`, `size()`, `setSize(width, height)`, `limits()` (the least width and
  height, then the most), `locked()`, `setLocked(on)`, `reset()` and optionally `sizeLabel()`, and each setter places
  the window again. `S.Settings.TitleBar(bar, anchor, opts)` shows it from a Window button beside Theme; without
  `opts` the title bar has Size and Snap to Pixels instead.
- `S.SnapPosition(frame)`: moves a frame's top left corner onto a whole pixel. Run it after placing a window and
  after it's dragged.
- `S.PixelSize(region)`: one screen pixel in a region's units.
- `S.Snap(region, v)`: a length rounded to whole screen pixels.

### Skins

A skin decides how buttons, inputs, window frames, sidebars, hover states and navigation entries are drawn. The
flat **Material** skin is built in and is the default. Others live in `Skins/<Name>`: a `Skin.lua`, and for a
painted skin an `Atlas.lua` and its texture. List them in your `.toc` after `Style.lua`:

```
UI\Style.lua
UI\Skins\Cognac\Atlas.lua
UI\Skins\Cognac\Skin.lua
UI\Skins\Classic\Skin.lua
UI\Skins\MaterialGlass\Skin.lua
UI\Skins\DragonUI\Skin.lua
```

Pick one with `S.UseSkin(key, roles)` before building any frames. A skin with a scheme of its own ignores
`roles`; Material uses them, so an addon keeps its own accent:

```lua
S.UseSkin(MyAddonDB.skin or "material", { primary = "ffc400" })
```

Frames take their look when they're made, so switching skins needs a `/reload` (or rebuilding the window).
`S.Skin()` is the skin in use, and `S.Skins()` lists `{ key, label, credit }` for a picker, Material first.

To keep layouts working in every skin, build windows with the skin-aware helpers:

- `S.Frame(frame, role)`: the frame's background and border. `role` is `"window"` for a main window, `"popup"` for
  a dialog or picker, or `"menu"` for a small list dropped from a control.
- `S.metrics.edge`: how far in from a window's edges its content has to start (0 for Material, 18 for Cognac).
  Grow the window by twice this, so its content keeps the same size. `S.metrics.inset` is the padding inside a
  popup, `S.metrics.navInset` how far in from a sidebar's sides its entries sit, `S.metrics.wellInset` the
  extra padding a well's frame needs, `S.metrics.menuInset` how far in from a menu's edges its rows sit, and
  `S.metrics.tabPad` the room either side of a tab's label.
- `S.Well(frame)`: a sunken area holding text or a list, such as the surround of a multi-line text box.
- `S.Field(frame)`: a one-line text field's look on a frame of your own, such as one behind an edit box `S.Input`
  didn't make. `frame:SetFocused(on)` paints it as being typed in.
- `S.Sidebar(frame)`: a navigation sidebar's background and dividing edge.
- `S.NavEntry(button, text)`: a sidebar entry with its label as `button.label`. `button:SetSelected(on)` repaints it.
- `S.Tab(button, text, rule)`: a tab in a tab bar, with its label as `button.label`. `button:SetSelected(on)` repaints
  it: Material's accent underline, Cognac's teal chip, or Classic's Interface Options tab art. Give the button its
  height first; you size each tab to its label plus `S.metrics.tabPad` either side, place them, and draw the
  bar's `S.Rule(bar, "BOTTOM", "tabs")`. Classic's selected tab breaks that rule so it opens into the page, and finds
  it on the tabs' parent; pass `rule` only when it's on another frame.
- `S.Highlight(frame)`: the hover look for a clickable row, menu item or column heading.

**Classic** is the default UI's own look: dialog-box windows, red panel buttons, gold text, tooltip-bordered menus
and lists, and the quest log's row highlight. It's drawn entirely from textures the client ships, so its folder is
just a `Skin.lua`.

**Cognac** is painted gold frames, plates and chips on dark glass.

**Material Glass** is Material's controls on see-through glass: windows are a translucent pane with a faint cloudy
frost, a soft sheen and a lit top edge, buttons are faint fills with the same edge, and lists, inputs and menus
stay nearly solid so their text reads over anything. It uses your scheme, like Material, so pass your `roles`. The
client can't blur what's behind a window, so the frost texture stands in for it. Its folder holds a `Skin.lua` and
that texture, which `tools/make_grain.py` draws:

```bash
py -I -X utf8 tools/make_grain.py
```

**DragonUI** matches the DragonUI addon: its metal-framed windows on rock,
diamond-studded popups, red buttons, dark dropdowns, minimal checkboxes, sliders and scroll bars, and its options
tabs and list highlights. A window's title band grows to meet the rule under its title bar
(`S.Rule(bar, "BOTTOM")`). It draws DragonUI's own art and ships none, so it's offered only while DragonUI is
loaded with every piece it uses; add `## OptionalDeps: DragonUI` to your `.toc` so DragonUI loads first. A player
who picked it keeps that choice through a session without DragonUI, drawn as Material meanwhile.

#### Making a Skin

`S.RegisterSkin(key, def)` adds one. `def` has a `label`, an optional `credit`, an optional scheme as `roles`, and
`colors(c)` to set colors apart from the scheme. Its `metrics` override `S.metrics`. Its drawing functions come in
families of a builder and its painter, such as `button(b)` and `paintButton(b, enabled)`; a family it leaves out is
drawn by Material's. [docs/SKINS.md](docs/SKINS.md) lists them all. `Skins/Cognac/Skin.lua` is a full example.

#### Skins from Other Addons

Other addons can add themes to every addon built on MaterialCraftUI, without touching them: a Load on Demand addon
tagged `## X-MaterialCraftUI-Skins: 1` appends its skins to the shared `MaterialCraftUISkins` list, and each copy of
the kit loads it and builds them when `S.Settings.Use` runs (an addon not using `S.Settings` calls
`S.LoadOutsideSkins()` before `S.UseSkin`). [docs/SKINS.md](docs/SKINS.md) is the guide for skin authors, and
`examples/MaterialCraftUISkinPack` a working pack with two themes. `S.SKIN_API` is the skin API version.

Painted skins draw from an atlas. `tools/pack_art.py` packs the pieces named in a `pieces.json` from their source
sheets into one power-of-two texture, trims their empty margins, and writes the `S.RegisterAtlas` call. The 3.3.5
client has no mipmaps for TGA textures, so art drawn much smaller than it's painted turns grainy: give a piece its
`draw` scale (screen pixels per art pixel) and the packer shrinks it cleanly to `prepare` times that size (1.5 for
Cognac). Pieces without one are packed pixel for pixel. The skin's code keeps counting in the source sheets'
pixels either way:

```bash
py -I -X utf8 tools/pack_art.py art/cognac/pieces.json
```

`S.Art(texture, atlas, piece, u0, u1, v0, v1)` shows a piece, or a fraction of it, and
`S.PlaceArt(texture, frame, atlas, piece, x, y, w, h)` places it as if its trimmed margins were still there.
`S.ArtSize(atlas, piece)` is a piece's size in pixels, and `S.ArtPart(texture, frame, atlas, piece, x0, x1, y0, y1,
x, y, w, h)` shows part of it, given in its own pixels. `S.NineSlice(frame, layer, atlas, piece, cut, scale)` draws
a piece as a nine-slice: its corners keep their shape, its edges stretch only along their length. Call
`:Layout(w, h)` when the frame's size changes and `:SetPiece` to swap in another piece with the same cuts.

### Helpers

- `S.Count(n, singular, plural)`: `"1 item"`, `"3 items"`.
- `S.Hex(color, text)`: wraps text in a color escape.
- `S.QualityColor(quality)`: an item quality's color, cached. Heirloom (7), which the 3.3.5 client's color table
  leaves out, gets its link color.

### Shapes

- `S.Panel(frame, bg, border)`: a flat backdrop with an optional 1px border.
- `S.Solid(parent, layer, color)`: a solid texture.
- `S.Rule(parent, "TOP" or "BOTTOM", kind)`: a divider along one edge, such as under a title bar: a 1px line in
  Material, left out by skins whose frames are drawn borders. Pass kind `"tabs"` under a tab bar, which Classic
  draws.
- `S.Divider(parent, kind)`: the skin's divider between groups of content, as a texture to anchor and the
  thickness to give it.
- `S.VerticalDivider(parent)`: the skin's divider between two panes side by side, as a frame and its width.
  Anchor its top and bottom centered in the gap: a 1px line in Material and Classic, Cognac's gold spear.
- `S.SectionHeading(parent, text, x, y, rightInset)`: dim small text with a rule to the right, for grouping a
  navigation list. Returns the label and the line.
- `S.ScrollBar(scroll, scrollName)`: restyles a `UIPanelScrollFrameTemplate` bar as a thin track and thumb.

### Text

- `S.Text(parent, size, color, layer)`: a left-aligned font string.
- `S.Wrapped(parent, size, color, layer)`: text that wraps to its width, inside long words too, and is as tall as
  its lines. `:Measure()` gives that height once it has a width, which an `S.Stack` row gives it. Never set its
  height: the client cuts text down to fit a height, with "...".
- `S.FontString(parent, size, layer)`: the same without a color or alignment.
- `S.SetFont(region, size)`: gives an existing font string or edit box one of the kit's fonts.
- `S.RefreshFonts()`: reads the client's fonts again. Call it when building a window, so it picks up UI addons
  that restyle fonts after yours loads.

Sizes are `small`, `normal`, `large`, `huge` and `edit`. `S.FONTS[size]` is the font object.

### Stacks

Text that can run long, with a big font, a translated string or a skin with a thicker frame, needs room to wrap
without overlapping what's under it. `S.Stack(parent, opts)` places rows top to bottom inside `parent`, each below
the one before, so longer text pushes the rest down:

- `opts`: `left` and `top` (where the first row goes, by default the skin's `S.metrics.inset`), `width` (by
  default the parent's width less the inset on both sides), and `onLayout(bottom)`, called after each layout with
  where the column ends: the place to size the parent.
- `stack:Add(region, opts)` adds a row and returns it. `gap` is the space above it (`S.GAP` by default, none for the
  first row), `indent` moves it right, `fill` gives it the column's width (`S.Wrapped` text always gets it), and
  `height` is a number or `function(region)` for a row whose height isn't its own.
- `stack:Layout()` places the shown rows (hidden ones take no room) and returns where the column ends, measured from
  the parent's top. Call it after changing text. The client measures newly wrapped text only once it has drawn it,
  so the stack lays out once more on the next frame and calls `onLayout` again; size the parent there:

```lua
local stack = S.Stack(dialog, { width = 340,
	onLayout = function(bottom) dialog:SetHeight(bottom + S.metrics.inset) end })
local title = stack:Add(S.Text(dialog, "large"))
title:SetHeight(16)
local note = stack:Add(S.Wrapped(dialog, "small", S.colors.muted), { gap = 4 })
stack:Add(buttonRow, { gap = S.PAD, fill = true })

note:SetText(text)
stack:Layout()
```

### Flexible Layouts

`S.Flex(opts)` is a row or column that shares out the room it's given, for windows that can be resized:

- `opts`: `column` for top to bottom instead of left to right, `gap` between items (`S.GAP` by default) and `pad`
  around them all (none by default).
- `flex:Add(item, opts)` adds a frame, a region, an `S.Table`, an `S.List` or another `S.Flex`, and returns it. Leave
  the item out (`nil`) for an empty space. `size` is its length along the row; `share` gives it a part of the spare
  room instead (2 gets twice what 1 does), never less than `min`. With neither it keeps its own length. Across the row
  it takes the whole height, unless `align` (`"start"`, `"center"` or `"end"`) keeps its own or `cross` sets one.
  `gap` overrides the gap before it.
- `flex:Fill(frame, width, height)` lays it out in a frame and follows that frame's size from then on. Pass the size
  if the frame doesn't have one yet.
- `flex:Place(frame, width, height)` lays it out in a frame once, without following it, for a view that swaps between
  several layouts.
- `flex:Layout()` lays it out again. Call it after showing, hiding or resizing an item; hidden items take no room.

It places each item by its top left corner, so don't anchor the items yourself. It doesn't wrap items onto more lines.
For text that wraps, use `S.Stack`.

`S.Sizer(window, opts)` puts a corner on a window to drag it to a new size, and returns it:

- `opts.limits()` returns the least width and height, then the most, and is asked as each drag starts.
- `opts.onStop(width, height)` gets the size the window was left at. `opts.onStart()`, `opts.onReset()` (a
  right-click) and `tooltip` are optional.
- `sizer:Stop()` ends a drag early. Hiding the window ends it too.

Sizes are the whole window's, with the skin's border.

```lua
local lists = S.Flex()
lists:Add(categories, { size = 168 })
lists:Add(items, { share = 1 })
local page = S.Flex({ column = true, pad = S.PAD })
page:Add(search, { align = "start" })
page:Add(lists, { share = 1 })
page:Fill(content)

S.Sizer(window, { limits = function() return 700, 460, 1400, 900 end })
```

### Controls

Every tooltip a control takes (`tooltip`, `tooltipText`, an option's or column's `tooltip`) is plain text, one
wrapped paragraph, or `{ title, text, warning }`: the title in white, the text under it in gray and the warning in
the warning color, each part optional. `S.ShowTip(owner, anchor, tip)` shows either form on GameTooltip for your own
frames.

- `S.Button(parent, label, kind, width, onClick, tooltip, template)`: kinds are `primary` (filled, one per view),
  `secondary` (tonal, the default), `ghost` (text only), `danger`, and `selected` (the chosen half of a segmented
  button). Methods: `SetText` (keeps the width), `SetLabel` (grows to fit), `SetKind`. With a secure `template`,
  `onClick` is ignored and the template's own click handler stays.
- `S.Popover(parent, label, width, opts)`: a button that opens a small panel of controls, for ones a narrow window has
  no room to show. `:Take({ { control, label = text, own = bool } })` moves controls into it (each fills the width
  unless `own` keeps its size), and `:Give(parent)` moves them back for you to place again. Dropdowns and pickers work
  inside it. `opts`: `tooltip`, `menuWidth` (220), `up` (opens above the button, for one in a footer).
- `S.AddArrow(button)`: adds a dropdown arrow and left-aligns the label, for buttons that open a list.
- `S.Check(parent, size, onClick)`: a square checkbox with `SetChecked` and `SetEnabled`, `S.CHECK_H` (18) square
  unless `size` says otherwise. Set `tooltipText` for a tooltip.
- `S.Slider(parent, width, min, max, step, onChange, format)`: a horizontal slider, `S.CONTROL_H` tall; click the
  track or drag the handle. Its value shows to its right in `S.SLIDER_VALUE_W` (40) past `S.GAP`, written by
  `format(value)`, so leave that room. `onChange(value, slider)` runs for the user's changes, snapped to a step;
  `SetValue` sets it without calling `onChange`, and `GetValue` and `SetEnabled` go with it. Set `tooltipText` for
  a tooltip. Classic draws the Interface Options slider; other skins without one get Material's track and handle.
- `S.ProgressBar(parent, width, height)`: a bar showing how much of something is done, 4 tall unless `height` says
  otherwise. `SetValue(done, total)` fills it to that share (empty when there's nothing to do) and turns it the
  `good` color once everything is done; `GetValue` gives the share. Setting the same value again does nothing, so
  it's fine to call every frame. Skins without their own get Material's flat track and fill.
- `S.Dropdown(parent, width, onSelect)`: `SetOptions({ { value, text, tooltip } })`, then `SetText` for the shown
  choice. Picking an option calls `onSelect(value)`. Opening one dropdown closes the others. An option
  `{ heading = "On You" }` is a dim section label with a rule, shorter than an option and not clickable, for
  sorting a longer menu into groups. The menu doesn't scroll: one too tall for the room below the dropdown (or half
  the screen, if that's more) opens in side-by-side columns, breaking where no heading is left at a column's foot,
  and it stays on screen. Use a picker for long lists of data rather than choices.
- `S.PickerButton(parent, width, getSpec)`: a dropdown-looking button that opens `S.Picker` under it, a searchable,
  scrolling list for long choices (zones, items). `getSpec()` returns the picker's spec each time it opens:
  `items = { { value, text, tooltip, icon, link } }` (or `search(text)` returning items), `placeholder`,
  `isSelected(value)`, `onPick(value)`, `emptyText`, and `multi` to toggle entries and stay open. `SetText` shows
  the current choice. `S.Picker.Open(anchor, spec)` and `S.Picker.Close()` open one from any frame.
- `S.Suggest(input, opts)`: suggestions under an `S.Input` as it's typed in, names starting with the text first,
  then names containing it, with icons. `opts.list()` returns every choice (`{ { text, icon } }`), `max` caps the
  list (8), `separator` makes it complete only the last entry of a list input (`","`), `enabled()` can keep it
  quiet, and `onPick(item, text)` runs after a pick. Tab or Enter takes the highlighted one, the top one unless the
  mouse moved it (Enter then does the input's own Enter), and Escape closes it first. The 3.3.5 client's edit boxes
  keep Up and Down to themselves, so there are no arrow keys; typing more narrows the list. Attach it after setting the input's own Enter, Tab
  and Escape scripts.
- `S.ContextMenu()`: a right-click menu one view's rows share. `menu:Open(owner, options, side)` shows it beside
  `owner`, the clicked row (on its right for side `"RIGHT"`, else its left), with
  `options = { { text, action, disabled, danger, tooltip } }`; picking one closes the menu and runs `action`, and
  `danger` draws it in the error color. It closes like a dropdown's menu, and opening it closes the others.
- `S.Input(parent, name, width, placeholder, maxLetters, lines)`: an edit box with a placeholder. With `lines`
  above 1 it wraps across several lines, and `GetText` turns line breaks into spaces.

### Tables

`S.Table.New(parent, name, width, height, opts)` is a virtual table: a fixed pool of rows drawn over any number of
items, in an `S.Well`, with sortable column headers, a thin scroll bar and the mouse wheel. Its frame is `.frame`.

- `opts.columns`: `{ { key, label, width, justify, sortable, defaultDesc, tooltip, stretch, check, checkTooltip } }`.
  Each column is at least as wide as its header needs, and the one marked `stretch` (else the first, usually the
  primary one) takes the rest.
- A column marked `check` holds a checkbox per row instead of text: `opts.checked(item, key)` returns true or false
  for its state (nil leaves that row without one), `opts.onCheck(item, key)` hears a click (flip your data and call
  `Redraw`), and the column's `checkTooltip` shows when a box is hovered.
- `opts.cell(item, key)` returns a cell's text and color. `opts.rowH` sets the row height (20), and `opts.icons`
  with `opts.icon(item)` puts an icon in the first column that isn't a `check` one.
- `opts.indent(item)` returns how far in a row's name starts, together with its icon and any checkbox before it, for
  rows that belong under another. An item without an icon starts its name where the icon would be.
- `opts.tooltip(tooltip, item)`, `opts.onClick(item, button, row)` (`row` is the clicked row, to open an
  `S.ContextMenu` beside), `opts.isSelected(item)`, `opts.onSort(key, desc)`, and `opts.header(item)` for group
  header rows. Header rows get no tooltip or click unless `opts.headerClicks` is set, for groups that collapse or
  act on all their rows.
- `opts.headerStatus(item)` returns text for the right of a group header, such as a count. `opts.collapsed(item)`
  puts an arrow before each group header's label, pointing right when it returns true; leave a collapsed group's rows
  out of the items yourself.
- `opts.plain`: a bare list, with no well frame and no column headers, for a list inside a menu or popup that
  already has a frame of its own.
- `opts.onMove(from, to)`: rows can be dragged to reorder, through `S.Reorder` below. `from` and `to` are item
  indexes, `to` as it is after the move; the table only reports it, so move the item and call `SetItems` again.
- Methods: `SetItems(items, emptyText, keepScroll)`, `Redraw`, `ScrollTo`, `SetSort`, `SetColumnShown`,
  `SetColumnLabel`, `SetSize(width, height)` (more or fewer rows, and the stretch column takes the change in width),
  `Show` and `Hide`.

### Drag to Reorder

`S.Reorder.New(opts)` lets the rows of any list be dragged into a new order, whether it's an `S.Table`, a scroll
frame of pooled rows or a few fixed frames. A row is any frame with `moveIndex` set to its item's index (nil for a
row that doesn't move, like a header); keep it current as rows are reused. While a row is dragged it dims, an
accent line marks the gap it would land in, its name follows the cursor, and holding it at the top or bottom edge
of the list scrolls. Letting go anywhere drops it.

- `opts.rows`: the array of row frames, pooled ones included. Rows added to it later count too.
- `opts.lineParent`: the frame the drop line draws in, normally the rows' parent, so a scroll frame clips it.
- `opts.area` and `opts.scroll(step)`: the frame whose top and bottom edges scroll the list, and how to scroll it
  (`-1` up, `1` down). Both are optional.
- `opts.onMove(from, to)`: the drop, with `to` as the index after the move. Move the item yourself.
- Methods: `Attach(button, label, row)` makes a button start a drag of `row` (the button itself unless given),
  with `label(row)` as the text by the cursor. `Busy()` is true during a drag and on the frame it ends, so a
  click handler can ignore the release that drops a row.
- `S.Grip(parent, color)`: two columns of three dots, 6 by 12, the usual sign that a handle drags. Muted unless
  `color` says otherwise; `SetColor` recolors it. Use it on a handle when only part of a row starts a drag, like a
  row that's mostly an input.

### Closing Menus and Inputs

A click outside an open menu or popup closes it, and a click outside a focused input clears its focus. A menu
that's covered by another view doesn't close on its own, so call `S.Dismiss()` when a view is replaced: switching
tabs, opening a dialog or closing the window.

- `S.Dismiss()`: closes every menu, clears focus from every input, and runs the `S.OnDismiss` callbacks.
- `S.CloseMenus()`: closes every menu.
- `S.TrackPopup(popup)`: makes your own popup close like a menu. Set `popup.owner` to the button that opens it.
- `S.TrackInput(editBox, area)`: makes your own edit box lose focus like an `S.Input`. `area` is the frame that
  counts as clicking on it, if it's larger than the box.
- `S.OnDismiss(fn)`: runs `fn` on every `S.Dismiss`.

## Tests

The tests load `Style.lua` into a mocked client, so they run without the game:

```bash
py -m pip install lupa
```

```bash
py -I -X utf8 test/run.py
```

## Support

MaterialCraftUI is free. If it saves you time, you can [sponsor its development](https://github.com/sponsors/iExpulsion).

## License

The code is [MIT](LICENSE). The Cognac art in `art/cognac` and `Skins/Cognac` is from
[AttuneNext](https://github.com/speedyrulz/AttuneNext) and isn't covered by it.
Material Design is Google's; this project isn't affiliated with Google.
