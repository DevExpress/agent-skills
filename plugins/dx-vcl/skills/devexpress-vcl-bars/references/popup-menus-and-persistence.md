# Popup Menus, Submenus & Layout Persistence — DevExpress ExpressBars (VCL)

Context menus (`TdxBarPopupMenu`, `TdxRibbonPopupMenu`), drop-down submenus (`TdxBarSubItem`), the built-in
toolbars popup menu, recently-used menu items, the Mini Toolbar, the radial menu, and saving/restoring a bar
manager's layout.

## When You Need This

- Context menus and submenus
- In-place item lists
- The toolbars popup menu
- Recent items
- Saving the layout

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxBarPopupMenu` | `dxBar` | Popup (context) menu built from a bar manager's items |
| `TdxBarPopupMenuLink` | `dxBar` | Item of `TdxBarManager.PopupMenuLinks`: binds a `Control` to a `PopupMenu` |
| `TdxBarSubItem` | `dxBar` | Drop-down button / submenu with its own `ItemLinks` |
| `TdxRibbonPopupMenu` | `dxRibbon` | Ribbon-styled popup menu (set its `Ribbon`) — used the same way |
| `TdxRibbonMiniToolbar` | `dxRibbonMiniToolbar` | Floating formatting toolbar shown over a text selection |
| `TdxRibbonRadialMenu` | `dxRibbonRadialMenu` | Wheel-shaped touch menu |

## Associate a popup menu with a control

Link it through `PopupMenuLinks` (not the control's own `PopupMenu` property); it then opens on right-click,
the Application key, or Shift+F10. If a control has several links, only the topmost one is used.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar;
var
  NewMenuLink: TdxBarPopupMenuLink;
begin
  dxBarPopupMenu1.BarManager := dxBarManager1;   // the IDE writes this into the .dfm on drop
  NewMenuLink := dxBarManager1.PopupMenuLinks.Add;
  NewMenuLink.Control := Edit1;
  NewMenuLink.PopupMenu := dxBarPopupMenu1;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
dxBarPopupMenu1->BarManager = dxBarManager1;
TdxBarPopupMenuLink *NewMenuLink = dxBarManager1->PopupMenuLinks->Add();
NewMenuLink->Control = Edit1;
NewMenuLink->PopupMenu = dxBarPopupMenu1;
```

***

**DevExpress controls take the menu directly**: every `TcxControl` descendant (`TcxMemo`, `TcxRichEdit`, `TcxGrid`,
`TcxTreeList`, ...) declares `PopupMenu: TComponent`, so a `TdxBarPopupMenu`/`TdxRibbonPopupMenu` can be assigned to
its own `PopupMenu` — `.dfm`: `PopupMenu = pmEditor` in the control's block (verified), code:
`cxRichEdit1.PopupMenu := pmEditor;`. `PopupMenuLinks` is needed only for standard VCL controls, whose
`PopupMenu` accepts only a `TPopupMenu`.

Show a popup menu manually (e.g., from `OnMouseDown` when `Button = mbRight`): `dxBarPopupMenu1.PopupFromCursorPos;`
(C++: `dxBarPopupMenu1->PopupFromCursorPos();`).
For a menu that a DevExpress control should own as caller (for example from a grid's `OnCellClick` to show a value
picker for the clicked cell), `ShowPopupMenuFromCursorPos(ACaller, AMenu: TComponent): Boolean` (unit `cxControls`)
pops up a `TdxBarPopupMenu`/`TdxRibbonPopupMenu` or a `TPopupMenu` at the cursor: `ShowPopupMenuFromCursorPos(cxGrid1DBTableView1, pmPriority);`.
Set the checked state of its buttons in the menu's `OnPopup` (`TNotifyEvent`), which fires before it opens.

