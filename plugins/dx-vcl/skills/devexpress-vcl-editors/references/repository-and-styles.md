# Repository Items & Styles — DevExpress ExpressEditors (VCL)

ExpressEditors lets you centralize editor configuration and appearance:
- a **`TcxEditRepository`** stores reusable **`TcxEditRepositoryItem`** settings shared by many editors;
- a **`TcxEditStyleController`** applies a shared look-and-feel/skin to associated editors.

> The app-wide skin and palettes, custom skins, the Skin Editor, and high DPI belong to the
> `devexpress-vcl-appearance` skill; Icon Library icons and image lists to the `devexpress-vcl-icon-library` skill.

## When You Need This

- `TcxEditRepository` items, `TcxEditStyleController`, `Style.*`, per-control skin override

## Key Classes and Units

| Class | Unit | Purpose |
|---|---|---|
| `TcxEditRepository` | `cxEdit` | Container of reusable editor settings |
| `TcxEditRepositoryItem` | `cxEdit` | A single reusable editor configuration |
| `TcxEditStyleController` | `cxEdit` | Applies a shared style/skin to associated editors |

## Basic Usage: shared style/skin

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxEdit,       // Declares the TcxEditStyleController class
  cxSpinEdit,   // Declares the TcxSpinEdit class
  cxTextEdit,   // Declares the TcxTextEdit class
  dxSkinsForm;  // Declares the TdxSkinController class

procedure TMyForm.FormCreate(Sender: TObject);
begin
  dxSkinController1.SkinName := 'WXICompact';  // run-time skin switch; a fixed app skin goes in Project Settings (.dxsettings)
  // Specify a different skin for an edit style controller component
  cxEditStyleController1.Style.LookAndFeel.SkinName := 'Office2019Black';
  // Associate a style controller with three spin editors
  cxSpinEdit1.Style.StyleController := cxEditStyleController1;
  cxSpinEdit2.Style.StyleController := cxEditStyleController1;
  cxSpinEdit3.Style.StyleController := cxEditStyleController1;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxEdit.hpp"
#include "cxSpinEdit.hpp"
#include "cxTextEdit.hpp"
#include "dxSkinsForm.hpp"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  dxSkinController1->SkinName = "WXICompact";  // run-time skin switch; a fixed app skin goes in Project Settings
  cxEditStyleController1->Style->LookAndFeel->SkinName = "Office2019Black";
  cxSpinEdit1->Style->StyleController = cxEditStyleController1;
  cxSpinEdit2->Style->StyleController = cxEditStyleController1;
  cxSpinEdit3->Style->StyleController = cxEditStyleController1;
}
```

***

## Repository Items

A `TcxEditRepository` holds repository items, one item class per editor kind. The class names are irregular
(`TcxEditRepositoryDateItem`, `TcxEditRepositoryCheckComboBox`, `TcxEditRepositoryButtonItem` for `TcxButtonEdit`, …).
Take every class and unit from the **Repository item** columns of
[in-place-editor-catalog.md](in-place-editor-catalog.md#complete-in-place-editor-table), never from a name pattern.
Each item's `Properties` holds the shared settings. Uses:

1. **Shared or alternative settings for standalone editors**: set `Editor.RepositoryItem`; the editor then uses the item's
   `Properties` (edit the item, and every linked editor picks up the change; the editor's own `Properties` are
   ignored while an item is assigned). `Editor.RepositoryItem := nil` (`NULL` in C++) restores the editor's own
   `Properties`, which are kept unchanged meanwhile. To switch editors between two configurations at run time, keep
   one item per editor and toggle `RepositoryItem` between the item and `nil`.
   Events are the exception: a `Properties.OnChange`/`OnValidate`/... handler on the **item** fires for every
   linked editor (`Sender` = the editor), and a handler left on the editor's own `Properties` still fires too.
2. **In-place editor type + settings for container columns** (grid/tree list/vertical grid): set the column's
   `RepositoryItem` instead of `PropertiesClass`. Only one editor instance per column exists at a time; other cells
   are painted from the item's `Properties`.

In the `.dfm`, item blocks are nested inside the `TcxEditRepository` block ([design-time-dfm.md](design-time-dfm.md)).
Each item takes the same `Properties.*` lines as its editor. A verified block with the less common item kinds:

```dfm
object cxEditRepository1: TcxEditRepository
  Left = 304
  Top = 128
  PixelsPerInch = 96
  object cxEditRepository1BarCodeItem1: TcxEditRepositoryBarCodeItem
    Properties.BarCodeSymbologyClassName = 'TdxBarCodeQRCodeSymbology'
    Properties.ShowText = False
  end
  object cxEditRepository1MRUItem1: TcxEditRepositoryMRUItem
    Properties.LookupItems.Strings = (
      'Blue'
      'Green')
    Properties.OnButtonClick = cxEditRepository1MRUItem1PropertiesButtonClick
  end
  object cxEditRepository1PopupItem1: TcxEditRepositoryPopupItem
    Properties.PopupControl = Panel1
  end
  object cxEditRepository1RichItem1: TcxEditRepositoryRichItem
  end
  object cxEditRepository1ShellComboBoxItem1: TcxEditRepositoryShellComboBoxItem
  end
  object cxEditRepository1RatingControl1: TcxEditRepositoryRatingControl
    Properties.FillPrecision = rcfpExact
    Properties.ItemCount = 7
    Properties.Step = 0.100000000000000000
  end
  object cxEditRepository1TrackBar1: TcxEditRepositoryTrackBar
    Properties.Max = 10
  end
  object cxEditRepository1ExtLookupComboBoxItem1: TcxEditRepositoryExtLookupComboBoxItem
    Properties.DropDownSizeable = True
    Properties.View = GridViewRepositoryDBTableView
    Properties.KeyFieldNames = 'ID'
    Properties.ListFieldItem = GridViewRepositoryDBTableViewLASTNAME
  end
