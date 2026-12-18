# Editing Data — DevExpress ExpressQuantumGrid (VCL)

Runtime cell/record editing, in-place Edit Forms, and record deletion. For creating columns and
assigning in-place editors, see [columns-and-cells.md](columns-and-cells.md).

## When You Need This

- Cell values, find/focus records, edit permissions, Edit Form, New Item Row, per-row editors, validation, deleting

## Getting and Setting a Cell Value at Runtime

Generic approach, through the focused record's editing item:

# [Delphi](#tab/tabid-delphi)
```delphi
try
  with tvCustomers do
    if Assigned(Controller.EditingItem) then
    begin
      Controller.EditingItem.EditValue := Edit1.Text;
      DataController.Post;
    end;
except
  on E: Exception do
    ShowMessage('Cannot set a value due to the exception: ' + E.Message);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
try {
  if (tvCustomers->Controller->EditingItem != NULL) {
    tvCustomers->Controller->EditingItem->EditValue = Edit1->Text;
    tvCustomers->DataController->Post();
  }
} catch(Exception &e) {
  ShowMessage("Cannot set a value due to the exception: " + e.Message);
}
```

***

**Bound mode**, through the underlying `TField`:

# [Delphi](#tab/tabid-delphi)
```delphi
AFieldFilmCaption := tvFilmsCaption.DataBinding.Field;
AFilmDataSet := AFieldFilmCaption.DataSet;
AFilmDataSet.Insert;
AFieldFilmCaption.AsString := 'Harry Potter and the Sorcerer''s Stone';
AFilmDataSet.Post;
```

# [C++](#tab/tabid-cpp)
```cpp
TField *AFieldFilmCaption = tvFilmsCaption->DataBinding->Field;
TDataSet *AFilmDataSet = AFieldFilmCaption->DataSet;
AFilmDataSet->Insert();
AFieldFilmCaption->AsString = "Harry Potter and the Sorcerer's Stone";
AFilmDataSet->Post();
```

***

**Unbound/Provider mode** (also works bound), through `DataController.Values[recordIndex, itemIndex]` (`DisplayTexts[...]` for text; item index = `Column.Index`):

# [Delphi](#tab/tabid-delphi)
```delphi
for ARecordIndex := 0 to tvCustomers.DataController.RecordCount - 1 do
  tvCustomers.DataController.Values[ARecordIndex, AItemIndex] := ARecordIndex;
```

# [C++](#tab/tabid-cpp)
```cpp
for (int ARecordIndex = 0; ARecordIndex < tvCustomers->DataController->RecordCount; ARecordIndex++) {
  tvCustomers->DataController->Values[ARecordIndex][AItemIndex] = ARecordIndex;
}
```

***

**Records by key** (DB Views with `DataController.KeyFieldNames`; verified): `DataController.FindRecordIndexByKey(AKey)`
returns the record index (−1 if absent) — focus it with `DataController.FocusedRecordIndex := …`;
`DataController.GetKeyFieldsValues` returns the focused record's key (a `Variant`, an array for several key fields)
and `DataController.LocateByKey(AKey)` focuses that record again (keep the key before changes that rebuild the
View data); `DataController.GetRecordId(ARecordIndex)` is a record's key. Items by field name:
`tv.GetColumnByFieldName('Amount')` (Table/Banded), `lv.GetItemByFieldName('FullName')` (Layout/WinExplorer),
`cv.GetRowByFieldName(…)` (Card), or `DataController.GetItemByFieldName(…)`. Records of a group row:
`DataController.Groups.LoadRecordIndexes(AList, DataController.Groups.DataGroupIndexByRowIndex[Controller.FocusedRowIndex])`
fills a `TList` with record indexes (read them with `DataController.Values[Integer(AList[I]), AItemIndex]`).

Access-control properties involved: `Options.Editing`/`Options.Focusing` (item level),
`OptionsData.Editing` (View level, gates all items), `OptionsSelection.CellSelect` (View level).

## In-Place Edit Forms

An alternative to cell-by-cell editing: a panel embedded between grid rows, populated with one
standalone editor per column, plus Update/Cancel buttons — activated by double-click or F2. Enable
it by setting the View's `OptionsBehavior.EditMode` to `emInplaceEditForm` or
`emInplaceEditFormHideCurrentRow`. The form is a layout container built on ExpressLayoutControl; its
default layout spans `EditForm.DefaultColumnCount` columns and can be customized through the built-in
customization dialog (`Controller.ShowEditFormCustomizationDialog`) or the
`EditForm.UseDefaultLayout`/`DefaultStretch` properties. A column's `VisibleForEditForm` property controls whether it
appears in the form, and each included column gets a `LayoutItem`. Update/Cancel map to
`DataController.Post`/discard; setting `dcoImmediatePost` in `DataController.Options` posts changes
automatically on focus loss.

Related classes: `TcxGridInplaceEditFormLayoutItem`, `TcxGridCustomEditFormOptions` (unit `cxGridInplaceEditForm`).

