# Advanced Features — DevExpress ExpressQuantumGrid (VCL)

Drag-and-drop, persisting a grid's layout, loading many records with the loading indicator, migrating from
`TDBGrid`, and Chart View data groups / drill-down.

Units: `TcxGridSite` (`cxGridCustomView`), `TcxGridChartDataGroup`/`TcxGridDBChartDataGroup`
(`cxGridChartView`/`cxGridDBChartView`); `TDBGrid` migration editors: `cxTextEdit`, `cxButtonEdit`,
`cxDropDownEdit` (combo box), `cxDBLookupComboBox`.

## When You Need This

- Drag and drop, save/restore layout (also on column move/resize), bulk loading without flicker, `TDBGrid` migration,
  Chart drill-down, preview

## Drag-and-Drop

Grid records are hosted by a `TcxGridSite`, not the View itself — Views are not controls and cannot
start a drag directly. With `DragMode := dmAutomatic` on the View, dragging starts automatically;
otherwise, start it manually from the site's `OnMouseDown`, checking the hit test so only clicks on
a record start a drag:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvCustomersMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  with TcxGridSite(Sender) do
    if ViewInfo.GetHitTest(X, Y).HitTestCode = htRecord then
      BeginDrag(False);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvCustomersMouseDown(TObject *Sender, TMouseButton Button,
  TShiftState Shift, int X, int Y)
{
  TcxGridSite *ASite = (TcxGridSite *)Sender;
  if (ASite->ViewInfo->GetHitTest(X, Y)->HitTestCode() == htRecord)
    ASite->BeginDrag(false);
}
```

***

Handle `OnDragOver`/`OnDragDrop` on the drop target, accepting only when `Source` is a
`TcxDragControlObject` whose `Control` is the `TcxGridSite`/`TcxGrid`. Related behavior options:
`OptionsBehavior.DragFocusing`/`DragHighlighting`/`DragOpening`/`DragScrolling` (and
`TcxCustomGrid.DragOpening` for root-level tab dragging).

**Moving rows between two grids** (the demo's pattern): `DragMode = dmAutomatic` and
`OptionsSelection.MultiSelect = True` on both Views (`.dfm`), the same `OnDragOver`/`OnEndDrag` handlers on both,
and `OnStartDrag` to remember the source View. In `OnEndDrag(Sender, Target: TObject; X, Y: Integer)`, find the
target View from the screen point, then change the underlying records (for example, a field that a filter or
grouping on the target uses). Read the dragged records with `Controller.SelectedRecordCount`/
`SelectedRecords[I]` (skip group rows: `if SelectedRecords[I].IsData`), taking each key with
`DataController.GetRecordId(SelectedRecords[I].RecordIndex)` (needs `KeyFieldNames`) and editing the dataset after
`Locate` — not through the grid while iterating. A drop on a group row: hit-test the target site
(`ViewInfo.GetHitTest(Site.ScreenToClient(P))` is `TcxGridRecordHitTest`) and read the group value from
`GridRecord.Values[GroupedColumns[0].Index]` (`GroupedColumnCount`/`GroupedColumns[]` on the View).

**Supplying a custom drag object** through `OnStartDrag` (`TcxCustomGridView.OnStartDrag`, type
`TStartDragEvent`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvItemsStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  DragObject := TMyDragControlObject.Create(Sender as TcxGridSite);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvItemsStartDrag(TObject *Sender, TDragObject *&DragObject)
{
  DragObject = new TMyDragControlObject((TcxGridSite*)Sender);
}
```

***

`TMyDragControlObject` is a `TDragControlObjectEx` descendant overriding `GetDragImages` to supply a
custom drag image (for example, showing "Dragging N records from the X View").

## Persisting Grid Layout

