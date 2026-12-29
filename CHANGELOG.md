# Changelog

## Unreleased

- **`S.Flex(opts)`:** rows and columns that share out the room they're given by fixed sizes and shares, and follow
  their frame when it's resized.
- **`S.Sizer(window, opts)`:** a corner to drag a window to a new size, with limits and a right-click to reset.
- **`S.Popover(parent, label, width, opts)`:** a button that opens a small panel of controls, such as filters a narrow
  window has no room to show. It takes controls over and gives them back. `opts.up` opens it above its button, for one
  in a footer.
- **Compact Title Bar Settings:** `controls.SetCompact(true)` puts Theme, Size and Snap to Pixels behind one Settings
  button.
- **`S.Settings.WindowPanel(parent, opts)`:** a panel to set a window's anchor, position, size and scale by numbers,
  with Snap to Pixels, Lock Window and Reset. `S.Settings.TitleBar(bar, anchor, window)` puts it behind a Window button
  in place of Size and Snap to Pixels.
- **Windows Kept by an Anchor:** `S.PlaceWindow(frame, spot)` takes a `{ anchor, x, y }`, and
  `S.WindowSpot(frame, anchor)` gives the x and y of where a window is.
- **Resizable Tables and Lists:** `S.Table` and `S.List` have `SetSize(width, height)`. A taller table shows more rows.

## 1.14.0

- **Collapsible Table Groups:** `S.Table` group headers can show an arrow for whether the group is folded
  (`opts.collapsed(item)`) and text on their right, such as a count (`opts.headerStatus(item)`).
- **Indented Table Rows:** `opts.indent(item)` moves a row's name, icon and checkbox in, for rows under another.
- **Checkboxes Before Names:** a table whose first column is a `check` one puts its icons in the column after it.
- **Column Labels:** a column that can't be sorted no longer keeps room for the sort arrow, so a right-aligned label
  lines up with its cells.
- **One-Line Cells:** table text too long for its column is cut with "..." instead of wrapping inside the row.

## 1.13.0

- **Three-Part Tooltips:** every tooltip a control takes (`tooltip`, `tooltipText`, an option's or column's
  `tooltip`) can be plain text or `{ title, text, warning }`: the title in white, the text under it in gray and the
  warning in the warning color, each part optional. Plain text works as before.
- **`S.ShowTip(owner, anchor, tip)`:** shows either form on GameTooltip, for tooltips on your own frames.

## 1.12.0

- **Fields on Your Own Frames:** `S.Field(frame)` draws the skin's one-line text field on any frame, for edit boxes
  `S.Input` didn't make, with `frame:SetFocused(on)` for its focused look.
- **Classic Tabs:** tabs sit side by side with a fill, their lines sharp, and the open one runs into the page, with the
  bar's line broken under it. They were squashed, spread apart and floating over an unbroken line. `S.Tab` takes the
  bar's rule as a third argument when it isn't on the tabs' parent.
- **DragonUI Dropdowns:** as tall and wide as buttons. Their art is a third shadow, which now hangs outside.
- **DragonUI Title Bars:** titles and buttons sit in the middle of the band, with its rail just below the bar. They sat
  about 3 pixels low. A skin's `line` can return how far a rule hangs past its bar.
- **DragonUI Progress Bars:** thin ones have a plain track. Their 1 pixel frames could swallow the inside, so an empty
  bar looked full.
- **Short Painted Frames:** a nine-slice's corners shrink to fit a frame too short for them, where they overlapped.

## 1.11.0

- **DragonUI Skin:** a skin matching the DragonUI addon, drawn from DragonUI's own art: metal-framed windows on
  rock with a title band sized to the title bar, diamond-studded popups, red buttons, dark dropdowns, minimal
  checkboxes, sliders and scroll bars, options tabs and list highlights, and gold menu headings. It's offered only
  while DragonUI is loaded; list DragonUI under your `.toc`'s `OptionalDeps`.
- **Cognac Scroll Thumbs:** Cognac's scroll bars have a painted gold capsule for a thumb, lit on hover, on its faint
  flat track. `tools/pack_art.py` can turn a piece upright (`"rotate": 90`).
