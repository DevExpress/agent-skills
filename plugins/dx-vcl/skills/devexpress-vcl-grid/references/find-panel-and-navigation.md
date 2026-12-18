# Find Panel, Navigation, and Hit Tests — DevExpress ExpressQuantumGrid (VCL)

When you need to: show or configure the Find Panel, search incrementally or locate a value in code, focus the
first/next record or a record in another level, or find the record/cell/header under the mouse (hit tests). Grouping,
sorting, and selection: [grouping-sorting-and-navigation.md](grouping-sorting-and-navigation.md).

## Find Panel and Incremental Search

**Find Panel**: a search box that filters or highlights matching records; not available in Chart
Views or Grid Mode. Show it in code with `Controller.ShowFindPanel`/`HideFindPanel`.

# [Delphi](#tab/tabid-delphi)
```delphi
// uses cxFindPanel;  (fpdmManual, fplCompact, ...)
tvEmployees.FindPanel.DisplayMode := fpdmManual;   // fpdmNever (default)/fpdmManual (Ctrl+F)/fpdmAlways
tvEmployees.FindPanel.Behavior := fcbSearch;       // Highlight matches instead of filtering (fcbFilter)
tvEmployees.FindPanel.Location := fplGroupByBox;   // Table View; default fplSeparatePanel
tvEmployees.FindPanel.Layout := fplCompact;
tvEmployees.FindPanel.SearchInGroupRows := True;
tvEmployees.FindPanel.SearchInPreview := True;
tvEmployees.FindPanel.UseExtendedSyntax := True;   // Multiple criteria / operators in the box
tvEmployees.ScrollbarAnnotations.Active := True;   // Marks matches on the scrollbar
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "cxFindPanel.hpp" + #pragma link "cxFindPanel"
tvEmployees->FindPanel->DisplayMode = fpdmManual;
tvEmployees->FindPanel->Behavior = fcbSearch;
tvEmployees->FindPanel->Location = fplGroupByBox;
tvEmployees->FindPanel->Layout = fplCompact;
tvEmployees->FindPanel->SearchInGroupRows = true;
tvEmployees->FindPanel->SearchInPreview = true;
tvEmployees->FindPanel->UseExtendedSyntax = true;
tvEmployees->ScrollbarAnnotations->Active = true;
```

***

Other `FindPanel` options: `ShowFindButton`, `ShowClearButton`, `ShowCloseButton`,
`ShowNextButton`/`ShowPreviousButton` (search mode), `HighlightSearchResults`, `UseDelayedFind`/`ApplyInputDelay`
(ms), `ClearFindFilterTextOnClose`, `Position` (`fppTop` default/`fppBottom`). Exclude a column from the search with
its `Options.FilteringWithFindPanel := False`. Set or clear the search text in code with
`tvEmployees.DataController.FindCriteria.Text := 'ana +tr'` (`''` clears; extended syntax as typed by users).

**Incremental Search**: lets a user locate a record by typing the leading characters of the focused
column's value; navigate matches with Ctrl+Down/Ctrl+Up. Disabled by default — enable with
`OptionsBehavior.IncSearch := True`; opt a specific item out with `Options.IncSearch`. If cell
selection is off, set an explicit search column with `OptionsBehavior.IncSearchItem`.

### Find Panel, Incremental Search, and Navigator in the `.dfm` (verified)

View block lines (unit `cxFindPanel` for the `fp*` values; the navigator needs no extra unit). A custom navigator button
is an item of `Navigator.Buttons.CustomButtons`; its glyph comes from `Navigator.Buttons.Images`:

```dfm
  object cxGrid1: TcxGrid
    Left = 0
    Top = 0
    Width = 600
    Height = 400
    Align = alClient
    TabOrder = 0
    object tvStates: TcxGridDBTableView
      Navigator.Buttons.CustomButtons = <
        item
          Hint = 'Duplicate state'
          ImageIndex = 0
        end>
      Navigator.Buttons.Images = cxImageList1
      Navigator.Buttons.OnButtonClick = tvStatesNavigatorButtonsButtonClick
      Navigator.InfoPanel.Visible = True
      Navigator.Visible = True
      FindPanel.DisplayMode = fpdmAlways
      FindPanel.Layout = fplCompact
      DataController.DataSource = dsStates
      DataController.KeyFieldNames = 'ID'
      OptionsBehavior.IncSearch = True
      OptionsBehavior.NavigatorHints = True
      object tvStatesName: TcxGridDBColumn
        DataBinding.FieldName = 'Name'
      end
    end
    object cxGrid1Level1: TcxGridLevel
      GridView = tvStates
    end
  end
```

### View Navigator and Custom Buttons