A popup menu in the `.dfm` is a top-level block of the form; on a Ribbon form use `TdxRibbonPopupMenu` (its
`Ribbon` property gives it the Ribbon's look). `ItemOptions.Size = misLarge` shows large glyphs with each item's
`Description` (verified):

```dfm
  object dxRibbonPopupMenu1: TdxRibbonPopupMenu
    BarManager = dxBarManager1
    ItemLinks = <
      item
        Visible = True
        ItemName = 'btnCut'
      end
      item
        BeginGroup = True
        Visible = True
        ItemName = 'btnFont'
      end>
    ItemOptions.Size = misLarge
    Ribbon = dxRibbon1
    UseOwnFont = False
  end
```

### Populate a popup menu in code

Same `ItemLinks` API as a toolbar — `AddButton` for a new command, `Add(AItem)` to reuse an existing one.

# [Delphi](#tab/tabid-delphi)
```delphi
ACopyLink := dxBarPopupMenu1.ItemLinks.AddButton;
ACopyLink.Item.Caption := '&Copy';
ACopyLink.Item.OnClick := CopyClick;
dxBarPopupMenu1.ItemLinks.Add(APasteButton).BeginGroup := True;   // reuse + separator
```

# [C++](#tab/tabid-cpp)
```cpp
TdxBarItemLink *ACopyLink = dxBarPopupMenu1->ItemLinks->AddButton();
ACopyLink->Item->Caption = "&Copy";
ACopyLink->Item->OnClick = CopyClick;
dxBarPopupMenu1->ItemLinks->Add(APasteButton)->BeginGroup = true;
```

***

## Add a drop-down submenu (`TdxBarSubItem`)

`ItemLinks.AddSubItem` (on a `TdxBar`, popup menu, or another subitem) creates a submenu; fill the
subitem's **own** `ItemLinks`. Top-level main-menu entries (File, Edit, ...) are subitems on the main-menu bar.
`TdxBarSubItem` publishes `ImageIndex`/`LargeImageIndex` (large Ribbon button), `Glyph`/`LargeGlyph`, `ShowCaption`,
and `OnPopup`/`OnCloseUp` (`TNotifyEvent`) — update `Down`/`Enabled` of its buttons in `OnPopup`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar;
var
  ASubItem: TdxBarSubItem;
begin
  ASubItem := dxBarManager1.Bars[0].ItemLinks.AddSubItem.Item as TdxBarSubItem;
  ASubItem.Caption := '&New';
  ASubItem.ItemLinks.AddButton.Item.Caption := 'New &Document';
  ASubItem.ItemLinks.AddButton.Item.Caption := 'New &Project';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
TdxBarSubItem *ASubItem = (TdxBarSubItem*)dxBarManager1->Bars->Items[0]->ItemLinks->AddSubItem()->Item;
ASubItem->Caption = "&New";
ASubItem->ItemLinks->AddButton()->Item->Caption = "New &Document";
ASubItem->ItemLinks->AddButton()->Item->Caption = "New &Project";
```

***

## Insert a variable list of items into a menu (`TdxBarContainerItem`)

`TdxBarContainerItem` (unit `dxBar`; `TdxBarContainerItem` → `TCustomdxBarContainerItem` →
`TCustomdxBarSubItem`) has the same published `ItemLinks` as a submenu, but it is **not shown as a nested
submenu**: at run time its link is replaced in place by its own links, so its items appear directly in the
parent menu/toolbar (like Internet Explorer's Favorites list). Use it for a menu section whose items you
manage in code.

- Fill `ItemLinks` at any time (`Add(ExistingItem)`, `AddItem(AClass)`), or lazily in `OnGetData`
  (`TNotifyEvent`), which fires each time right before the container is expanded.
- The container is hidden when it has no links **and** no `OnGetData` handler.
- To refresh content, prefer updating existing items (e.g., captions) in `OnGetData` over deleting and
  re-creating items each time — created items are owned by the form and are not freed automatically.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar, dxBarExtItems;   // dxBarExtItems: TdxBarStatic
// FInfoContainer: TdxBarContainerItem (form field)
var
  ASubItem: TdxBarSubItem;
  I: Integer;
begin
  ASubItem := ABar.ItemLinks.AddSubItem.Item as TdxBarSubItem;          // drop-down button
  ASubItem.Caption := 'State &Info';
  FInfoContainer := dxBarManager1.AddItem(TdxBarContainerItem) as TdxBarContainerItem;
  ASubItem.ItemLinks.Add(FInfoContainer);                               // the menu's only entry
  for I := 0 to 4 do
    FInfoContainer.ItemLinks.AddItem(TdxBarStatic);                     // 5 lines
  FInfoContainer.OnGetData := InfoGetData;
end;

procedure TForm1.InfoGetData(Sender: TObject);   // right before the lines are shown
var
  I: Integer;
begin
  for I := 0 to FInfoContainer.ItemLinks.Count - 1 do
    FInfoContainer.ItemLinks[I].Item.Caption := FInfoLines[I];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#include "dxBarExtItems.hpp"
#pragma link "dxBarExtItems"
// FInfoContainer: TdxBarContainerItem* (form field)
TdxBarSubItem *ASubItem = (TdxBarSubItem*)ABar->ItemLinks->AddSubItem()->Item;
ASubItem->Caption = "State &Info";
FInfoContainer = (TdxBarContainerItem*)dxBarManager1->AddItem(__classid(TdxBarContainerItem));
ASubItem->ItemLinks->Add(FInfoContainer);
for (int I = 0; I < 5; I++)
  FInfoContainer->ItemLinks->AddItem(__classid(TdxBarStatic));
FInfoContainer->OnGetData = InfoGetData;

void __fastcall TForm1::InfoGetData(TObject *Sender)
{
  for (int I = 0; I < FInfoContainer->ItemLinks->Count; I++)
    FInfoContainer->ItemLinks->Items[I]->Item->Caption = FInfoLines[I];
}
```

***

In a `.dfm`, the container is an item block like any other: `object FInfoContainer: TdxBarContainerItem`
with its own `ItemLinks = < item ItemName = '...' end >`, linked from the submenu's `ItemLinks`.

Submenu look: `ItemOptions.Size`, `ItemOptions.ShowShortCuts`, `ItemOptions.ShowDescriptions`.

## Add a custom item to the built-in toolbars popup menu

Right-clicking a toolbar shows a list of toolbars plus **Customize...** (when `CanCustomize`). Extend it in
`TdxBarManager.OnShowToolbarsPopup`:

# [Delphi](#tab/tabid-delphi)
```delphi
// FShowCaptions: TdxBarButton form field (nil initially)
procedure TMainForm.dxBarManager1ShowToolbarsPopup(Sender: TdxBarManager; PopupItemLinks: TdxBarItemLinks);
begin
  if FShowCaptions = nil then
  begin
    FShowCaptions := Sender.AddButton;
    FShowCaptions.ButtonStyle := bsChecked;
    FShowCaptions.Caption := 'Show Captions';
    FShowCaptions.OnClick := ShowCaptionsClick;
  end;
  with PopupItemLinks.Add do
  begin
    Item := FShowCaptions;
    BeginGroup := True;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::dxBarManager1ShowToolbarsPopup(TdxBarManager *Sender, TdxBarItemLinks *PopupItemLinks)
{
  if (FShowCaptions == nullptr)
  {
    FShowCaptions = Sender->AddButton();
    FShowCaptions->ButtonStyle = bsChecked;
    FShowCaptions->Caption = "Show Captions";
    FShowCaptions->OnClick = ShowCaptionsClick;
  }
  TdxBarItemLink *ALink = PopupItemLinks->Add();
  ALink->Item = FShowCaptions;
  ALink->BeginGroup = true;
}
```

***

## Recently Used Items in Menus

| Member | Description |
|---|---|
| `TdxBarItemLink.MostRecentlyUsed` | `False` = link is hidden until the menu is expanded via its double-arrow (default `True`) |
| `TdxBarManager.MenusShowRecentItemsFirst` | `False` disables hiding of rarely used links |
| `TdxBarManager.MostRecentItemsPercents` | Click-count threshold (100 = everything counts as recent) |
| `TdxBarManager.ShowFullMenusAfterDelay` | Reveal hidden links after hovering |
| `TdxBarManager.ResetUsageData` / `ResetUsageDataWithConfirmation` | Reset click statistics |

(A most-recently-used *file list* is a different thing — `TdxBarMRUListItem`/`TdxBarListItem`, see
[bar-item-types-and-customization.md](bar-item-types-and-customization.md#bar-item-type-catalog).)

Mini Toolbar and Radial Menu: [mini-toolbar-and-radial-menu.md](mini-toolbar-and-radial-menu.md).

## Saving and Restoring Bar Layout

Layout = toolbar positions/sizes/docking, visible links, paint styles. Items are matched by **`Name`** —
items created in code need one (`TdxBarManager.GetUniqueItemName(AItemClass)`). Items added after a layout
was saved appear with defaults when it is restored.

**Automatically** (on owner form close/create; owner must be a `TForm`/`TFrame`):

# [Delphi](#tab/tabid-delphi)
```delphi
dxBarManager1.StoreInRegistry := True;
dxBarManager1.RegistryPath := 'Software\MyCompany\MyProject';   // relative to HKEY_CURRENT_USER
// or: dxBarManager1.StoreInIniFile := True; dxBarManager1.IniFileName := 'barlayout.ini';
// both enabled: registry is applied first, the INI file overrides it
```

# [C++](#tab/tabid-cpp)
```cpp
dxBarManager1->StoreInRegistry = true;
dxBarManager1->RegistryPath = "Software\\MyCompany\\MyProject";
// or: dxBarManager1->StoreInIniFile = true; dxBarManager1->IniFileName = "barlayout.ini";
```

***

**Manually**, at any point:

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AStream: TMemoryStream;
begin
  dxBarManager1.SaveToRegistry('Software\MyCompany\MyProject');
  dxBarManager1.LoadFromRegistry('Software\MyCompany\MyProject');
  dxBarManager1.SaveToIniFile('barlayout.ini');
  dxBarManager1.LoadFromIniFile('barlayout.ini');
  AStream := TMemoryStream.Create;
  try
    dxBarManager1.SaveToStream(AStream);
    AStream.Position := 0;
    dxBarManager1.LoadFromStream(AStream);
  finally
    AStream.Free;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
dxBarManager1->SaveToRegistry("Software\\MyCompany\\MyProject");
dxBarManager1->LoadFromRegistry("Software\\MyCompany\\MyProject");
dxBarManager1->SaveToIniFile("barlayout.ini");
dxBarManager1->LoadFromIniFile("barlayout.ini");
TMemoryStream *AStream = new TMemoryStream();
try {
  dxBarManager1->SaveToStream(AStream);
  AStream->Position = 0;
  dxBarManager1->LoadFromStream(AStream);
}
__finally {
  delete AStream;
}
```

***

## Troubleshooting

- **Popup menu never appears**: the `PopupMenuLinks` entry needs both `Control` and `PopupMenu`; an earlier link for the same control wins.
- **Submenu has no items**: create it with `AddSubItem` (not `AddButton`) and add links to the *subitem's* `ItemLinks`.
- **Layout restores incorrectly**: give code-created items a stable `Name` before saving.
- **Automatic save/restore does nothing**: manager owner isn't a `TForm`/`TFrame` — call `SaveToXxx`/`LoadFromXxx` (e.g., in `OnClose`/`OnCreate`).
- **Registry settings wiped**: saving clears all subkeys/values under `RegistryPath` — use a dedicated key.
