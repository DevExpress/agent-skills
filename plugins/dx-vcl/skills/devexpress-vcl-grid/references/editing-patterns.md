# Editing Patterns — DevExpress ExpressQuantumGrid (VCL)

Recipes for the record being edited: change other cells without posting, live text while typing, read-only records
that stay focusable, validation and new-record defaults in bound mode, Enter in the last cell appends a record, an
ellipsis-button column, and an unbound check box column in a DB View. All behavior below was verified at run time on a
`TcxGridDBTableView` bound to a `TdxMemData` (Delphi). Cell values, Edit Form, New Item Row: [editing.md](editing.md).

## When You Need This

- Reset or fill other cells when one cell changes, before the record is posted
- Read the text being typed; block editing for some records; validate or prefill a record in bound mode
- Append a record from the keyboard; pick a cell value from a dialog; keep unbound values in a DB View

## Writing Cells of the Edited Record Without Posting

`Column.EditValue := V` writes `V` into the focused record's edit buffer: a bound dataset enters `dsEdit`, nothing is
posted until the user leaves the row or presses Post (or code calls `DataController.Post`), and Esc /
`DataController.Cancel` restores the old values. The low-level form is
`DataController.SetEditValue(Column.Index, V, evsValue)` (`evsValue` is declared in unit `cxDataUtils`).

**Event order**: the View's `OnEditValueChanged` and the column's `Properties.OnEditValueChanged` fire **before** the
grid stores the editor's value in the record (for a text editor, once when the editor closes or focus moves to
another cell, not on every keystroke). Writing another cell at that point reloads the open editor from the record and
silently drops the user's edit. Store the editor's value first with `Edit.PostEditValue`:

# [Delphi](#tab/tabid-delphi)
```delphi
// .dfm, View block: OnEditValueChanged = tvStatesEditValueChanged
procedure TForm1.tvStatesEditValueChanged(Sender: TcxCustomGridTableView;
  AItem: TcxCustomGridTableItem);
begin
  if AItem = tvStatesName then
  begin
    Sender.Controller.EditingController.Edit.PostEditValue;  // Keep the typed name
    tvStatesPopulation.EditValue := 0;                       // Same record, not posted
    tvStatesArea.EditValue := 0;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesEditValueChanged(TcxCustomGridTableView *Sender,
  TcxCustomGridTableItem *AItem)
{
  if (AItem == tvStatesName) {
    Sender->Controller->EditingController->Edit->PostEditValue();
    tvStatesPopulation->EditValue = 0;
    tvStatesArea->EditValue = 0;
  }
}
```

***

The handler uses only grid calls, so it also applies to unbound and provider (`TcxCustomDataSource`) mode, where
there are no `TField` events.

**Live text while typing** (the value is not stored yet): the View's `OnEditChanged(Sender: TcxCustomGridTableView;
AItem: TcxCustomGridTableItem)` fires on every change; read `Sender.Controller.EditingController.Edit.EditingValue`
(for example, `Length(VarToStr(...))` for a character count). Keys in the open editor: `OnEditKeyDown` /
`OnEditKeyPress` ([events.md](events.md#view-events-tcxcustomgridtableview--tcxgridtableview)).

## Read-Only Records That Stay Focusable

The View's `OnEditing` vetoes the in-place editor; focus, selection, and Ctrl+C keep working (do not use
`OnCanFocusRecord`, which blocks focus). Check `AItem` too for read-only cells in some rows only:

# [Delphi](#tab/tabid-delphi)
```delphi
// .dfm, View block: OnEditing = tvStatesEditing
procedure TForm1.tvStatesEditing(Sender: TcxCustomGridTableView;
  AItem: TcxCustomGridTableItem; var AAllow: Boolean);
var
  AValue: Variant;
