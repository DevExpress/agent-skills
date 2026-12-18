# Application Menu & Backstage View — DevExpress ExpressBars (VCL)

The Ribbon's Application Menu (`TdxBarApplicationMenu`, `rs2007`) and Backstage View (`rs2010`+): structure,
`.dfm` and code, opening the menu from code, a "File" tab. Ribbon basics:
[ribbon.md](ribbon.md); other Ribbon UI: [ribbon-advanced-ui.md](ribbon-advanced-ui.md).

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxBarApplicationMenu` | `dxRibbon` | Office 2007-style Application Menu |
| `TdxRibbonBackstageView` | `dxRibbonBackstageView` | Office 2010+ Application Menu (Backstage View) |
| `TdxRibbonBackstageViewGalleryControl` | `dxRibbonBackstageViewGalleryControl` | Recent files/places (or any command list) on a Backstage View tab |

## When You Need This

- Application Menu (recent documents)
- Backstage View (`.dfm` and code)
- Open it from code

## Application Menu / Backstage View

Link a menu to `Ribbon.ApplicationButton.Menu` (a component reference):

- `rs2007` (and Windows Scenic): `TdxBarApplicationMenu` — see [Office 2007 Application Menu](#office-2007-application-menu-tdxbarapplicationmenu).
- `rs2010`+ (`rs2013`, `rs2016`, `rs2016Tablet`, `rs2019`, `rsOffice365`): `TdxRibbonBackstageView` (unit
  `dxRibbonBackstageView`) — a full-window "File" view with a left pane of **menu buttons** and **tabs**, each
  tab a page that hosts any controls.

An app that lets the user switch `Ribbon.Style` at run time keeps both components and swaps
`Ribbon.ApplicationButton.Menu` in the same `BarManager.BeginUpdate`/`EndUpdate` block: the application menu
for `rs2007`, the Backstage View for every later style. `ApplicationButton.Text` (e.g. `'File'`) is the
button caption in `rs2010`+ styles; `ApplicationButton.Glyph` (+ `StretchGlyph`) the `rs2007` round button image;
`ApplicationButton.ScreenTip`/`KeyTip` as for items.

### Office 2007 Application Menu (`TdxBarApplicationMenu`)

A popup-menu-like component (top-level block of the form): `ItemLinks` = the left command column
(a `TdxBarSubItem` there opens a side pane that lists its links as large entries with each item's
`Description` under the caption; a `TdxBarSeparator` with a `Caption` titles that pane); `Buttons` = buttons at the bottom edge
(`Item` must be a **`TdxBarButton`** — `TdxBarLargeButton` is not a `TdxBarButton` descendant); `ExtraPane` = the
right column, typically recent documents (`ExtraPane.Header`, `ExtraPane.Items` of `TdxBarExtraPaneItem`:
`Text` (the value, e.g. full path), `DisplayText` (shown text), `Pin`, `ImageIndex`, public `Data`;
`ExtraPane.AllowPinItems`, `ExtraPane.Visible`, `ExtraPane.OnItemClick(Sender: TObject; AIndex: Integer)`).
The obsolete top-level `ExtraPaneItems`/`OnExtraPaneItemClick` are aliases — use `ExtraPane.*`. Verified `.dfm`:

```dfm
  object dxBarApplicationMenu1: TdxBarApplicationMenu
    BarManager = dxBarManager1
    Buttons = <
      item
        Item = btnExit
      end>
    ExtraPane.Header = 'Recent Documents'
    ExtraPane.Items = <
      item
        DisplayText = 'Report.rtf'
        Text = 'C:\Docs\Report.rtf'
      end>
    ExtraPane.OnItemClick = dxBarApplicationMenu1ExtraPaneItemClick
    ItemLinks = <
      item
        Visible = True
        ItemName = 'btnSave'
      end>
    UseOwnFont = False
  end