end
```

Units for this block: `cxEditRepositoryItems` (barcode, MRU, popup), `cxExtEditRepositoryItems` (rich, rating, track bar),
`cxShellEditRepositoryItems` (shell combo), `cxDBExtLookupComboBox` (ext lookup; its `View` is a Data Grid View — see
[lookup-editors.md](lookup-editors.md#tcxextlookupcombobox-unit-cxdbextlookupcombobox)).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxEdit, cxEditRepositoryItems;
var
  AItem: TcxEditRepositoryMemoItem;
begin
  AItem := cxEditRepository1.CreateItem(TcxEditRepositoryMemoItem) as TcxEditRepositoryMemoItem;
  AItem.Properties.ScrollBars := ssVertical;
  AItem.Properties.VisibleLineCount := 8;
  cxMemo1.RepositoryItem := AItem;               // standalone editor
  cxGrid1TableView1Notes.RepositoryItem := AItem; // grid column
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxEdit.hpp"
#include "cxEditRepositoryItems.hpp"
#pragma link "cxEditRepositoryItems"
TcxEditRepositoryMemoItem *AItem = dynamic_cast<TcxEditRepositoryMemoItem*>(
  cxEditRepository1->CreateItem(__classid(TcxEditRepositoryMemoItem)));
AItem->Properties->ScrollBars = ssVertical;
AItem->Properties->VisibleLineCount = 8;
cxMemo1->RepositoryItem = AItem;
cxGrid1TableView1Notes->RepositoryItem = AItem;
```
***

## Beyond Skins: Direct Style Properties

`Editor.Style` (and `TcxEditStyleController.Style`) is a `TcxEditStyle` object. Besides
`LookAndFeel.SkinName`, it exposes plain, non-skin appearance settings — useful when you want to tweak
one editor's color/font/border without introducing a skin:

| Member | Description |
|---|---|
| `Style.Color` / `Style.BorderColor` | Background and border color |
| `Style.Font` / `Style.TextColor` | Text font and color. Under a skin the skin's text color replaces `Style.Font.Color` — set `Style.TextColor` for a color that must show |
| `Style.IsFontAssigned` (`.dfm` only) | Written by the IDE as `Style.IsFontAssigned = True` after the `Style.Font.*` lines: marks the style font as explicitly set. Write it with every hand-written `Style.Font.*` block |
| `Style.BorderStyle` | Border line style: `ebsNone`, `ebsSingle`, `ebsThick`, `ebsFlat`, `ebs3D`, `ebsUltraFlat`, `ebsOffice11` |
| `Style.Edges` | Which individual borders are drawn: set of `bLeft`, `bTop`, `bRight`, `bBottom` (`[]` = none) |
| `Style.TransparentBorder` (default `True`) | Reserve the border area (padding) even when no border is drawn; `False` = content reaches the edge (non-skinned look) |
| `Style.Shadow` | Drop shadow under the editor (non-skinned look) |
| `Style.HotTrack` (default `True`) | Hot-tracked (mouse-over) appearance; `False` keeps the normal look — common for read-only displays, search boxes, image editors |
| `Style.ReadOnly` | Whether the `StyleReadOnly` child style is used for the read-only state |
| `Style.LookAndFeel.NativeStyle` / `.Kind` / `.SkinName` | Per-control look & feel; `NativeStyle = True` on one control overrides the global skin for it (lets `Style.Color` show) |