begin
  AValue := Sender.Controller.FocusedRecord.Values[tvStatesAdmitted.Index];
  AAllow := VarIsNull(AValue) or (YearOf(AValue) <= 1900);  // System.DateUtils
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesEditing(TcxCustomGridTableView *Sender,
  TcxCustomGridTableItem *AItem, bool &AAllow)
{
  Variant AValue = Sender->Controller->FocusedRecord->Values[tvStatesAdmitted->Index];
  AAllow = VarIsNull(AValue) || YearOf(VarToDateTime(AValue)) <= 1900;
}
```

***

`OnEditing` does not stop deleting (`OptionsData.Deleting`) or writes from code.

## Validation and New-Record Defaults in Bound Mode

A DB View's `DataController` (`TcxGridDBDataController`) does not publish `OnBeforePost`, `OnAfterPost`,
`OnNewRecord`, or `OnRecordChanged`, and the bound post path never calls them: they work only in unbound and provider
mode (`TcxGridTableView`). In bound mode, use the dataset's events. The grid does not report `EAbort`. When `BeforePost`
calls `Abort`, the row stays in edit/insert mode and the user stays on it. Focus the offending cell before `Abort`, and
show a message once there (each post attempt calls `BeforePost` once):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.mdStatesBeforePost(DataSet: TDataSet);
begin
  if DataSet.FieldByName('Area').IsNull or (DataSet.FieldByName('Area').AsFloat <= 0) then
  begin
    MessageDlg('Area must be greater than 0.', mtWarning, [mbOK], 0);
    tvStates.Controller.FocusedItem := tvStatesArea;
    Abort;
  end;
end;

procedure TForm1.mdStatesBeforeInsert(DataSet: TDataSet);
begin
  FPrevRegion := DataSet.FieldByName('Region').Value;  // Still on the previously focused record
end;

procedure TForm1.mdStatesNewRecord(DataSet: TDataSet);
begin
  DataSet.FieldByName('Region').Value := FPrevRegion;
end;

procedure TForm1.mdStatesAfterInsert(DataSet: TDataSet);
begin
  tvStates.Controller.FocusedItem := tvStatesName;  // Cursor in the Name cell of the new row
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::mdStatesBeforePost(TDataSet *DataSet)
{
  if (DataSet->FieldByName("Area")->IsNull || DataSet->FieldByName("Area")->AsFloat <= 0) {
    MessageDlg("Area must be greater than 0.", mtWarning, TMsgDlgButtons() << mbOK, 0);
    tvStates->Controller->FocusedItem = tvStatesArea;
    Abort();
  }
}

void __fastcall TForm1::mdStatesBeforeInsert(TDataSet *DataSet)
{
  FPrevRegion = DataSet->FieldByName("Region")->Value;
}

void __fastcall TForm1::mdStatesNewRecord(TDataSet *DataSet)
{
  DataSet->FieldByName("Region")->Value = FPrevRegion;
}

void __fastcall TForm1::mdStatesAfterInsert(TDataSet *DataSet)
{
  tvStates->Controller->FocusedItem = tvStatesName;
}
```

***

`FPrevRegion: Variant` is a form field. `OptionsBehavior.FocusFirstCellOnNewRecord = True` focuses the first visible
column of a new row without code.

## Enter in the Last Cell Appends a Record

`OptionsBehavior.GoToNextCellOnEnter`/`FocusCellOnCycle` move Enter cell by cell but never append. Append from the
View's `OnEditKeyDown`, closing the editor first so the current record is posted:

# [Delphi](#tab/tabid-delphi)
```delphi
// .dfm, View block: OnEditKeyDown = tvStatesEditKeyDown
procedure TForm1.tvStatesEditKeyDown(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem;
  AEdit: TcxCustomEdit; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) and (AItem.VisibleIndex = Sender.VisibleItemCount - 1) and
    Sender.Controller.FocusedRecord.IsLast then
  begin
    Key := 0;
    Sender.Controller.EditingController.HideEdit(True);  // Store the value
    Sender.DataController.Append;                        // Posts the current record
    Sender.Controller.FocusedItem := Sender.VisibleItems[0];
    Sender.Controller.EditingController.ShowEdit;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesEditKeyDown(TcxCustomGridTableView *Sender,
  TcxCustomGridTableItem *AItem, TcxCustomEdit *AEdit, Word &Key, TShiftState Shift)
{
  if (Key == VK_RETURN && Shift.Empty() && AItem->VisibleIndex == Sender->VisibleItemCount - 1 &&
      Sender->Controller->FocusedRecord->IsLast) {
    Key = 0;
    Sender->Controller->EditingController->HideEdit(true);
    Sender->DataController->Append();
    Sender->Controller->FocusedItem = Sender->VisibleItems[0];
    Sender->Controller->EditingController->ShowEdit();
  }
}
```

***

`OnEditKeyDown` fires only while an editor is open. For a focused cell without an editor, handle the View's
`OnKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState)` the same way.

## Ellipsis-Button Column: Pick a Value Without Posting

Column `.dfm` block (verified to load; unit `cxButtonEdit`). `Options.ShowEditButtons = isebAlways` paints the button
in every row, not only in the open editor:

```dfm
      object tvStatesCapital: TcxGridDBColumn
        DataBinding.FieldName = 'Capital'
        PropertiesClassName = 'TcxButtonEditProperties'
        Properties.Buttons = <
          item
            Default = True
            Kind = bkEllipsis
          end>
        Properties.OnButtonClick = tvStatesCapitalPropertiesButtonClick
        Options.ShowEditButtons = isebAlways
      end
```

`Sender` is the in-place `TcxButtonEdit`. Assign its `EditValue`, then `PostEditValue` to put the value in the
record, which is still unposted (verified):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvStatesCapitalPropertiesButtonClick(Sender: TObject; AButtonIndex: Integer);
var
  ACity: string;
begin
  if PickSettlement(tvStates.Controller.FocusedRecord.Values[tvStatesID.Index], ACity) then  // Your dialog
  begin
    TcxButtonEdit(Sender).EditValue := ACity;
    TcxButtonEdit(Sender).PostEditValue;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesCapitalPropertiesButtonClick(TObject *Sender, int AButtonIndex)
{
  String ACity;
  if (PickSettlement(tvStates->Controller->FocusedRecord->Values[tvStatesID->Index], ACity)) {
    TcxButtonEdit *AEdit = static_cast<TcxButtonEdit *>(Sender);
    AEdit->EditValue = ACity;
    AEdit->PostEditValue();
  }
}
```

***

## Unbound Check Box Column in a DB View

An unbound column (`DataBinding.ValueType`, no `FieldName`) in a DB View stores its values per record key: set
`DataController.KeyFieldNames`. The values survive sorting, filtering, and grouping. **Any post** (from the grid or
from code) reloads the data and clears them, unless `DataController.DataModeController.SmartRefresh = True`
(verified). View block (verified to load; add `cxCheckBox` to `uses`):

```dfm
    object tvStates: TcxGridDBTableView
      DataController.DataSource = dsStates
      DataController.DataModeController.SmartRefresh = True
      DataController.KeyFieldNames = 'ID'
      object tvStatesName: TcxGridDBColumn
        DataBinding.FieldName = 'Name'
      end
      object tvStatesVisited: TcxGridDBColumn
        Caption = 'Visited'
        DataBinding.ValueType = 'Boolean'
        PropertiesClassName = 'TcxCheckBoxProperties'
      end
    end
```

In code: `DataController.Values[DataController.FindRecordIndexByKey(AKey), tvStatesVisited.Index]`. With
`SmartRefresh`, the grid does not reload records that code adds or changes in the dataset outside the grid (for
example, under `DisableControls`). After such a bulk change, set `SmartRefresh := False`, call
`DataController.RefreshExternalData`, then set `SmartRefresh := True` again. That full reload clears the unbound
values.