```

Link it with `ApplicationButton.Menu = dxBarApplicationMenu1` in the Ribbon block.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.UpdateRecentPane(AFiles: TStrings);
var
  I: Integer;
begin
  dxBarApplicationMenu1.ExtraPane.Items.BeginUpdate;
  try
    dxBarApplicationMenu1.ExtraPane.Items.Clear;
    for I := 0 to AFiles.Count - 1 do
      with dxBarApplicationMenu1.ExtraPane.Items.Add do
      begin
        Text := AFiles[I];
        DisplayText := ExtractFileName(AFiles[I]);
      end;
  finally
    dxBarApplicationMenu1.ExtraPane.Items.EndUpdate;
  end;
end;

procedure TMainForm.dxBarApplicationMenu1ExtraPaneItemClick(Sender: TObject; AIndex: Integer);
begin
  OpenFile(dxBarApplicationMenu1.ExtraPane.Items[AIndex].Text);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::UpdateRecentPane(TStrings *AFiles)
{
  dxBarApplicationMenu1->ExtraPane->Items->BeginUpdate();
  try {
    dxBarApplicationMenu1->ExtraPane->Items->Clear();
    for (int I = 0; I < AFiles->Count; I++) {
      TdxBarExtraPaneItem *AItem = dxBarApplicationMenu1->ExtraPane->Items->Add();
      AItem->Text = AFiles->Strings[I];
      AItem->DisplayText = ExtractFileName(AFiles->Strings[I]);
    }
  }
  __finally {
    dxBarApplicationMenu1->ExtraPane->Items->EndUpdate();
  }
}

void __fastcall TMainForm::dxBarApplicationMenu1ExtraPaneItemClick(TObject *Sender, int AIndex)
{
  OpenFile(dxBarApplicationMenu1->ExtraPane->Items->Items[AIndex]->Text);
}
```

***

`TdxBarExtraPaneItem` is declared in `dxBarApplicationMenu` (C++: `#include "dxBarApplicationMenu.hpp"`); the
menu class itself is in `dxRibbon`.

### Backstage View Structure

| Part | Class / member | Notes |
|---|---|---|
| The view | `TdxRibbonBackstageView` | A control owned by the form (top-level block in the `.dfm`); `Ribbon` links it to the Ribbon |
| Menu buttons | `Buttons` (`TdxRibbonBackstageViewMenuButtons`, a plain collection) → `TdxRibbonBackstageViewMenuButton` | `Item: TdxBarCustomButton` — a `TdxBarButton`/`TdxBarLargeButton` of the bar manager (object reference); `Position`: `mbpBeforeTabs` (default) / `mbpAfterTabs`; `BeginGroup` |
| Tabs | `TdxRibbonBackstageViewTabSheet`; `AddTab`, `Tabs[i]`, `TabCount`, `ActiveTab`, `DeleteTab(i)`, `DeleteAllTabs` | A tab sheet is a container: put controls on it. `Caption`, `Active`, `TabVisible`, `BeginGroup`, `ImageIndex`, `KeyTip`, `SizeOptions` |
| Left pane | `ShowMainMenu` (default `True`) | Hides the buttons/tabs pane |
| Events | `OnPopup`, `OnCloseUp`, `OnCanClose` (`TCloseQueryEvent`), `OnTabChanging(Sender; ANewTab; var AAllowChange: Boolean)`, `OnTabClick(Sender; ATab)`, `OnTabChanged` | `ClosePopup` closes the view from code |

A menu button runs its bar item's `OnClick` — the same handler as the item's links in toolbars and groups.

### Backstage View in the `.dfm` (verified)

The view is a top-level block of the form (not nested in the Ribbon or the bar manager); the IDE writes its
design-time `Left`/`Top`/`Width`/`Height`. `Buttons` items name bar items by **object reference**
(`Item = btnOpen`, no quotes — unlike `ItemName = '…'` in `ItemLinks`); `Position` is written only for
`mbpAfterTabs`. Tab sheets are nested blocks (the IDE writes `Left = 132`, `Top = 0`; one tab `Active = True`),
and a tab's controls are nested in the tab block. The Ribbon block names the view: `ApplicationButton.Menu = <name>`.

```dfm
  object dxRibbon1: TdxRibbon
    Left = 0
    Top = 0
    BarManager = dxBarManager1
    Style = rsOffice365
    SupportNonClientDrawing = True
    ApplicationButton.Menu = dxRibbonBackstageView1
    object dxRibbon1Tab1: TdxRibbonTab
      ...
    end
  end
  object dxRibbonBackstageView1: TdxRibbonBackstageView
    Left = 100
    Top = 150
    Width = 450
    Height = 220
    Buttons = <
      item
        Item = btnOpen
      end
      item
        Item = btnSave
      end
      item
        Item = btnExit
        Position = mbpAfterTabs
      end>
    Ribbon = dxRibbon1
    object bvtInfo: TdxRibbonBackstageViewTabSheet
      Left = 132
      Top = 0
      Active = True
      Caption = 'Info'
      object lblInfo: TcxLabel
        Left = 24
        Top = 24
        Caption = 'Document information'
      end
    end
  end
```

