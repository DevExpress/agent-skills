# Toolbars, Buttons & MDI — DevExpress ExpressBars (VCL)

One `TdxBarManager` per form/frame maintains all toolbars (`Bars`) and items (`Items`); their component
`Owner` is the form, not the manager. Creating the manager
also creates four dock controls on the owner's edges, so `DockingStyle` works immediately. Items are
non-visual commands; what a toolbar shows are **item links** (`TdxBarItemLink`). `ItemLinks.AddButton`
creates a new item + link; `ItemLinks.Add(AItem)` adds another link to an existing item (same command,
same `OnClick`, in another place). An item lists its links in `Links`/`LinkCount`.

## When You Need This

- Create, dock, reuse toolbars and items; link overrides; main menu; MDI

## Key Classes (unit `dxBar`)

| Class/Type | Purpose |
|---|---|
| `TdxBarManager` | Owner of toolbars, items, categories |
| `TdxBar` | A toolbar (or the main menu) |
| `TdxBarItem` → `TdxBarButton`, `TdxBarLargeButton`, ... | Commands — see [bar-item-types-and-customization.md](bar-item-types-and-customization.md) |
| `TdxBarItemLink` | A visible occurrence of an item on a bar/menu |
| `TdxBarDockingStyle` (`dsTop`, `dsLeft`, `dsRight`, `dsBottom`, `dsNone` = floating) | Dock edge |
| `TdxBarDockControl` | Extra dock site you place anywhere (e.g., on a panel); dock a bar with `Bar.DockControl := dxBarDockControl1` |

## Add a toolbar and buttons

