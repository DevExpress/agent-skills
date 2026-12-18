# Generating ExpressBars Components in DFM — DevExpress ExpressBars (VCL)

Most of this skill builds bars, Ribbons, and status bars in code (`.pas`/`.cpp`). This reference covers the
design-time path: **writing or editing the `.dfm` text directly** — for a new form, or to fix a specific line
in an existing `.dfm`. ExpressBars streams to `.dfm` in a
few non-obvious ways that differ from plain VCL controls; get these wrong and the form fails to load or
silently shows an empty toolbar/Ribbon group.

> Verify the result before reporting success: build the project, then run
> `scripts/check-form-load.ps1`. Building alone proves little — the compiler checks only `.dfm` syntax; the form's stream
> loader does, at run time.

## When You Need This

- Hand-author ExpressBars `.dfm` blocks (owned components, item links, final state, which properties go where)

## The Owned-Sub-Component Pattern (`Bars`, `Items`, `Tabs`)

Unlike most VCL collection properties, `TdxBarManager.Bars`, `TdxBarManager.Items` (every bar item), and
`TdxRibbon.Tabs` are **not** written inline as `<item ... end>` collection entries in the `.dfm`. Each
`TdxBar`, each bar item (`TdxBarButton`, `TcxBarEditItem`, `TdxBarSubItem`, ...), and each `TdxRibbonTab`
is a genuine named component **owned by the form** (create it in code with the form as owner, e.g.
`TdxBarLargeButton.Create(Self)`; an item owned by the manager is not written to the `.dfm`). The
manager/Ribbon streams it (via `GetChildren`) as its own nested
`object Name: TClass ... end` block, sibling to the manager's/Ribbon's own properties, the same way a
`TButton` on a form appears as a nested object under `object Form1: TForm1`.