`btnOpen`, `btnSave`, `btnExit` are ordinary `TdxBarLargeButton` blocks in the `TdxBarManager` block (with
`OnClick`). Declare a field for the view, each tab sheet, and each control on a tab
(`dxRibbonBackstageView1: TdxRibbonBackstageView; bvtInfo: TdxRibbonBackstageViewTabSheet; lblInfo: TcxLabel;`);
units `dxRibbonBackstageView` plus the units of the tab controls (`cxLabel`). The form is a `TdxRibbonForm`
with `DisableAero := True` in `FormCreate`.

### Backstage View in Code (verified)

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBar, dxRibbon, dxRibbonBackstageView, cxLabel;

procedure TMainForm.CreateBackstageView;
var
  ABackstage: TdxRibbonBackstageView;
  AButton: TdxRibbonBackstageViewMenuButton;
  ATab: TdxRibbonBackstageViewTabSheet;
  ALabel: TcxLabel;
begin
  ABackstage := TdxRibbonBackstageView.Create(Self);
  ABackstage.Parent := Self;
  ABackstage.Ribbon := dxRibbon1;
  ABackstage.Buttons.Add.Item := btnOpen;      // Existing bar buttons
  ABackstage.Buttons.Add.Item := btnSave;
  AButton := ABackstage.Buttons.Add;
  AButton.Item := btnExit;
  AButton.Position := mbpAfterTabs;            // Below the tabs
  ATab := ABackstage.AddTab;
  ATab.Caption := 'Info';
  ALabel := TcxLabel.Create(Self);
  ALabel.Parent := ATab;                       // Tab content: any controls
  ALabel.Caption := 'Document information';
  dxRibbon1.ApplicationButton.Menu := ABackstage;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonBackstageView.hpp"
#include "cxLabel.hpp"
#pragma link "dxRibbonBackstageView"
#pragma link "cxLabel"

void __fastcall TMainForm::CreateBackstageView()
{
  TdxRibbonBackstageView *ABackstage = new TdxRibbonBackstageView(this);
  ABackstage->Parent = this;
  ABackstage->Ribbon = dxRibbon1;
  ABackstage->Buttons->Add()->Item = btnOpen;
  ABackstage->Buttons->Add()->Item = btnSave;
  TdxRibbonBackstageViewMenuButton *AButton = ABackstage->Buttons->Add();
  AButton->Item = btnExit;
  AButton->Position = mbpAfterTabs;
  TdxRibbonBackstageViewTabSheet *ATab = ABackstage->AddTab();
  ATab->Caption = "Info";
  TcxLabel *ALabel = new TcxLabel(this);
  ALabel->Parent = ATab;
  ALabel->Caption = "Document information";
  dxRibbon1->ApplicationButton->Menu = ABackstage;
}
```

***

### Move Commands from a Ribbon Group to the Backstage View

A bar item can have several links; "moving" means removing its link from the group's toolbar and adding a
menu button for it. The item itself, its `OnClick`, and its other links (for example, in the QAT) stay.

- **`.dfm`**: delete the item's `ItemLinks` entry (`ItemName = 'btnOpen'`) from the group's `TdxBar` block, and
  add `item Item = btnOpen end` to the view's `Buttons`. If the group's toolbar becomes empty, delete the
  `TdxBar` block and the tab's `Groups` entry that names it (`ToolbarName = '…'`), and the field.
- **Code**: `dxBarManager1Bar1.ItemLinks.FindByItem(btnOpen).Free;` removes the link (verified; the item stays in
  the manager), then `ABackstage.Buttons.Add.Item := btnOpen;`.

### Recent files / command list on a Backstage tab

A `TdxRibbonBackstageViewGalleryControl` on a tab sheet lists items with caption, description, image, and pin —
the Office "Open/Recent" page, or an "Export" page of commands. `.dfm`, options, and code:
[backstage-gallery-control.md](backstage-gallery-control.md).

### Open the menu from code; a separate "File" tab (verified)

`dxRibbon1.ApplicationMenuPopup: Boolean` (public) opens whatever `ApplicationButton.Menu` names — a
Backstage View or a `TdxBarApplicationMenu` — exactly like a click on the Application Button, also when
`ApplicationButton.Visible = False`. It **returns only after the menu/view is closed** (`True` = it was shown).
The view itself has no public `Popup`/`Show` method; `ClosePopup` closes it from code.

`OnApplicationMenuClick(Sender: TdxCustomRibbon; var AHandled: Boolean)` (published, `.dfm`:
`OnApplicationMenuClick = dxRibbon1ApplicationMenuClick`) fires before the menu opens — for a button click **and**
for `ApplicationMenuPopup`. `AHandled := True` cancels the menu (then `ApplicationMenuPopup` returns `False`);
use it to give the Application Button another action. Track the open view with the view's `OnPopup`/`OnCloseUp`.

With `rs2010`+ styles (incl. `rsOffice365`) the Application Button is already drawn as the "File" tab
(`ApplicationButton.Text`) and the previous tab stays selected after the view closes — no extra tab is needed.
Add an empty tab that opens the view only when the button is hidden (`ApplicationButton.Visible = False`) or
does something else:

# [Delphi](#tab/tabid-delphi)
```delphi
// tabFile: TdxRibbonTab without groups (Index = 0); Ribbon OnTabChanging/OnTabChanged/OnApplicationMenuClick assigned
// Fields: FPrevTab: TdxRibbonTab; FShowingMenu: Boolean;
procedure TMainForm.dxRibbon1TabChanging(Sender: TdxCustomRibbon; ANewTab: TdxRibbonTab; var Allow: Boolean);
begin
  if (Sender.ActiveTab <> nil) and (Sender.ActiveTab <> tabFile) then
    FPrevTab := Sender.ActiveTab;