`TcxCustomGridView` (unit `cxGridCustomView`) offers three storage backends, each with matching
Store/Restore method pairs: registry (`StoreToRegistry`/`RestoreFromRegistry`), INI file
(`StoreToIniFile`/`RestoreFromIniFile`), and stream (`StoreToStream`/`RestoreFromStream`; also
`StoreDataViewState`/`RestoreDataViewState` and their stream variants for data-only state).
`TcxGridStorageOptions` flags select what to persist: `gsoUseFilter`, `gsoUseSummary`,
`gsoUseDataViewState`, `gsoFocusedItem`, `gsoFocusedRecord`, `gsoFocusedView`, `gsoSelected`,
`gsoTopRecord`, `gsoExpanded`, `gsoDetail` (constant `cxGridStoreAllDataViewStates` selects all data-view-state flags — everything except
`gsoUseFilter`/`gsoUseSummary`).

Items are matched by `Name`: columns created in code (`CreateColumn`) have no name, so `RestoreFrom*` silently skips
their visibility — set `Column.Name` (unique on the form) before you store. The View and grid need no name.

**What a column stores** with any `AOptions` (also `[]`): position (`Index`), `Visible`, `Width`, `SortOrder`/
`SortIndex`, `GroupIndex`, and the calculated column's `DataBinding.Expression`. `AOptions = []` (the `StoreTo*`
default) therefore saves the column layout, sorting, and grouping without the filter. Pass `[]` to `RestoreFrom*`
too, because its default `[gsoUseFilter, gsoUseSummary]` also restores the filter and summaries. A restore overwrites
an `Expression` changed in code or in the `.dfm`. Delete the stored layout after you change column definitions.

**Save while the user rearranges columns**: the Table/Banded View's `OnColumnPosChanged` and `OnColumnSizeChanged`
(`(Sender: TcxGridTableView; AColumn: TcxGridColumn)`) fire after a column is moved or resized; sorting and grouping
changes fire `DataController.OnSortingChanged`/`OnGroupingChanged` (`(Sender: TObject)`). Call
`tvStates.StoreToIniFile(AFileName, True, [])` from them and from the form's `OnClose`. Restore once in `OnCreate`
(`RestoreFromIniFile(AFileName, False, False, [])` when the file exists).

```delphi
procedure StoreToRegistry(const AStorageName: string; AReCreate: Boolean = True;
  AOptions: TcxGridStorageOptions = []; const ASaveViewName: string = ''; const AOwnerName: string = '');
procedure RestoreFromRegistry(const AStorageName: string; AChildrenCreating: Boolean = True;
  AChildrenDeleting: Boolean = False; AOptions: TcxGridStorageOptions = [gsoUseFilter, gsoUseSummary];
  const ARestoreViewName: string = ''; const AOwnerName: string = '');
```

**Copy layout from one View to another** (root registry key is always `HKEY_CURRENT_USER`):

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AStoreKey, ASaveViewName: string;
  I: Integer;
  AOptions: TcxGridStorageOptions;
begin
  AStoreKey := 'Software\MyProjects\TestStoring';
  ASaveViewName := 'tvSource Layout';
  AOptions := [];
  for I := 0 to tvSource.ItemCount - 1 do
    tvTarget.CreateItem;
  tvSource.StoreToRegistry(AStoreKey, True, AOptions, ASaveViewName);
  tvTarget.RestoreFromRegistry(AStoreKey, False, False, AOptions, ASaveViewName);
  tvTarget.DataController.DataSource := tvSource.DataController.DataSource;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
String AStoreKey = "Software\\MyProjects\\TestStoring";
String ASaveViewName = "tvSource Layout";
TcxGridStorageOptions AOptions;
for(int I = 0; I<tvSource->ItemCount; I++)
  tvTarget->CreateItem();