- **Skin Hooks:** skins can draw scroll bars (`scrollBar`, `paintScrollBar`) and dropdown buttons (`dropdown`), color
  dropdown menu headings (`menuHeading`), and tell a rule under a header from one over a footer (`line`'s `where`).
- **Saved Skin Kept:** a saved skin that isn't there for a session (one that needs another addon) stays saved, and
  Material draws until it's back. The title bar's Theme button says so on hover (`S.Settings.MissingSkin()`).
- **Skins from Other Addons:** any addon can add themes to every addon built on the kit. A Load on Demand addon
  tagged `## X-MaterialCraftUI-Skins: 1` appends its skins to the shared `MaterialCraftUISkins` list, and each copy
  loads it and builds them with its own kit in `S.Settings.Use` (or `S.LoadOutsideSkins()`), whatever the load
  order. Skins are versioned by `S.SKIN_API` (1). The guide for skin authors is `docs/SKINS.md`, and
  `examples/MaterialCraftUISkinPack` is a working pack with two themes, which the demo lists when it's installed.
- **Skin Fallbacks:** every drawing function is optional now. A skin leaves out any family (a builder and its
  painter, such as `button` and `paintButton`) and Material draws it; a skin with only a scheme is a whole theme.
- **Atlases from Elsewhere:** `S.RegisterAtlas` takes the texture's full path as a fourth argument, and
  `tools/pack_art.py` writes a skin pack's atlas when its `pieces.json` has a `path`.
- **Menus Fit Their Items:** a dropdown menu grows wider than its dropdown to fit its longest item, measured uncut
  with the new `S.TextWidth(text, size)`, so no item is cut off.
- **Fixed:** a second `S.List` or `S.TextArea` given the same name as an earlier one couldn't scroll, and drove the
  first one's scroll bar instead (the client keeps the first frame of a name). A taken name now gets a number added.
- **Fixed:** hovering a dropdown showed its choice in a tooltip even when the choice fit; it now shows only when the
  choice is cut off.
- **Fixed:** Cognac's button labels sat about a pixel below the middle of their gold plates.

## 1.10.0

- **Table Checkboxes:** an `S.Table` column marked `check` holds a checkbox on each row: `opts.checked(item, key)`
  gives its state (nil for no box on that row), `opts.onCheck(item, key)` hears a click, and `checkTooltip` shows on
  hover. The demo's Items table has one in its Want column.

## 1.9.0

- **Dropdown Headings:** a dropdown option `{ heading = "On You" }` is a section label over the options after it:
  dim, with a rule, shorter than an option and not clickable.
- **Dropdown Columns:** a dropdown menu too tall for the room below it (or half the screen, if that's more) opens in
  columns, so long menus fit at any UI scale. A column never ends on a heading.
- **Suggestions:** `S.Suggest(input, opts)` lists matching choices under an input as you type, with icons: Tab or
  Enter takes the top one (or the one under the mouse), a click picks any, and a list input (`"A, B"`) completes only
  its last entry.
- **Fixed:** a dropdown menu opened near the bottom of the screen ran off it; it now moves up to stay on screen.

## 1.8.1

- **Fixed:** with a UI addon that sets the UI scale itself (DragonUI), windows given `S.PixelScale` kept the size
  worked out for the old scale until Snap to Pixels was toggled. They now follow `UIParent:SetScale` too.

## 1.8.0

- **Progress Bars:** `S.ProgressBar(parent, width, height)`, a bar filled to how much of something is done
  (`SetValue(done, total)`), in the accent color, then the good color once everything is done. Skins can draw
  their own with `progressBar(p)` and `paintProgress(p)`; the others get Material's flat track and fill.

## 1.7.1

- **Fixed:** a button, checkbox, slider, input, row or navigation entry built before the saved skin goes on (an
  Interface Options panel made at file load) raised an error when hovered under another skin, such as Classic. Each
  is now painted by the skin that built it.

## 1.7.0

- **Navigation Icons:** `S.NavEntry` takes an optional icon, drawn where the skin puts the label, with the label
  moved right of it.
- **Sticky Group Headers:** `S.Table`'s `stickyHeaders` option keeps the header of the group you've scrolled into on
  the top row, with a rule under it, until the next group's header reaches the top.
- **Group Colors:** red, blue, green and yellow theme roles (`S.colors.red` and so on) for telling groups apart, and
  `S.Table`'s `headerColor` option, which colors a group header's label and draws a rule under it in that color.
  The Classic skin has its own brighter set.
- **Lists:** `S.List`, for short mixed lists beside `S.Table`'s data grids: rows of different heights (two-line
  rows, gaps above headers), checkboxes, collapse marks, icons, an X on hover to remove a row, cursor drops,
  drag to reorder, colored headers and `SetSticky` headers. `S.List.AutoHideBar` gives any scroll frame a bar that
  only shows when there's something to scroll. Moved here from addons that each kept a copy. Rows hover in the skin's own row highlight, and only one row at a time: moving down a list
  could leave the row above lit along with the one under the mouse.
- **Settings:** `S.Settings` keeps the player's look in the addon's saved table: the skin (a change offers a
  reload), the window size and pixel snapping, with defaults filled in. `S.Settings.TitleBar` builds a window's
  Theme and Size dropdowns and Snap to Pixels box, which follow changes made elsewhere. Frames made through
  `S.Settings.PixelScale` can pass a function that puts them back after their scale changes.
- **Minimap Button:** `S.MinimapButton`, the round minimap button with an icon: drag moves it around the edge of any
  minimap shape, Shift-drag frees it, and its spot and visibility are saved in a table the addon gives it.
- **Text Areas:** `S.TextArea`, a scrolling multi-line edit box in a well, for notes and export strings.
- **Skinned Rows:** list and table rows hover and show selection in the skin's own look, through `S.Row` and
  `S.PaintRow` and the skins' optional `row` and `paintRow`. Classic keeps the selected row lit in the quest log's
  gold highlight and Cognac puts its selected chip under it, as their navigation entries do; Material and Material
  Glass keep the tint, with the accent bar on a selected list row. Tables hovered in a plain wash before.
- **Theme Previews:** hovering a theme in the Theme dropdown shows a small card drawn in that theme beside the menu
  (a window with buttons, a checkbox and a selected and a hovered row), so players can see it before reloading.
  `S.SkinPreview(key, roles)` builds one, `S.Settings.SkinOptions()` gives the dropdown options with previews, and
  dropdown options take `preview`.
- **Scroll Tracks:** the `scrollTrack` color role, which each skin sets: dark in Classic, a faint gold in Cognac.
- Tables check their own options rather than row fields for header rules, so test mocks that invent fields don't
  trip them.
- **Demo:** icons in the navigation, a Groups page with colored, sticky headers that fold their group, and a List
  page.

## 1.6.0

- **Wrapped Text:** `S.Wrapped` is text that wraps to its width, inside long words too, and measures how tall its
  lines are.
- **Stacks:** `S.Stack` places rows top to bottom, each under the one before, so text that wraps to more lines
  pushes everything under it down, and returns where the column ends so a dialog can size itself to fit. It starts
  inside the skin's inset, so a skin with a thicker frame gets a narrower column instead of text past its edge.
- **Demo:** a Text page whose dialog grows and shrinks with its text.

## 1.5.0

- **Material Glass Skin:** Material's controls on see-through glass. Windows are a translucent pane with a faint
  cloudy frost, a soft sheen and a lit top edge; buttons are faint fills with the same edge; lists, inputs and menus
  stay nearly solid so their text reads over anything. It takes your scheme like Material does, in
  `Skins/MaterialGlass`.
- **Context Menus:** `S.ContextMenu` is a right-click menu for a list's rows: options with an action each, which can
  be disabled or drawn as dangerous, opened beside the clicked row on either side. It closes like a dropdown's menu.
  It started as QuestGPS's tracker menu.
- **Table Clicks:** `S.Table`'s `onClick` also gets the clicked row, to open a context menu beside it.
- **Clickable Group Headers:** `S.Table`'s `headerClicks` option gives group header rows their tooltip and click
  again, for groups that collapse or act on all their rows. 1.4.0 had turned them off for every table.
- **Demo:** a Layout page with tabs, a list dragged into order, single and multi pickers and split panes; a
  right-click menu on the Items table; a window Size dropdown; and Material Glass in the theme dropdown.

## 1.4.1

- **Window Scale Anchors:** `S.SetWindowScale` keeps each window's own anchor point in place, so a window pinned by
  its top right corner, such as a tracker, grows to the left instead of drifting sideways each time the size changes.

## 1.4.0

- **Window Scale:** `S.SetWindowScale` makes every window given `S.PixelScale` bigger or smaller than its designed
  size, for large screens and players who want bigger text. Windows keep their spot on the screen as they resize.
- **Table Group Headers:** `S.Table`'s group header rows no longer call `tooltip` or `onClick`, which were handed
  the header item as if it were a row's.

## 1.3.0

- **Pickers:** `S.Picker` is a searchable, scrolling list that opens under a button like a dropdown, for choices
  too many for a dropdown's menu, and `S.PickerButton` is the dropdown-looking button that opens it. It filters as
  you type and can toggle several entries in multi mode.
- **Sliders:** `S.Slider` is a horizontal slider that snaps to its steps and shows its value beside it, formatted
  as you like. Material draws a thin track with an accent fill and handle, and Classic the Interface Options
  slider; skins can draw their own with `slider` and `paintSlider`. The demo's Forms page shows two.
- **Dropdowns in scroll frames:** a dropdown's menu now opens on UIParent at the dropdown's scale. Inside a scroll
  frame it stayed in the scroll frame's layer, under the controls below it, and was cut off at the frame's edge.

## 1.2.0

- **Drag to Reorder:** `S.Reorder` lets the rows of any list be dragged into a new order, and `S.Table`'s
  `onMove(from, to)` option uses it. The dragged row dims, an accent line shows where it will land, its name
  follows the cursor, and holding it at the top or bottom edge scrolls the list. Group header rows don't drag, and
  the release that ends a drag isn't a click. `S.Grip` draws the dotted grip for a drag handle.

## 1.1.0

- **Skins:** `S.UseSkin` switches how controls are drawn, not just their colors. Material, the flat look, is built
  in and stays the default. `S.Skins` lists them for a picker and `S.RegisterSkin` adds one.
- **Cognac Skin:** painted gold frames, plates and chips on dark glass, in `Skins/Cognac`.
- **Classic Skin:** the default UI's own look, in `Skins/Classic`: dialog-box windows, red panel buttons, gold text,
  tooltip-bordered menus and lists, the quest log's row highlight, and the Interface Options tabs, all from
  textures the client ships. A black fill over the see-through dialog background keeps windows and popups readable.
- **Skin-Aware Helpers:** `S.Frame`, `S.Well`, `S.Sidebar`, `S.NavEntry`, `S.Tab` and `S.Highlight` draw window
  frames, wells, sidebars, navigation entries, tabs and hover states in the current skin, and `S.metrics` says how much room a skin's border needs.
- **Tables:** `S.Table` is a virtual table with sortable, stretching columns, icons, group header rows, selection,
  a thin scroll bar and the mouse wheel, drawn in the current skin's well. The demo's Items page uses it.
- **Skinned Menus, Checkboxes and Dividers:** dropdown menus draw in the skin's menu style, and skins can draw
  checkboxes and the dividers under title bars, table headers and beside section headings. Classic and Cognac
  leave out the title bar rule; Cognac draws its gold divider, bezel checkboxes and card-framed text boxes, and its
  menus in the chamfered frame of the tooltip art. `S.Table`'s `plain` option is a bare list for inside a menu.
- **Vertical Dividers:** `S.VerticalDivider` divides two panes side by side: a 1px line, or Cognac's gold spear.
- **Pixel Alignment:** `S.PixelScale` scales a window so its units are whole screen pixels, so every edge and 1px
  border inside it lands on real pixels; `S.SnapPosition`, `S.PixelSize` and `S.Snap` go with it. The demo uses it.
- **Window Placement:** `S.PlaceWindow` puts a window at the shared default spot, top middle of the screen.
- **New Color Roles:** `rowHover`, `rowSelected`, `navSelected`, `arrow`, `scrollThumb` and `scrollThumbHover`.
- **Atlas Packer:** `tools/pack_art.py` packs a skin's art into one texture, shrinking each piece cleanly to suit
  the size it's drawn at, since the client has no mipmaps for TGA textures. `S.Art`, `S.PlaceArt`, `S.ArtPart` and
  `S.NineSlice` draw from it.
- **Sync Script:** names skins to copy along with the kit.
- **Multi-Line Inputs Keep Their Height:** a multi-line edit box sizes itself to its text, so a tall `S.Input`
  shrank or grew with what it held, and layouts and anything anchored below it used the wrong height. The edit box
  is now pinned inside `e.box`, a frame at the height asked for that its box is drawn on, and placing or sizing the
  input places or sizes `e.box`. Its text sits inside a skin's well frame.
- **Demo:** the theme dropdown includes Cognac and Classic.

## 1.0.0

The first public release.

- **Color Roles:** window, sidebar, panel and well surfaces, borders, an accent, text, and good, warning and bad
  colors, all drawn from Material 3 roles. The default is Material 3's baseline dark scheme.
- **Themes:** `S.SetTheme` swaps in your own accent or a whole Material 3 scheme. An accent given without
  `onPrimary` gets readable text worked out for it.
- **Controls:** buttons in five kinds (primary, secondary, ghost, danger and selected) with one shared disabled
  look, checkboxes, dropdowns, and one-line or multi-line inputs with placeholders.
- **Dismissing:** menus, popups and inputs let go on a click anywhere else, and `S.Dismiss` closes them all when a
  view changes. Nothing takes focus on its own.
- **Fonts:** the client's own fonts without their drop shadow, read again when UI addons such as ElvUI restyle them.
  Font objects are named after the addon that loads the kit.
- **Item Qualities:** `S.QualityColor` caches each quality's color and gives heirloom items their link color, which
  the 3.3.5 client's table leaves out.
- **Demo Addon:** `demo/MaterialCraftUIDemo` shows every control in one window, with a theme switcher. Type `/mcui`.
- **Sync Script:** `tools/sync_style.py` copies the kit into an addon and stamps the version it came from.