`OptionsBehavior.EditMode` values: `emInplace` (default), `emInplaceEditForm`, `emInplaceEditFormHideCurrentRow`,
`emModalEditForm` (a separate modal form; style it in `OnDetachedEditFormInitialize(Sender: TcxGridTableView; AForm:
TForm)`). Other `EditForm` options: `CaptionMask = '[Trademark] [Model]'` (form caption from column captions),
`ItemHotTrack`, `DefaultStretch = fsHorizontal`. Open the form for a row in code:
`TcxGridDataRow(tvCars.Controller.FocusedRow).EditFormVisible := True`. Keep the layout default
(`EditForm.UseDefaultLayout = True`) and choose fields with `VisibleForEditForm = bTrue`/`bFalse`
(`TdxDefaultBoolean`) in each column block; a custom layout tree is generated by the customization dialog and is
not hand-written ([design-time-dfm.md](design-time-dfm.md) rule 9).

## New Item Row and Keyboard Entry

Table/Banded View `.dfm` (verified): `NewItemRow.Visible = True`, `NewItemRow.InfoText = 'Click here to add a new
row'` (+ `NewItemRow.SeparatorWidth`), and the data-entry behavior options `OptionsBehavior.FocusCellOnTab = True`,
`OptionsBehavior.GoToNextCellOnEnter = True`, `OptionsBehavior.FocusCellOnCycle = True` (Tab/Enter move cell by
cell and wrap to the next row). `OptionsBehavior.ImmediateEditor = False` opens editors only on a second click or
F2; `OptionsView.ShowEditButtons = gsebAlways` (`gsebNever` default/`gsebForFocusedRecord`) draws editor buttons in
every row; `OptionsData.CancelOnExit` cancels an unposted row when the grid loses focus.

## Different Editors per Row, Validation Icons, Expression Editor

**Per-row editor**: handle a column's `OnGetProperties` and return the `Properties` of a repository item
(never create properties in the handler). A provider/unbound value column holding mixed types uses
`DataBinding.ValueTypeClass := TcxVariantValueType` (`cxDataStorage`).

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvSkillsGradeGetProperties(Sender: TcxCustomGridTableItem;
  ARecord: TcxCustomGridRecord; var AProperties: TcxCustomEditProperties);
begin
  case Integer(ARecord.Values[tvSkillsKind.Index]) of
    0: AProperties := erSpinYears.Properties;      // TcxEditRepositorySpinItem
    1: AProperties := erImageComboLang.Properties; // TcxEditRepositoryImageComboBoxItem
    2: AProperties := erDate.Properties;           // TcxEditRepositoryDateItem
  end;                                             // else: the column's own editor
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvSkillsGradeGetProperties(TcxCustomGridTableItem *Sender,
  TcxCustomGridRecord *ARecord, TcxCustomEditProperties *&AProperties)
{
  switch ((int)ARecord->Values[tvSkillsKind->Index]) {
    case 0: AProperties = erSpinYears->Properties; break;
    case 1: AProperties = erImageComboLang->Properties; break;
    case 2: AProperties = erDate->Properties; break;
  }
}
```

***

**Error icons without blocking input**: the column's editor needs `Properties.ValidationOptions =
[evoShowErrorIcon, evoAllowLoseFocus]`; the column's `OnValidateDrawValue` sets `AData.ErrorType := eetError` and
`AData.ErrorText` (enum in `cxEdit`; `AValue` can be `Null`). `ScrollbarAnnotations.ShowErrors` then marks these rows
on the scrollbar ([conditional-formatting.md](conditional-formatting.md#scrollbar-annotations)). For calculated
(`DataBinding.Expression`) columns, `DataController.ErrorCodes[ARecord.RecordIndex, Sender.Index] > 0` reports a
formula error for the cell.

**Expression Editor at run time**: `OptionsCustomize.ColumnExpressionEditing := True` adds the header-menu command
for calculated columns (needs `TcxGridPopupMenu`); `tvOrdersTotal.ShowExpressionEditor` opens it in code.

## Custom Row Layout (Table View)

`RowLayout.Active = True` turns each data row into a small layout (fields side by side/stacked, with captions)
built from the columns that have `VisibleForRowLayout = bTrue`. Options (all `.dfm`-verified on
`TcxGridDBTableView`): `RowLayout.CaptionSuffix = ':'`, `RowLayout.CellBorders = False`, `RowLayout.DefaultStretch =
fsHorizontal`, `RowLayout.SmartCellNavigation = True`, `RowLayout.MinValueWidth`; hide headers with
`OptionsView.Header = False` for a card-like list. Users rearrange the template through
`Controller.ShowRowLayoutCustomizationDialog`. Leave `RowLayout.UseDefaultLayout` at `True` when writing the `.dfm`;
the arranged template is stored as a generated `TcxGridTableRowLayoutSerializationOwner` tree that is not
hand-written. A column's place in the template is `Column.RowLayoutItem`.

## Deleting Records

Requires the View's `OptionsData.Deleting := True` (enables Del/Ctrl+Del at runtime);
`OptionsSelection.MultiSelect` for multi-row selection; `OptionsData.DeletingConfirmation` for a
confirmation dialog. Programmatic deletion uses data controller methods:

# [Delphi](#tab/tabid-delphi)
```delphi
try
  tvCustomers.DataController.DeleteSelection; // Deletes all selected records
except
  on E: Exception do
    ShowMessage('Cannot delete selected records due to the exception: ' + E.Message);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
try {
  tvCustomers->DataController->DeleteSelection(); // Deletes all selected records
} catch(Exception &e) {
  ShowMessage("Cannot delete selected records due to the exception: " + e.Message);
}
```

***

`TcxCustomDataController.DeleteFocused` (no parameters) deletes only the focused record instead of
the full selection.