tvSource->StoreToRegistry(AStoreKey, true, AOptions, ASaveViewName);
tvTarget->RestoreFromRegistry(AStoreKey, false, false, AOptions, ASaveViewName);
tvTarget->DataController->DataSource = tvSource->DataController->DataSource;
```

***

Both Views need matching sequential zero-based item IDs for the restore to map columns correctly.

**Persisting non-standard properties** with `OnGetStoredProperties`/`OnGetStoredPropertyValue`/
`OnSetStoredPropertyValue`/`OnInitStoredObject` (all on `TcxCustomGridView`; equivalents exist per
item on `TcxCustomGridTableItem` and per band on `TcxGridBand`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.GetStoredProperties(Sender: TcxCustomGridView; AProperties: TStrings);
begin
  AProperties.Add('Indicator');
  AProperties.Add('IndicatorWidth');
end;

procedure TForm1.GetStoredPropertyValue(Sender: TcxCustomGridView; const AName: string;
  var AValue: Variant);
begin
  if (AName = 'Indicator') and (Sender is TcxGridTableView) then
    AValue := TcxGridTableView(Sender).OptionsView.Indicator;
end;

procedure TForm1.SetStoredPropertyValue(Sender: TcxCustomGridView; const AName: string;
  const AValue: Variant);
begin
  if (AName = 'Indicator') and (Sender is TcxGridTableView) then
    TcxGridTableView(Sender).OptionsView.Indicator := AValue;
end;

procedure TForm1.InitStoredObject(Sender: TcxCustomGridView; AObject: TObject);
begin
  if AObject is TcxGridBandedColumn then
    with TcxGridBandedColumn(AObject) do
    begin
      OnGetStoredProperties := colGetStoredProperties;
      OnGetStoredPropertyValue := colGetStoredPropertyValue;
      OnSetStoredPropertyValue := colSetStoredPropertyValue;
    end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::GetStoredProperties(TcxCustomGridView *Sender, TStrings *AProperties)
{
  AProperties->Add("Indicator");
  AProperties->Add("IndicatorWidth");
}

void __fastcall TForm1::GetStoredPropertyValue(TcxCustomGridView *Sender,
      const String AName, Variant &AValue)
{
  if(AName == "Indicator") {
    if(dynamic_cast<TcxGridTableView*>(Sender)) {
      AValue = ((TcxGridTableView*)Sender)->OptionsView->Indicator;
      return;
    }
  }
}

void __fastcall TForm1::SetStoredPropertyValue(TcxCustomGridView *Sender, const String AName, const Variant &AValue)
{
  if(AName == "Indicator") {
    if(dynamic_cast<TcxGridTableView*>(Sender)) {
      ((TcxGridTableView*)Sender)->OptionsView->Indicator = AValue;
      return;
    }
  }
}

void __fastcall TForm1::InitStoredObject(TcxCustomGridView *Sender, TObject *AObject)
{
  if(dynamic_cast<TcxGridBandedColumn*>(AObject)) {
    TcxGridBandedColumn* AGridColumn = dynamic_cast<TcxGridBandedColumn*>(AObject);
    AGridColumn->OnGetStoredProperties = colGetStoredProperties;
    AGridColumn->OnGetStoredPropertyValue = colGetStoredPropertyValue;
    AGridColumn->OnSetStoredPropertyValue = colSetStoredPropertyValue;
  }
}
```

***

## Loading Many Records: No Flicker, Loading Indicator

`cxGrid1.BeginUpdate(lsimImmediate)` … `cxGrid1.EndUpdate` locks painting and shows the grid's built-in loading image
over it at once (`lsimPending` shows it only if the lock lasts; default `lsimNever`; enum in unit `cxControls`).
Inside the lock, call the dataset's `DisableControls`/`EnableControls` around the inserts. Verified with 5,000
`TdxMemData` appends. `TcxCustomGridView.BeginUpdate` takes the same parameter. Look of the image:
`cxGrid1.LockedStateImageOptions` (`.dfm`-published: `Effect = lsieLight|lsieDark`, `ShowText = True`,
`Text = 'Loading...'`, `Color`, `Font`, `AssignedValues`). Sorting, grouping, filtering, and best fit show it
automatically for slow operations: `OptionsBehavior.ShowLockedStateImageOptions` (`Sorting`/`Grouping`/`Filtering`/
`BestFit` = `lsimPending` by default, `Posting = lsimNever`).

## Migrating from TDBGrid

No code API converts a grid: replace a `TDBGrid` (also `TdxDBGrid`/`TdxDBGridLayout`, `TwwDBGrid`)
with a `TcxGrid` written in the `.dfm` or built in code, using the mappings below. Target View: a
`TDBGrid` maps to a Table View (`TcxGridDBTableView`); a `TwwDBGrid` to a Banded Table View
(`TcxGridDBBandedTableView`); a `TdxDBGrid`/`TdxDBGridLayout` to either, depending on its
configuration. Re-attach event handlers to the new View/columns and wire up master-detail
relationships (see [master-detail-and-levels.md](master-detail-and-levels.md)).

