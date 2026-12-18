# Customization Form, Layout Persistence & Drag-and-Drop — DevExpress ExpressVerticalGrid (VCL)

## When You Need This

- Customization Form
- Store/restore the layout
- Row drag and drop
- Migrating `dxInspector` controls

## Customization Form

`Customizing` (`TcxVerticalGridCustomizing`) controls the form; show it with
`cxDBVerticalGrid1.Customizing.Visible := True` (C++: `->Customizing->Visible = true`).

- Users drag rows to the form to hide them (`Visible` becomes `False`, `VisibleIndex` `-1`) and back to show them. Moving a category moves its children.
- Pages: **Rows** (editor and multi editor rows) and **Categories** (with **New...**/**Delete** buttons for creating categories). `ShowCategoryTab`, `ShowCategoryButtons` toggle them; `MakeRowSheetVisible`/`MakeCategorySheetVisible` switch pages.
- Rows can be rearranged in the grid only while the form is open: dropping on a row **header** makes the dragged row its child; dropping on the **indent** inserts it at that row's level.
- Per row: `Options.Moving`, `Options.CanMovedToCustomizationForm`, `Options.ShowInCustomizationForm` (all default `True`).
- `OnCustomizationFormVisibleChanged` fires when the form is shown or hidden.

## Store and Restore the Layout

| Methods | Storage |
|---|---|
| `StoreToIniFile(AStorageName, AReCreate = True)` / `RestoreFromIniFile(AStorageName)` | INI file |
| `StoreToRegistry(AStorageName, AReCreate = True)` / `RestoreFromRegistry(AStorageName)` | Registry key under `HKEY_CURRENT_USER` (`AStorageName` = key path) |
| `StoreToStream(AStream)` / `RestoreFromStream(AStream)` | Any `TStream` |

Saved: the grid's `Name`, `OptionsView.RowHeaderWidth`, `OptionsView.ValueWidth`; per row its class,
`Height`, `Visible`, `Expanded`, `Index`, and parent index. **The number of rows must be the same
when restoring**, otherwise restoring fails. **The grid must have a non-empty `Name`**: for a grid created
in code, set `Name` (for example `cxVerticalGrid1.Name := 'vgSettings'`) before storing — an unnamed grid
stores the layout but `RestoreFrom*` silently applies nothing. Rows created in code need no `Name`.

# [Delphi](#tab/tabid-delphi)
```delphi
cxDBVerticalGrid1.StoreToIniFile('c:\storetest.ini');
cxDBVerticalGrid1.RestoreFromIniFile('c:\storetest.ini');
cxDBVerticalGrid1.StoreToRegistry('Software\MyApp\VGrid');
```

# [C++](#tab/tabid-cpp)
```cpp
cxDBVerticalGrid1->StoreToIniFile("c:\\storetest.ini");
cxDBVerticalGrid1->RestoreFromIniFile("c:\\storetest.ini");
cxDBVerticalGrid1->StoreToRegistry("Software\\MyApp\\VGrid");
```

***

## Drag Rows to Other Controls

Dragging within the grid and to/from the Customization Form needs no code. To drag rows to another
vertical grid or a VCL control, set `DragMode := dmAutomatic` on both controls and handle the target's
`OnDragOver`/`OnDragDrop`. The drag object is a `TcxvgDragRowObject` (`Row` = dragged row).

Grid to grid (copy the row and its direct children, then delete the source row):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxVerticalGrid2DragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := (Source is TcxvgDragRowObject) and
    (TcxvgDragRowObject(Source).Row.VerticalGrid <> Sender);
end;

procedure TForm1.cxVerticalGrid2DragDrop(Sender, Source: TObject; X, Y: Integer);
var
  AGrid: TcxVerticalGrid;
  ADraggedRow, ARow, AParentRow: TcxCustomRow;
  I: Integer;
begin
  AGrid := Sender as TcxVerticalGrid;
  ADraggedRow := (Source as TcxvgDragRowObject).Row;
  AGrid.HitTest.ReCalculate(Point(X, Y));
  AParentRow := AGrid.HitTest.HitRow;               // nil = drop at the top level
  if Assigned(AParentRow) then
    ARow := AGrid.AddChild(AParentRow, TcxCustomRowClass(ADraggedRow.ClassType))
  else
    ARow := AGrid.Add(TcxCustomRowClass(ADraggedRow.ClassType));
  ARow.Assign(ADraggedRow);
  for I := 0 to ADraggedRow.Count - 1 do
    AGrid.AddChild(ARow, TcxCustomRowClass(ADraggedRow.Rows[I].ClassType)).Assign(ADraggedRow.Rows[I]);
  ADraggedRow.Free;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxVerticalGrid2DragOver(TObject *Sender, TObject *Source,
  int X, int Y, TDragState State, bool &Accept)
{
  TcxvgDragRowObject *AObj = dynamic_cast<TcxvgDragRowObject*>(Source);
  Accept = AObj && AObj->Row->VerticalGrid != Sender;
}

void __fastcall TForm1::cxVerticalGrid2DragDrop(TObject *Sender, TObject *Source, int X, int Y)
{
  TcxVerticalGrid *AGrid = static_cast<TcxVerticalGrid*>(Sender);
  TcxCustomRow *ADraggedRow = static_cast<TcxvgDragRowObject*>(Source)->Row;
  AGrid->HitTest->ReCalculate(Point(X, Y));
  TcxCustomRow *AParentRow = AGrid->HitTest->HitRow;   // NULL = drop at the top level
  TcxCustomRowClass AClass = ADraggedRow->ClassType();
  TcxCustomRow *ARow = AParentRow ? AGrid->AddChild(AParentRow, AClass) : AGrid->Add(AClass);
  ARow->Assign(ADraggedRow);
  for (int I = 0; I < ADraggedRow->Count; I++)
    AGrid->AddChild(ARow, ADraggedRow->Rows[I]->ClassType())->Assign(ADraggedRow->Rows[I]);
  delete ADraggedRow;
}
```

***

Grid to `TListBox` — build text from the dragged row:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ListBox1DragDrop(Sender, Source: TObject; X, Y: Integer);
var
  ARow: TcxCustomRow;
begin
  ARow := (Source as TcxvgDragRowObject).Row;
  if ARow is TcxCategoryRow then
    ListBox1.Items.Add(TcxCategoryRow(ARow).Properties.Caption)
  else if ARow is TcxEditorRow then
    ListBox1.Items.Add(TcxEditorRow(ARow).Properties.Caption + ' : ' +
      VarToStr(TcxEditorRow(ARow).Properties.Value));
end;
// OnDragOver: Accept := (Source is TcxvgDragRowObject) and
//   (TcxvgDragRowObject(Source).Row.VerticalGrid = cxVerticalGrid1);
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ListBox1DragDrop(TObject *Sender, TObject *Source, int X, int Y)
{
  TcxCustomRow *ARow = static_cast<TcxvgDragRowObject*>(Source)->Row;
  if (ARow->InheritsFrom(__classid(TcxCategoryRow)))
    ListBox1->Items->Add(static_cast<TcxCategoryRow*>(ARow)->Properties->Caption);
  else if (ARow->InheritsFrom(__classid(TcxEditorRow)))
    ListBox1->Items->Add(static_cast<TcxEditorRow*>(ARow)->Properties->Caption + " : " +
      VarToStr(static_cast<TcxEditorRow*>(ARow)->Properties->Value));
}
// OnDragOver: TcxvgDragRowObject *AObj = dynamic_cast<TcxvgDragRowObject*>(Source);
//   Accept = AObj && AObj->Row->VerticalGrid == cxVerticalGrid1;
```

***

Multi editor rows: iterate `TcxMultiEditorRow(ARow).Properties.Editors[I]` (`Caption`, `Value`).

## Migrate Legacy Inspector Controls

No code API converts them: replace the legacy control with its target, written in the `.dfm` or built in
code, using these mappings.

| Source | Target |
|---|---|
| `dxInspector` | `TcxVerticalGrid` |
| `dxDBInspector` | `TcxDBVerticalGrid` |
| `dxRTTIInspector` | `TcxRTTIInspector` |

- Rows: `IsCategory = True` → `TcxCategoryRow`; `TdxInspectorComplexRow` → `TcxMultiEditorRow`; others → `TcxEditorRow`. Keep the tree structure and data binding; re-attach **event handlers**.
- `PaintStyle`: `ipsCategorized`/`ipsNet` → `psdotNet`; `ipsExtended`/`ipsSimple`/`ipsStandard` → `psDelphi`. `Flat = True` → `LookAndFeel.Kind = lfFlat` (else `lfStandard`). `ioAutoBandCount` → `ulsBandsView` (else `ulsSingleRecordView`).
