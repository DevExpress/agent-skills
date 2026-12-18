# Office Search Box — DevExpress ExpressBars (VCL)

`TdxOfficeSearchBox` is a search editor (inspired by the **Tell Me** box in Microsoft Office®) that
suggests Ribbon or Toolbar UI commands as the user types. Embed it in a toolbar item container
(`TcxBarEditItem`) and associate it with a command source via `Properties.SearchSource`. This is a special
case of the general `TcxBarEditItem` pattern — see
[bar-in-place-editors.md](bar-in-place-editors.md) for embedding any other ExpressEditors in-place editor
(combo box, spin edit, date edit, ...) on a toolbar or in a Ribbon group the same way.

## When You Need This

- Office "Tell Me" search box

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxOfficeSearchBox` | `dxOfficeSearchBox` | The Office Search Box editor (descends from `TcxCustomTextEdit`) |
| `TdxOfficeSearchBoxProperties` | `dxOfficeSearchBox` | Editor properties, including `SearchSource` |
| `TcxBarEditItem` | `cxBarEditItem` | Toolbar item container that hosts an editor such as the Office Search Box |

## Basic Usage: embed an Office Search Box in a toolbar

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBar, dxOfficeSearchBox, cxBarEditItem;  // Declares TdxBar, TdxOfficeSearchBox, and TcxBarEditItem

procedure TMyForm.FormCreate(Sender: TObject);
var
  ABar: TdxBar;
  ABarItem: TcxBarEditItem;
  ASearchBoxProperties: TdxOfficeSearchBoxProperties;
begin
  ABar := dxBarManager1.Bars.Add;  // Creates a toolbar as a container for the Office Search Box
  ABar.Visible := True;  // Displays the created toolbar container
  ABarItem := ABar.ItemLinks.AddItem(TcxBarEditItem).Item as TcxBarEditItem;
  ABarItem.PropertiesClass := TdxOfficeSearchBoxProperties;
  ASearchBoxProperties := ABarItem.Properties as TdxOfficeSearchBoxProperties;
  ASearchBoxProperties.SearchSource := dxRibbon1;  // Associates the Office Search Box with the Ribbon UI
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#include "dxOfficeSearchBox.hpp"  // Declares the TdxOfficeSearchBox class
#include "cxBarEditItem.hpp"      // Declares the TcxBarEditItem class

// Add the following linker directives to the corresponding CPP source file — this example creates
// TcxBarEditItem and TdxOfficeSearchBoxProperties entirely at runtime (via class references), so nothing
// else in the project pulls in these units otherwise:
#pragma link "cxBarEditItem"
#pragma link "dxOfficeSearchBox"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TdxBar *ABar;
  TcxBarEditItem *ABarItem;
  TdxOfficeSearchBoxProperties *ASearchBoxProperties;
  ABar = dxBarManager1->Bars->Add();  // Creates a toolbar as a container for the Office Search Box
  ABar->Visible = true;  // Displays the created toolbar container
  ABarItem = dynamic_cast<TcxBarEditItem*>(ABar->ItemLinks->AddItem(__classid(TcxBarEditItem))->Item);
  ABarItem->PropertiesClass = __classid(TdxOfficeSearchBoxProperties);
  ASearchBoxProperties = dynamic_cast<TdxOfficeSearchBoxProperties*>(ABarItem->Properties);
  ASearchBoxProperties->SearchSource = dxRibbon1;  // Associates the Office Search Box with the Ribbon UI
}
```

***

### What This Does
Creates a toolbar in `dxBarManager1.Bars`, adds a `TcxBarEditItem` to it, switches that item's editor to
`TdxOfficeSearchBoxProperties`, and points the search box at `dxRibbon1` so it can suggest Ribbon commands
as the user types. Pass a `TdxBarManager` instead of a `TdxRibbon` to `SearchSource` to search a classic
toolbar/menu UI instead. To show it in a Ribbon, see the next section.

## Host It in the Ribbon ("add a search bar to the Ribbon")

The search box lives in a `TdxBar` that is assigned to one of two Ribbon containers:

| Container (Ribbon property → class) | Position | Shown when |
|---|---|---|
| `CaptionAreaSearchToolbar.Toolbar` → `TdxRibbonCaptionAreaSearchToolbar` | Form caption (Office 365 "Search" box); `.Alignment` (`TdxRibbonCaptionAreaSearchToolbarAlignment`) positions it | `Style = rsOffice365` **and** `SupportNonClientDrawing = True` **and** the `TdxRibbonForm`'s `DisableAero = True` |
| `TabAreaSearchToolbar.Toolbar` → `TdxRibbonTabAreaSearchToolbar` | Tab row, right of the last tab ("Tell Me") | **Every style, including the default `rs2007`** (verified with `rs2007`, `rs2016`, `rsOffice365`); no `DisableAero` or `SupportNonClientDrawing` needed; hidden with `ShowTabHeaders = False` |

**Which container to use:** keep the Ribbon's current `Style` and assign `TabAreaSearchToolbar.Toolbar`; use
`CaptionAreaSearchToolbar` only for the caption search box of an `rsOffice365` Ribbon. A toolbar moves between
the containers only when `Style` *changes* (documented: to `rsOffice365`, a tab-area toolbar moves to the
caption area). Assigning does not move it: a toolbar assigned to `CaptionAreaSearchToolbar` under any other
style (for example, the default `rs2007`) stays there and is not shown (verified).

Pitfalls:

- **`Style` defaults to `rs2007`.** A Ribbon dropped in the Form Designer gets `rsOffice365`, but a
  code-created Ribbon or a hand-written `.dfm` without a `Style` line stays `rs2007`. This matters only for
  the caption search box: at `rs2007`, use `TabAreaSearchToolbar` instead of changing `Style`. Read `Style`
  before choosing the container (`uses dxRibbonSkins` for the `rs*` constants in code).
- **`DisableAero` is public, not published** (a `TdxRibbonForm` member): set it in code (`FormCreate`),
  never in the `.dfm`. Every Ribbon form needs it (otherwise Windows keeps its own title bar); without it the
  caption search box is not drawn either.
- The hosting `TdxBar` is a normal toolbar of the manager with `Visible = True`; it is not put in a tab group.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar, dxRibbon, dxRibbonSkins, dxRibbonForm, cxBarEditItem, dxOfficeSearchBox;

procedure TMainForm.FormCreate(Sender: TObject);   // TMainForm = class(TdxRibbonForm)
var
  ABar: TdxBar;
  AItem: TcxBarEditItem;
begin
  DisableAero := True;                          // form property; code only
  dxRibbon1.Style := rsOffice365;               // caption search box needs rsOffice365
  dxRibbon1.SupportNonClientDrawing := True;
  ABar := dxBarManager1.Bars.Add;
  ABar.Caption := 'Search';
  ABar.Visible := True;
  AItem := ABar.ItemLinks.AddItem(TcxBarEditItem).Item as TcxBarEditItem;
  AItem.PropertiesClass := TdxOfficeSearchBoxProperties;
  TdxOfficeSearchBoxProperties(AItem.Properties).SearchSource := dxRibbon1;
  TdxOfficeSearchBoxProperties(AItem.Properties).Nullstring := 'Search';
  TdxOfficeSearchBoxProperties(AItem.Properties).UseNullString := True;
  dxRibbon1.CaptionAreaSearchToolbar.Toolbar := ABar;   // rsOffice365 only; any other style: TabAreaSearchToolbar.Toolbar
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonSkins.hpp"
#include "cxBarEditItem.hpp"
#include "dxOfficeSearchBox.hpp"
#pragma link "cxBarEditItem"
#pragma link "dxOfficeSearchBox"
void __fastcall TMainForm::FormCreate(TObject *Sender)   // TMainForm : public TdxRibbonForm
{
  DisableAero = true;
  dxRibbon1->Style = rsOffice365;
  dxRibbon1->SupportNonClientDrawing = true;
  TdxBar *ABar = dxBarManager1->Bars->Add();
  ABar->Caption = "Search";
  ABar->Visible = true;
  TcxBarEditItem *AItem = (TcxBarEditItem*)ABar->ItemLinks->AddItem(__classid(TcxBarEditItem))->Item;
  AItem->PropertiesClass = __classid(TdxOfficeSearchBoxProperties);
  TdxOfficeSearchBoxProperties *AProps = (TdxOfficeSearchBoxProperties*)AItem->Properties;
  AProps->SearchSource = dxRibbon1;
  AProps->Nullstring = "Search";
  AProps->UseNullString = true;
  dxRibbon1->CaptionAreaSearchToolbar->Toolbar = ABar;
}
```

***

**In a `.dfm`** (verified; pattern from the DevExpress Ribbon form template; `DisableAero := True` still goes in
`FormCreate`):

```dfm
object dxRibbon1: TdxRibbon
  BarManager = dxBarManager1
  Style = rsOffice365
  SupportNonClientDrawing = True
  CaptionAreaSearchToolbar.Toolbar = SearchToolbar
  ...