`Navigator.Buttons.OnButtonClick(Sender: TObject; AButtonIndex: Integer; var ADone: Boolean)` fires for every button.
The 16 standard buttons have indexes `0..NavigatorButtonCount - 1` (`NavigatorButtonCount = 16`, unit `cxNavigator`);
custom button `I` has index `NavigatorButtonCount + I` (verified). Set `ADone := True` to skip the default action:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvStatesNavigatorButtonsButtonClick(Sender: TObject; AButtonIndex: Integer;
  var ADone: Boolean);
begin
  if AButtonIndex = NavigatorButtonCount then  // CustomButtons[0]: "Duplicate state"
  begin
    DuplicateFocusedState;  // Your routine: copy the field values, then mdStates.Append and assign them
    ADone := True;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesNavigatorButtonsButtonClick(TObject *Sender, int AButtonIndex,
  bool &ADone)
{
  if (AButtonIndex == NavigatorButtonCount) {  // CustomButtons[0]
    DuplicateFocusedState();
    ADone = true;
  }
}
```

***

Click a button in code with `tvStates.Navigator.Buttons.ClickButton(AIndex)`. Standard-button visibility lines
(`Navigator.Buttons.Insert.Visible = False`, …): [style-and-appearance.md](style-and-appearance.md#grid-menus-and-customization).
Icons for custom buttons: the `devexpress-vcl-icon-library` skill.

Locate a value in code through `DataController.Search` (`TcxCustomGridTableView` is in
`cxGridCustomTableView`):

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AView: TcxCustomGridTableView;
begin
  AView := TcxCustomGridTableView(Grid.FocusedView);
  AView.Controller.EditingController.HideEdit(True);
  AView.DataController.GotoFirst;
  AView.DataController.Search.Locate(tvFilmsCAPTION.Index, Edit1.Text);
  AView.DataController.Search.LocateNext(True);
  AView.DataController.Search.Cancel;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomGridTableView *AView = (TcxCustomGridTableView*)Grid->FocusedView;
AView->Controller->EditingController->HideEdit(true);
AView->DataController->GotoFirst();
AView->DataController->Search->Locate(tvFilmsCAPTION->Index, Edit1->Text);
AView->DataController->Search->LocateNext(true);
AView->DataController->Search->Cancel();
```

***

## Record and Level Navigation

`DataController.GotoFirst`/`GotoLast`/`GotoNext`/`GotoPrev` move through visible rows in display
order (includes group rows, excludes rows hidden inside collapsed groups). The View controller's
`Controller.GoToFirst`/`GoToLast`/`GoToNext`/`GoToPrev` do the same but can also cross master/detail
View boundaries. The focused row is `Controller.FocusedRecord`/`Controller.FocusedRecordIndex`
(visual/row index) — distinct from `DataController.FocusedRecordIndex` (record index in the data
controller, = `FocusedRecord.RecordIndex`; the row index equivalent is `DataController.FocusedRowIndex`); do
not conflate the two. Focus the first visible row: `Controller.FocusedRowIndex := 0` (after
`ViewData.Expand(True)` when grouped) or `Controller.GoToFirst`. In bound/synced mode, the dataset's own `First`/`Last`/`Next`/`Prior`/`MoveBy`
also move the focused row. The built-in View Navigator (`Navigator.Visible := True`) gives end
users first/previous/next/last/page buttons.

**Hit tests**: `Site.ViewInfo.GetHitTest(X, Y)` (or a `TPoint`) returns a `TcxCustomGridHitTest`; check
`HitTestCode` (e.g., `htRecord`) or the class (`TcxGridRecordHitTest.GridRecord`,
`TcxGridColumnHeaderHitTest.Column`). A data cell: `HitTestCode = htCell` (unit `cxGridCustomTableView`) and
`TcxGridRecordCellHitTest(AHitTest).Item` is the column — for example, in the View's `OnMouseUp`
(`Sender` is the `TcxGridSite`): `AHitTest := TcxGridSite(Sender).ViewInfo.GetHitTest(X, Y)` (verified). Find the
double-clicked record in the View's `OnDblClick`:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvCustomersDblClick(Sender: TObject);
var
  APoint: TPoint;
  AHitTest: TcxCustomGridHitTest;
begin
  GetCursorPos(APoint);
  with Grid.FocusedView.Site do
  begin
    AHitTest := ViewInfo.GetHitTest(ScreenToClient(APoint));
    if AHitTest is TcxGridRecordHitTest then
      OpenEditRecordDialog(TcxGridRecordHitTest(AHitTest).GridRecord); // Your routine
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvCustomersDblClick(TObject *Sender)
{
  TPoint APoint;
  GetCursorPos(&APoint);
  TcxGridSite *ASite = Grid->FocusedView->Site;
  APoint = ASite->ScreenToClient(APoint);
  if (TcxGridRecordHitTest *AHitTest =
        dynamic_cast<TcxGridRecordHitTest *>(ASite->ViewInfo->GetHitTest(APoint)))
    OpenEditRecordDialog(AHitTest->GridRecord); // Your routine
}
```

***