end;

procedure TMainForm.dxRibbon1TabChanged(Sender: TdxCustomRibbon);
begin
  if tabFile.Active and not FShowingMenu then
  begin
    FShowingMenu := True;
    try
      dxRibbon1.ApplicationMenuPopup;     // returns after the view is closed
      if FPrevTab <> nil then
        FPrevTab.Active := True;          // back to the tab the user came from
    finally
      FShowingMenu := False;
    end;
  end;
end;

procedure TMainForm.dxRibbon1ApplicationMenuClick(Sender: TdxCustomRibbon; var AHandled: Boolean);
begin
  AHandled := not FShowingMenu;           // the Application Button itself runs another command
  if AHandled then
    ToggleReadingView;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Fields: TdxRibbonTab *FPrevTab; bool FShowingMenu;
void __fastcall TMainForm::dxRibbon1TabChanging(TdxCustomRibbon *Sender, TdxRibbonTab *ANewTab, bool &Allow)
{
  if (Sender->ActiveTab != NULL && Sender->ActiveTab != tabFile)
    FPrevTab = Sender->ActiveTab;
}

void __fastcall TMainForm::dxRibbon1TabChanged(TdxCustomRibbon *Sender)
{
  if (tabFile->Active && !FShowingMenu) {
    FShowingMenu = true;
    try {
      dxRibbon1->ApplicationMenuPopup();
      if (FPrevTab != NULL)
        FPrevTab->Active = true;
    }
    __finally {
      FShowingMenu = false;
    }
  }
}

void __fastcall TMainForm::dxRibbon1ApplicationMenuClick(TdxCustomRibbon *Sender, bool &AHandled)
{
  AHandled = !FShowingMenu;
  if (AHandled)
    ToggleReadingView();
}
```

***

## Troubleshooting

- **Application Button opens nothing**: `ApplicationButton.Menu` is not assigned (`.dfm`: `ApplicationButton.Menu = <view name>`), a `TdxRibbonBackstageView` is used with `Style = rs2007` (use `TdxBarApplicationMenu` there), or `OnApplicationMenuClick` sets `AHandled := True`.
- **No way to show the Backstage View from code** (`Popup` is protected): call `dxRibbon1.ApplicationMenuPopup`.
- **Application Menu `Buttons` entry refuses a large button**: `TdxBarApplicationMenu.Buttons[i].Item` is a `TdxBarButton`; `TdxBarLargeButton` does not descend from it (the Backstage View accepts both).
- **Backstage menu button missing or empty**: its `Item` must be a `TdxBarButton`/`TdxBarLargeButton` of the Ribbon's bar manager, written as an object reference (`Item = btnOpen`, not `ItemName = 'btnOpen'`).
- **Command still shown in the Ribbon group after moving it to the Backstage View**: delete its link from the group's toolbar (`.dfm` `ItemLinks` entry, or `ItemLinks.FindByItem(Item).Free` in code).