Column editor mapping (by `ButtonStyle`/field; set through `PropertiesClass`, or `PropertiesClassName` in the `.dfm`):
`cbsAuto` + lookup field → `TcxLookupComboBoxProperties`; `cbsAuto` + `PickList.Count > 0` →
`TcxComboBoxProperties`; `cbsAuto` + no pick list → `TcxTextEditProperties`; `cbsEllipsis` →
`TcxButtonEditProperties`; `cbsNone` with `ReadOnly` or non-left alignment → `TcxTextEditProperties`;
otherwise the column's editor follows the field type (see [columns-and-cells.md](columns-and-cells.md)).

Selected `TDBGrid.Options` flag mappings: `dgAlwaysShowEditor` → `OptionsBehavior.AlwaysShowEditor`;
`dgConfirmDelete` → `OptionsData.DeletingConfirmation`; `dgEditing` → `OptionsData.Editing`;
`dgIndicator` → `OptionsView.Indicator`; `dgMultiSelect` → `OptionsSelection.MultiSelect`;
`dgRowSelect` → `OptionsSelection.CellSelect` (inverted); `dgTitles` → `OptionsView.Header`.
Color/font: `TDBGrid.Color`/`Font` → View `Styles.Content`; `TDBGrid.FixedColor`/`TitleFont` → View
`Styles.Header`/`Styles.Indicator`.

## Chart View Data Groups and Drill-Down

Chart View data groups (`TcxGridChartDataGroup`/`TcxGridDBChartDataGroup`) build a multilevel,
drill-down chart without custom code. `Index` controls level ordering (`0` = first, drilled into
first); `DataBinding.FieldName` binds a group to a dataset field.

# [Delphi](#tab/tabid-delphi)
```delphi
with chvOrders.CreateDataGroup do
  DataBinding.FieldName := 'PaymentType';
with chvOrders.CreateDataGroup do
begin
  DataBinding.FieldName := 'PurchaseDate';
  Index := 0;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxGridDBChartDataGroup *dgPaymentType =
  (TcxGridDBChartDataGroup*) chvOrders->CreateDataGroup();
dgPaymentType->DataBinding->FieldName = "PaymentType";
TcxGridDBChartDataGroup *dgPurchaseDate =
  (TcxGridDBChartDataGroup*) chvOrders->CreateDataGroup();
dgPurchaseDate->DataBinding->FieldName = "PurchaseDate";
dgPurchaseDate->Index = 0;
```

***

End-user reordering is gated by `OptionsCustomize.DataGroupMoving`; drill-up method by
`OptionsCustomize.DataDrillUpMethod`. `TcxGridChartView.ToolBox` automatically shows a data level navigator
once at least one data group is visible (`ToolBox.Visible`/`ToolBox.DataLevelsInfoVisible`).
Series aggregation for grouped values uses `GroupSummaryKind` (default `skSum`). See
[views-overview.md](views-overview.md) for creating series/categories on a Chart View.

Companion grid-view elements shown by a data level navigator: **Data Level Active Value** (the
navigator's visual representation of a data group's active drill value), **Data Level Dropdown**
(the popup listing all unique category values for a data level so a user can pick a drill target),
and **Data Level Navigator** itself (the toolbox strip showing the full data-level hierarchy, with
drag-and-drop reordering).

## Preview Section

An Outlook-style band shown above/below each data row (Table/Banded Table Views only) that
displays a memo-like field's content spanning the full column width. Set `Preview.Column` (or a
column's `IsPreview := True`, which automatically hides that column from `VisibleItems`) and
`Preview.Visible := True`. Layout: `Preview.AutoHeight`, `Preview.MaxLineCount`,
`Preview.LeftIndent`/`RightIndent`, `Preview.Place`. Style through `Styles.Preview`/
`Styles.OnGetPreviewStyle`.