Code: see the Quick Start in [SKILL.md](../SKILL.md#quick-start--toolbar-with-a-button) (create a toolbar, add a button, handle `OnClick`).
`TdxBarManager.AddToolBar(AIsMainMenu = False, ANeedEditCaption = False)` and `Bars.Add` both return a `TdxBar`;
`DeleteToolBar(ABar, AConfirmation)` removes one. `BarByCaption('...')` finds a toolbar.

## Reuse an item in a second place

Never call `AddButton` twice for one command — that creates an unrelated duplicate.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar;
var
  ASaveButton: TdxBarButton;
  AMenuLink: TdxBarItemLink;
begin
  ASaveButton := dxBarManager1.Bars[0].ItemLinks.AddButton.Item as TdxBarButton;  // create once
  ASaveButton.Caption := '&Save';
  ASaveButton.OnClick := SaveClick;
  AMenuLink := dxBarManager1.Bars[1].ItemLinks.Add(ASaveButton);   // second link, same item
  AMenuLink.UserPaintStyle := psCaption;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
TdxBarButton *ASaveButton = (TdxBarButton*)dxBarManager1->Bars->Items[0]->ItemLinks->AddButton()->Item;
ASaveButton->Caption = "&Save";
ASaveButton->OnClick = SaveClick;
TdxBarItemLink *AMenuLink = dxBarManager1->Bars->Items[1]->ItemLinks->Add(ASaveButton);
AMenuLink->UserPaintStyle = psCaption;
```

***

### Per-link overrides

Links inherit the item's look; override per link with `UserCaption`, `UserGlyph`, `UserPaintStyle`
(`psStandard`, `psCaption`, `psCaptionGlyph`, ...), `UserWidth`; `BeginGroup := True` draws a separator before
the link; `Visible` hides one link. `Data` stores a per-link integer. In the shared item's `OnClick`,
`TdxBarItem(Sender).ClickItemLink` is the link that was clicked (`CurItemLink` = the active one; `nil` when
code calls `Item.Click`) — e.g.,
one "color" button linked 16 times, each link with its own `Data` color and `UserGlyph`.

In code, assigning `UserCaption`/`UserGlyph`/`UserPaintStyle`/`UserWidth` also switches the override on. In the
`.dfm`, write the matching flag in `UserDefine` next to the value (`udCaption`, `udGlyph`, `udPaintStyle`,
`udWidth`), as the IDE does — e.g. a wider font-name combo on one toolbar, or "Protected" as the caption of the
"Locked" button in one menu (verified):

```dfm
      ItemLinks = <
        item
          UserDefine = [udWidth]
          UserWidth = 134
          Visible = True
          ItemName = 'beFontName'
        end
        item
          BeginGroup = True
          UserCaption = 'Protected'
          UserDefine = [udCaption]
          Visible = True
          ItemName = 'btnLocked'
        end>
```

## Main menu

Only one bar per manager can be the main menu: `AddToolBar(True)` or `Bar.IsMainMenu := True`;
`TdxBarManager.MainMenuBar` returns it. Add top-level menus with `ItemLinks.AddSubItem` (see
[popup-menus-and-persistence.md](popup-menus-and-persistence.md#add-a-drop-down-submenu-tdxbarsubitem)).

# [Delphi](#tab/tabid-delphi)
```delphi
AMainMenuBar := dxBarManager1.AddToolBar(True);
AMainMenuBar.Caption := 'Main menu';
AMainMenuBar.Visible := True;
```

# [C++](#tab/tabid-cpp)
```cpp
TdxBar *AMainMenuBar = dxBarManager1->AddToolBar(true);
AMainMenuBar->Caption = "Main menu";
AMainMenuBar->Visible = true;
```

***

## Position a toolbar on a dock row/column (helper from the docs)

# [Delphi](#tab/tabid-delphi)
```delphi
function CreateBar(ABarManager: TdxBarManager; ACaption: string; ADockingStyle: TdxBarDockingStyle;
  ARow, ACol: Integer; AInsert: Boolean; AVisible: Boolean): TdxBar;
var
  AIsVertical: Boolean;
  ADockRow: TdxDockRow;
begin
  Result := ABarManager.Bars.Add;
  with Result do
  begin
    Caption := ACaption;
    DockingStyle := ADockingStyle;
    if ARow < 0 then ARow := 0;
    Row := ARow;
    OneOnRow := AInsert;   // True: the bar is the only toolbar in its row
    if (ACol <> -1) and (DockingStyle <> dsNone) then
    begin
      DockControl := TdxBarDockControl(BarManager.Bars.DockControls[DockingStyle]);
      if Row < DockControl.RowList.Count then
      begin
        AIsVertical := DockingStyle in [dsLeft, dsRight];
        ADockRow := TdxDockRow(DockControl.RowList[Row]);
        if ADockRow.ColList.Count > 0 then
        begin
          if ACol < 0 then ACol := 0;
          if ACol >= ADockRow.ColList.Count then
            with TdxDockCol(ADockRow.ColList.Last) do
              if AIsVertical then Result.DockedTop := DockedTop + BarControl.Height
              else Result.DockedLeft := DockedLeft + BarControl.Width
          else
            with TdxDockCol(ADockRow.ColList[ACol]).Pos do
              if AIsVertical then DockedTop := Y
              else DockedLeft := X;
        end;
      end;
    end;
    Visible := AVisible;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TdxBar* CreateBar(TdxBarManager *ABarManager, String ACaption, TdxBarDockingStyle ADockingStyle,
  int ARow, int ACol, bool AInsert, bool AVisible)
{
  TdxBar *ANewBar = ABarManager->Bars->Add();
  ANewBar->Caption = ACaption;
  ANewBar->DockingStyle = ADockingStyle;
  if (ARow < 0) ARow = 0;
  ANewBar->Row = ARow;
  ANewBar->OneOnRow = AInsert;
  if (ACol != -1 && ANewBar->DockingStyle != dsNone)
  {
    ANewBar->DockControl = (TdxBarDockControl*)(ABarManager->Bars->DockControls[ANewBar->DockingStyle]);
    if (ANewBar->Row < ANewBar->DockControl->RowList->Count)
    {
      bool AIsVertical = (ANewBar->DockingStyle == dsLeft) || (ANewBar->DockingStyle == dsRight);
      TdxDockRow *ADockRow = (TdxDockRow*)(ANewBar->DockControl->RowList->Items[ANewBar->Row]);
      if (ADockRow->ColList->Count > 0)
      {
        if (ACol < 0) ACol = 0;
        TdxDockCol *ADockCol;
        if (ACol >= ADockRow->ColList->Count)
        {
          ADockCol = (TdxDockCol*)ADockRow->ColList->Last();
          if (AIsVertical) ANewBar->DockedTop = ANewBar->DockedTop + ADockCol->BarControl->Height;
          else ANewBar->DockedLeft = ANewBar->DockedLeft + ADockCol->BarControl->Width;
        }
        else
        {
          ADockCol = (TdxDockCol*)ADockRow->ColList->Items[ACol];
          if (AIsVertical) ANewBar->DockedTop = ADockCol->Pos.y;
          else ANewBar->DockedLeft = ADockCol->Pos.x;
        }
      }
    }
  }
  ANewBar->Visible = AVisible;
  return ANewBar;
}
```

***

The same `DockControls[dsTop].RowList` → `TdxDockRow.ColList` → `TdxDockCol.Pos` structure lets you
re-pack toolbars (set each column's `Pos` to a running X offset) to remove gaps after users move bars.

## A status bar made of a toolbar (no Ribbon)

On a classic toolbar form, a bottom-docked `TdxBar` can serve as the status bar, showing ordinary items
(caption-only buttons for "Line: 3", a checked "Locked" button, a zoom submenu). Its block (verified):

```dfm
    object barStatus: TdxBar
      BorderStyle = bbsNone
      Caption = 'Status Bar'
      CaptionButtons = <>
      DockingStyle = dsBottom
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnLine'
        end
        item
          BeginGroup = True
          Visible = True
          ItemName = 'siZoom'
        end>
      OneOnRow = True
      Row = 0
      ShowMark = False
      UseRestSpace = True
      Visible = True
      WholeRow = True
    end
```

`BorderStyle = bbsNone` drops the toolbar frame, `ShowMark = False` hides the customization arrow, `UseRestSpace`
+ `WholeRow` stretch it across the form; give the right-hand item `Align = iaRight` (item block). Update the
items' `Caption` from code; hide an indicator with `Item.Visible := VisibleTodxBarVisible(AModified)`. On a
Ribbon form use `TdxRibbonStatusBar` toolbar panels instead ([status-bar.md](status-bar.md)).

## Re-dock a floating toolbar when it is closed

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.dxBarManager1BarClose(Sender: TdxBarManager; ABar: TdxBar);  // OnBarClose
begin
  if ABar.DockingStyle = dsNone then
  begin
    ABar.DockingStyle := ABar.DockedDockingStyle;  // last docked edge
    ABar.Visible := True;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::dxBarManager1BarClose(TdxBarManager *Sender, TdxBar *ABar)
{
  if (ABar->DockingStyle == dsNone)
  {
    ABar->DockingStyle = ABar->DockedDockingStyle;
    ABar->Visible = true;
  }
}
```

***

## Toolbar Options (`TdxBar`)

| Property | Description |
|---|---|
| `Caption`, `Visible` | Caption; on-screen visibility |
| `DockingStyle`, `DockedDockingStyle` | Current dock edge / last docked edge |
| `Row`, `OneOnRow`, `DockedLeft`/`DockedTop`, `FloatLeft`/`FloatTop` | Position when docked / floating |
| `WholeRow` | Bar alone in its row |
| `UseRestSpace` | Stretch to the opposite edge |
| `MultiLine` | Wrap items onto several rows |
| `RotateWhenVertical` | `False` keeps items horizontal on `dsLeft`/`dsRight` |
| `AllowClose` | End-user can hide the bar |
| `Hidden` | Exclude from the toolbar list |
| `NotDocking` | Forbidden dock styles (also `TdxBarManager.NotDocking` for all bars) — see [customization](bar-manager-customization.md#end-user-customization) |
| `IsMainMenu` | This bar is the main menu |
| `LockUpdate` | Suspend repaint while changing one bar |
| `Font`/`UseOwnFont`, `Color`, `BackgroundBitmap`, `BorderStyle`, `AlphaBlendValue` | Per-toolbar appearance (`UseOwnFont` picks the bar's or the manager's `Font`); skins: [skins.md](skins.md) |

## MDI Applications

| Task | API |
|---|---|
| Merge a child form's bars into the main form | `MainBarManager.Merge(ChildBarManager, ACanCreateNewBar = True)`; undo with `Unmerge(ChildBarManager)`. Automatic merging happens on child maximize (`AlwaysMerge := True` on the parent manager: on any state change). What `Merge` creates, frames/modules (non-MDI), Ribbon groups from merged bars: [merging-bar-managers.md](merging-bar-managers.md) |
| Control item merging | `TdxBarItem.MergeKind` (`mkAdd`, `mkMergeByCaption`, `mkNone`), `MergeOrder`; events `OnMerge`, `OnMenuMerge`, `OnMergeItemLink`, `OnBeforeMerge`/`OnAfterMerge`; per-bar `TdxBar.Merge`/`Unmerge` |
| Window list menu | `TdxBarListItem` (below) |
| Child forms as tabs | `TdxTabbedMDIManager` (unit `dxTabbedMDI`): put it on the MDI parent (`.dfm` or code), set `Active := True` (toggle it at run time for a "Tabbed View" checked button); tab settings in `TabProperties` (e.g. `TabProperties.CloseButtonMode = cbmEveryTab`; page-control tab options); tab tooltip via `OnGetTabHint(Sender: TdxTabbedMDIManager; APage: TdxTabbedMDIPage; var AHint: string; var ACanShow: Boolean)` — `APage.MDIChild` is the child form (DLL-created children unsupported) |
| React to child activation | VCL `Screen.OnActiveFormChange` in the MDI parent (code below); a child's `OnActivate` misses new children and the last close. Not `TdxBarManager.MDIStateChangedHandlers` (internal API) |

# [Delphi](#tab/tabid-delphi)
```delphi
// MDI window list: dxBarListWindows: TdxBarListItem (ShowCheck = True) placed in a "Window" submenu
procedure TChildForm.FormCreate(Sender: TObject);
begin
  MainForm.dxBarListWindows.Items.AddObject(Caption, Self);
end;
procedure TChildForm.FormDestroy(Sender: TObject);
begin
  with MainForm.dxBarListWindows.Items do Delete(IndexOfObject(Self));
end;
procedure TMainForm.dxBarListWindowsGetData(Sender: TObject);   // OnGetData: mark the active child
begin
  dxBarListWindows.ItemIndex := dxBarListWindows.Items.IndexOfObject(ActiveMDIChild);
end;
procedure TMainForm.dxBarListWindowsClick(Sender: TObject);
begin
  with dxBarListWindows do
    if ItemIndex > -1 then TCustomForm(Items.Objects[ItemIndex]).Show;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TChildForm::FormCreate(TObject *Sender)
{
  MainForm->dxBarListWindows->Items->AddObject(Caption, this);
}
void __fastcall TChildForm::FormDestroy(TObject *Sender)
{
  MainForm->dxBarListWindows->Items->Delete(MainForm->dxBarListWindows->Items->IndexOfObject(this));
}
void __fastcall TMainForm::dxBarListWindowsGetData(TObject *Sender)
{
  dxBarListWindows->ItemIndex = dxBarListWindows->Items->IndexOfObject(ActiveMDIChild);
}
void __fastcall TMainForm::dxBarListWindowsClick(TObject *Sender)
{
  if (dxBarListWindows->ItemIndex > -1)
    ((TCustomForm*)dxBarListWindows->Items->Objects[dxBarListWindows->ItemIndex])->Show();
}
```

***

# [Delphi](#tab/tabid-delphi)
```delphi
// MDI parent: refresh Ribbon/toolbar state when another child becomes active
procedure TMainForm.FormCreate(Sender: TObject);
begin
  Screen.OnActiveFormChange := ActiveFormChange;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  Screen.OnActiveFormChange := nil;   // Screen outlives the form
end;

procedure TMainForm.ActiveFormChange(Sender: TObject);
begin
  UpdateControls;   // ActiveMDIChild = the new active child (nil after the last one closes);
end;                // also fires when a dialog or another form becomes active
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  Screen->OnActiveFormChange = ActiveFormChange;
}

void __fastcall TMainForm::FormDestroy(TObject *Sender)
{
  Screen->OnActiveFormChange = NULL;   // Screen outlives the form
}

void __fastcall TMainForm::ActiveFormChange(TObject *Sender)
{
  UpdateControls();   // ActiveMDIChild = the new active child (NULL after the last one closes)
}
```

***

## Troubleshooting

- **Toolbar invisible**: set `Bar.Visible := True`; with a Ribbon, a bar shows only once docked in a group.
- **Gaps/overlap**: batch changes in `BeginUpdate`/`EndUpdate`; set `Row`/`OneOnRow`.
- **`dsXxx`/`psXxx` unknown**: `TdxBarDockingStyle` / `TdxBarPaintStyle` are in `dxBar`.
- **Main menu not applied**: only one bar may have `IsMainMenu`; check `MainMenuBar`.
- **Duplicate buttons for one command**: use `ItemLinks.Add(ExistingItem)`, not a second `AddButton`.
- **Child-form toolbars not merged**: merging is automatic only on maximize unless the parent's `AlwaysMerge := True`; otherwise call `Merge`.