end
object dxBarManager1: TdxBarManager
  ...
  object SearchToolbar: TdxBar
    Caption = 'Search'
    CaptionButtons = <>
    ItemLinks = <
      item
        Visible = True
        ItemName = 'SearchBoxItem'
      end>
    Visible = True
  end
  object SearchBoxItem: TcxBarEditItem
    Caption = 'Search'
    Category = 0
    PropertiesClassName = 'TdxOfficeSearchBoxProperties'
    Properties.Nullstring = 'Search'
    Properties.SearchSource = dxRibbon1
    Properties.UseNullString = True
  end
end
```

`CaptionAreaSearchToolbar.Toolbar`/`TabAreaSearchToolbar.Toolbar` are object references (no quotes) — unlike
a tab group's `ToolbarName = '...'` string.

**Tab-row search box at any style (verified, no `Style` line = `rs2007`)** — same toolbar and item blocks as
above; the Ribbon block names the tab-area container instead. The tab-row box itself needs neither
`rsOffice365` nor `DisableAero` (the Ribbon form still sets `DisableAero` for its title bar):

```dfm
object dxRibbon1: TdxRibbon
  Left = 0
  Top = 0
  BarManager = dxBarManager1
  TabAreaSearchToolbar.Toolbar = SearchToolbar
  ...
end
```

## Configuration Options

| Property | Description |
|---|---|
| `Properties.SearchSource` | Command source searched by the editor: a `TdxRibbon` or `TdxBarManager` |
| `Properties.Nullstring` / `UseNullString` | Placeholder text shown when the editor is empty (e.g., `'Tell me what you want to do...'`) |
| `Properties.ShowResultPaths` | Displays navigation paths to found UI commands |
| `Properties.Glyph` | Editor glyph (bitmap or SVG) |
| `Properties.RecursiveSearch` | `TdxDefaultBoolean` (`bDefault`, `bTrue`, `bFalse`) — whether search results include nested items (e.g., items inside a `TdxBarSubItem`). At the default `bDefault`, behavior depends on `SearchSource`: with a `TdxBarManager`, results already include nested items; with a `TdxRibbon`, results include **only root-level items** — set to `bTrue` to search nested Ribbon items too |

## Troubleshooting

- **Search box does not appear at all**: check the [Ribbon hosting table](#host-it-in-the-ribbon-add-a-search-bar-to-the-ribbon). Most often the toolbar is assigned to `CaptionAreaSearchToolbar` while `Style` is not `rsOffice365` (for example, the default `rs2007` of a hand-written `.dfm` or code) — assign `TabAreaSearchToolbar.Toolbar` instead. For the caption box itself: `DisableAero` not set in code, `SupportNonClientDrawing = False`, or the form is not a `TdxRibbonForm`. In the tab row: `ShowTabHeaders = False` hides it.
- **Search box shows no suggestions**: assign `Properties.SearchSource` to a valid `TdxRibbon` or `TdxBarManager`.
- **Nested/submenu commands don't show up in Ribbon search results**: with a `TdxRibbon` search source, `Properties.RecursiveSearch` defaults to root-level-only results — set `Properties.RecursiveSearch := bTrue` to include nested items.
- **Editor is not a search box**: set `PropertiesClass := TdxOfficeSearchBoxProperties` before configuring `Properties`.
- **C++ linker error / undeclared identifier for `TcxBarEditItem` or `TdxOfficeSearchBoxProperties`**: this
  example creates both purely at runtime (via class references) — add `#pragma link "cxBarEditItem"` and
  `#pragma link "dxOfficeSearchBox"` to the `.cpp` file.