(See [A toolbar with two buttons](dfm-worked-examples.md#a-toolbar-with-two-buttons) below.)

Because of this, **every `TdxBar` and every bar item needs its own unique, explicit `Name`** — that name
is how `ItemLinks` (below) finds it. A design-time drop always gets one automatically; a hand-authored or
generated `.dfm` must set one explicitly.

## `ItemLinks` and `Groups` Are Real Collections — Linked by Name String

A toolbar's/submenu's `ItemLinks`, and a Ribbon tab's `Groups`, *are* ordinary `<item ... end>` collections
— but their entries don't nest the target component inline. Instead each entry references it **by name**,
through a string property that is the DFM-only twin of the object-reference property you'd set in code:

| Code-time property (object reference) | DFM-time property (string) | Found on |
|---|---|---|
| `TdxBarItemLink.Item` *(implicitly, via `AddButton`/`Add(AItem)`)* | `ItemName` | `TdxBarItemLink` (inside `ItemLinks = <...>`) |
| `TdxRibbonTabGroup.Toolbar` | `ToolbarName` | `TdxRibbonTabGroup` (inside a tab's `Groups = <...>`) |
| `TdxStatusBarToolbarPanelStyle.Toolbar` | `PanelStyle.ToolbarName` | a `TdxRibbonStatusBar` panel ([example](dfm-worked-examples.md#a-ribbon-status-bar-with-a-toolbar-panel-verified)) |

Not every toolbar reference has a twin: `TdxRibbon.QuickAccessToolbar.Toolbar` (also `TabAreaToolbar.Toolbar`)
is a plain component reference — `QuickAccessToolbar.Toolbar = barQAT`, no quotes.

(See [A Ribbon with one tab, one group, one toolbar](dfm-worked-examples.md#a-ribbon-with-one-tab-one-group-one-toolbar) below; each `TdxRibbonTab` is a nested owned component, only its `Groups` uses `<item ... end>`.)

> **There is no compile-time or load-time check that `ItemName`/`ToolbarName` actually resolves.** A typo,
> or a name that doesn't match any component in the same form, simply leaves that link/group empty when
> the form loads — it does not raise an error. If a toolbar or Ribbon group renders empty after
> hand-editing a `.dfm`, check these string references first.

## Class-Reference Properties Have a String Twin, Too

The same "object/class reference in code, string in the `.dfm`" pattern recurs for anything that assigns
a *class*, not just a component:

| Code-time property (class reference) | DFM-time property (string) | Found on |
|---|---|---|
| `TcxCustomBarEditItem.PropertiesClass` | `PropertiesClassName` | `TcxBarEditItem` (see [bar-in-place-editors.md](bar-in-place-editors.md)) |
| `TdxStatusBarPanel.PanelStyleClass` | `PanelStyleClassName` | `TdxStatusBarPanel` (see [status-bar.md](status-bar.md)) |

The Form Designer always writes the `...ClassName` string form; write that form too when hand-authoring.
Nested settings on the resolved object stream as dotted paths, e.g. `PanelStyle.Alignment = taRightJustify`
or `Properties.MinValue = 0` — exactly like any other sub-object property.

### Pitfall: PropertiesClassName and PanelStyleClassName need the class linked in

These are plain strings — nothing forces the referenced class to exist. ExpressBars resolves the string to
a registered class when the form loads. If the unit that declares that class (e.g. `cxRichEdit` for
`TcxRichEditProperties`, `dxRibbonStatusBar` for `TdxStatusBarToolbarPanelStyle` — e.g. a toolbar panel
written on a plain `TdxStatusBar`) is not linked into the project,
the class is not registered and there is **no "class not found" error**:

- with no `Properties.*`/`PanelStyle.*` lines, the form loads silently with `Properties`/`PanelStyle` = `nil`
  — the editor/panel is missing, and code that touches it raises an access violation;
- with such lines, loading fails with `Error reading cxBarEditItem1.Properties.ReadOnly: Invalid property path.`
  (status bar: `Error reading dxStatusBar1.Panels: Error reading TdxStatusBarPanel.PanelStyle.ToolbarName:
  Invalid property path.`).

`cxBarEditItem` itself links most standard editors (spin, calc, track bar, MRU, shell combo, …); rich edit
and other less common editors need their unit added. Cross-check every
`...ClassName` string against the unit table in
[bar-in-place-editors.md](bar-in-place-editors.md#choosing-an-editor) (other editors: use MCP).

## A `.dfm` Stores Final State — Do Not Transcribe Code Steps

Code samples in this skill create components step by step; a `.dfm` holds only the **state each component
has after loading** — nothing runs between property lines. When turning a code sample into `.dfm` text,
write the final value of every property and drop the procedural steps:

| In code | In the `.dfm` |
|---|---|
| `Bar.Visible := False` … dock … `Bar.Visible := True` | `Visible = True` (final value only) |
| `BeginUpdate` / `EndUpdate`, `try`/`finally` | Nothing — streaming already batches the load |
| `TdxBarManager.Create(Self)`, `Bars.Add`, `ItemLinks.AddButton` | Nested `object ... end` blocks and `ItemLinks = <item ... end>` entries |
| `Ribbon.Parent := Self` | Nothing — nesting under the form sets the parent |
| `Group.ToolBar := FileBar` (object reference) | `ToolbarName = 'FileBar'` (string) |
| `Item.OnClick := SaveClick` | `OnClick = SaveClick` + the published method in the form class |
| A value assigned and later overwritten | Only the last value |

Also the reverse: a property that is not published (`UseGlobalSkin`, class properties) can appear in code
but never in the `.dfm`.

## Which Properties Belong to Which Object — Do Not Copy Between Blocks

A toolbar (`TdxBar`), a bar item (`TdxBarButton`, `TcxBarEditItem`, ...), and an item link (`<item>` inside
`ItemLinks`) are three unrelated classes that sit next to each other in the `.dfm`. Never copy a property line
from one kind of block to another because it "looks like boilerplate" — the compiler checks only `.dfm`
syntax, and an unknown property fails only when the form loads. Published properties per class (2026.1):

| Block | Valid properties (published) | Common mistakes |
|---|---|---|
| `object ...: TdxBar` | `AllowClose`, `AllowCustomizing`, `AllowQuickCustomizing`, `AllowReset`, `AlphaBlendValue`, `BackgroundBitmap`, `BorderStyle`, `Caption`, `CaptionButtons`, `Color`, `DockControl`, `DockedDockControl`, `DockedDockingStyle`, `DockedLeft`, `DockedTop`, `DockingStyle`, `FloatLeft`, `FloatTop`, `FloatClientWidth`, `FloatClientHeight`, `Font`, `Glyph`, `Hidden`, `Images`, `IsMainMenu`, `ItemLinks`, `KeyTip`, `MultiLine`, `NotDocking`, `OldName`, `OneOnRow`, `RotateWhenVertical`, `Row`, `ShowMark`, `SizeGrip`, `UseOwnFont`, `UseRecentItems`, `UseRestSpace`, `Visible` (**Boolean**), `WholeRow` | **No `Category`** (items only); no `Hint`, `Enabled`, `OnClick` |
| `object ...: TdxBarButton` (common `TdxBarItem` part) | `Action`, `Align`, `Automation`, `AutomationEvents`, `Caption`, `Category`, `Description`, `Enabled`, `HelpContext`, `Hint`, `KeyTip`, `MergeKind`, `MergeOrder`, `ScreenTip`, `Style`, `Visible` (**`TdxBarItemVisible`**: `ivAlways`/`ivNever`/`ivInCustomizing`/`ivNotInCustomizing`; default `ivAlways`), `OnDestroy`, `OnGetScreenTip` | `Visible = True` is wrong here (use `ivAlways` or omit) |
| ...plus `TdxBarButton`/`TdxBarLargeButton` | `AllowAllUp`, `ButtonStyle`, `CloseSubMenuOnClick`, `Down`, `DropDownEnabled`, `DropDownMenu`, `Glyph`, `GroupIndex`, `ImageIndex`, `LargeGlyph`, `LargeImageIndex`, `Lowered`, `PaintStyle`, `RepeatClick`, `ShortCut`, `UnclickAfterDoing`, `OnClick` | Other item classes have their own extras — confirm via MCP |
| `item` in `ItemLinks = <...>` | `ItemName` (string), `Visible` (**Boolean**), `BeginGroup`, `ButtonGroup`, `Distributed`, `ImageIndex`, `MostRecentlyUsed`, `Position`, `UserCaption`, `UserDefine`, `UserGlyph`, `UserPaintStyle`, `UserWidth`, `ViewLayout`, `ViewLevels` | No `Caption`/`OnClick` — those live on the item. A `User*` value needs its flag in `UserDefine` (`[udCaption]`, `[udWidth]`, ...) |

Three different `Visible` types in one file: `TdxBar.Visible` and link `Visible` are Boolean (`True`/`False`);
item `Visible` is an enum (`ivAlways`). A property not listed here: look it up (skill → MCP) before writing it.

**`TdxRibbon`, `TdxStatusBar` and `TdxRibbonStatusBar` have no `Align`**: they dock to the top/bottom edge
themselves, and an `Align = alTop`/`alBottom` line fails the form load with "Property Align does not exist".
**Replacing an existing control** (a label becomes the status bar, a main-menu bar gives way to a Ribbon): delete
the old block and write a new one from a verified sample — never rename the class of the old block, because its
lines (`Align`, `Caption`, `Style.*`, `Properties.*`, `TabOrder`) do not exist on the new class.

Complete `.dfm` blocks (toolbar, Ribbon, status bars, bar edit item) and ExpressBars form-load troubleshooting: [dfm-worked-examples.md](dfm-worked-examples.md).

## Wiring Event Handlers by Hand

The IDE adds a handler method to `.pas`/`.cpp` **and** the `OnXxx = HandlerName` line in the `.dfm` in one
step. Editing the files does neither for free — do both yourself, and in the same edit:

1. Add `OnXxx = HandlerName` on the component's `.dfm` object block (see `OnClick = dxBarButton1Click`
   above).
2. Declare and implement the matching method in the owning form's `.pas`/`.h`+`.cpp`, with the exact
   signature the event type expects (`TNotifyEvent` for most `OnClick`/`OnChange` handlers).

The compiler will not catch a missing link in either direction: a handler method that exists but isn't
referenced from the `.dfm` compiles cleanly as dead code, and an `OnXxx = HandlerName` line with no
matching method fails only when the form is loaded/streamed, not at compile time. (The same rule applies
to any hand-authored editor event wiring.)

## Checklist for Hand-Authoring or Generating ExpressBars DFM

1. Give the bar manager, every `TdxBar`, and every bar item an explicit, unique `Name` (valid Delphi
   identifier) — `ItemLinks`/`Groups` resolve by name string, not by position.
2. Nest `TdxBar`/bar item components *inside* `object dxBarManagerN: TdxBarManager ... end`; nest
   `TdxRibbonTab` components *inside* `object dxRibbonN: TdxRibbon ... end`. Do not try to write them as
   `<item ... end>` collection entries — the manager/Ribbon does not stream them that way. A `TdxBar` block
   outside the manager block (for example, directly under the form) crashes the form load (verified).
3. For `ItemLinks`/`Groups` entries, use the string form (`ItemName`, `ToolbarName`), not an object
   reference — the object-reference property only exists at run time, after resolution.
4. For a class-reference property (`PropertiesClass`, `PanelStyleClass`), write the string form
   (`PropertiesClassName`, `PanelStyleClassName`) and confirm the declaring unit is in the project's
   `uses`/`#include` somewhere.
5. Add `OnXxx = HandlerName` on the `.dfm` object **and** the matching method in `.pas`/`.cpp` together —
   never one without the other.
6. Keep the owning form's `uses`/`#include` in sync with every unit implied by the `.dfm`: `dxBar`,
   `dxRibbon`, `dxStatusBar`/`dxRibbonStatusBar`, `cxBarEditItem`,
   and the unit for each `...ClassName` string used.
7. Write only **published** properties, and only on the class that declares them
   ([table](#which-properties-belong-to-which-object--do-not-copy-between-blocks)) — e.g. `Category` goes on
   items, never on a `TdxBar`. Public-only members — e.g. `TdxRibbon.UseGlobalSkin`, the
   `DefaultUseGlobalSkin` class properties — are not streamed; a `.dfm` line for one fails with "Property
   ... does not exist" on load. If such a value is really needed, set it in code (`FormCreate`). Unsure
   whether a property is published? Check this skill, then the MCP; open the source only if the MCP
   cannot answer (lookup order in [SKILL.md](../SKILL.md#devexpress-documentation-mcp)).
8. Verify at run time: build the project, then run `scripts/check-form-load.ps1 -Exe <built exe>` (see rule 6 in
   [SKILL.md](../SKILL.md#constraints--rules)) — a bad property/collection/nesting raises a stream-read error
   when the form is created, never a compile error.