`TcxCustomEdit` exposes one `TcxEditStyle` per editor state, all overridable independently of the skin:

| Member | Description |
|---|---|
| `Editor.Style` | Base (normal) state style |
| `Editor.StyleDisabled` / `StyleFocused` / `StyleHot` / `StyleReadOnly` | Per-state style overrides; each falls back to `Style` until you set its own values |
| `Editor.Styles[AState]` | Indexed access to the per-state style by `TcxContainerStateItem` (`csNormal`, `csDisabled`, ...) |

# [Delphi](#tab/tabid-delphi)
```delphi
// Give one text editor a custom color/font without touching the global skin
cxTextEdit1.Style.Color := clInfoBk;
cxTextEdit1.Style.Font.Style := [fsBold];
cxTextEdit1.Style.BorderStyle := ebsUltraFlat;
```
# [C++](#tab/tabid-cpp)
```cpp
cxTextEdit1->Style->Color = clInfoBk;
cxTextEdit1->Style->Font->Style = TFontStyles() << fsBold;
cxTextEdit1->Style->BorderStyle = ebsUltraFlat;
```
***

To apply the same non-skin settings to a group of editors, set them once on a shared
`TcxEditStyleController.Style` and point each editor's `Style.StyleController` at it (same association
mechanism as skins — see [Basic Usage](#basic-usage-shared-styleskin) above). To apply one set of
defaults application-wide instead of to a chosen subset, use `TcxDefaultEditStyleController` in place of
`TcxEditStyleController`.

Priority, highest first: the editor's state styles (`Style`, `StyleDisabled`, `StyleFocused`, `StyleHot`,
`StyleReadOnly`) → the `TcxEditStyleController` in `Style.StyleController` → `TcxDefaultEditStyleController` →
the global skin. `Style.LookAndFeel.Reset` (or that of a state style) drops the local look-and-feel values and
re-applies the global skin/palette.

## Style Sheets (containers)

`TcxStyleRepository` (unit `cxStyles`) holds `TcxStyle` items and style sheets that containers (Data Grid, Vertical
Grid, Tree List) apply through `Styles.StyleSheet`; editors do not use them. To let the end user create or edit a
style sheet at run time, use the stock dialog `ShowcxStyleSheetEditor(AStyleSheet, nil): Boolean` (unit
`cxStyleSheetEditor`; `True` = OK). Create the sheet with `StyleRepository.CreateStyleSheet(<container style sheet
class>)` (the class comes from the container's skill, for example `TcxVerticalGridStyleSheet`), free it when the dialog
returns `False`, and copy an existing sheet with `CopyFrom`.

## Troubleshooting

- **Skin name has no effect**: the skin's `dxSkin<Name>` unit is not linked — it is neither in `uses`/`#include` nor in the `uses` of the generated `<Project>.dxSettings` unit (DevExpress Project Settings); for example, `'WXI'`/`'WXICompact'` → `dxSkinWXI`. Exact unit name: DevExpress Documentation MCP.
- **Different skin than expected**: a controller's `Style.LookAndFeel.SkinName` overrides the global `TdxSkinController.SkinName` for associated editors.
- **Repository item not found**: ensure the `TcxEditRepositoryItem` belongs to a `TcxEditRepository` present on the form/module.
- **`Style.StyleController` or `RepositoryItem` silently has no effect**: both are references
  to another component/item by name. In a hand-authored `.dfm` it's easy to omit the reference or point it at a name that does not exist — the
  form still compiles and loads (no exception), the editor just keeps its own style/settings instead of the
  shared one. Verify the referenced component name in the `.dfm` matches an item that actually exists.
  (A `RepositoryItem` that names an existing item of an **incompatible** type is not silent: form loading
  raises `EcxEditError: The repository item is not acceptable.` — see
  [design-time-dfm.md](design-time-dfm.md).)
