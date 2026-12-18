# Rows — DevExpress ExpressVerticalGrid (VCL)

Every grid element is a row; rows nest into a tree (`TcxCustomVerticalGrid.Rows` holds all rows,
`TcxCustomRow.Rows` holds a row's children). Moving or hiding a parent moves/hides its children.

## When You Need This

- Row class hierarchy
- Category and multi editor rows
- Move/reparent, find (`RowByName`), focus, expand rows

## Row Classes (unit `cxVGrid` unless noted)

| Row type | Classes | Cells | `Properties` |
|---|---|---|---|
| Base | `TcxCustomRow` (abstract) | — | — |
| Category | `TcxCategoryRow` | One header cell, no data; groups child rows | `TcxCaptionRowProperties` (`Caption`, `ImageIndex`, `Hint`) |
| Editor | `TcxCustomEditorRow` (abstract), `TcxEditorRow`, `TcxDBEditorRow` (`cxDBVGrid`) | Header cell + one data cell per record | `TcxEditorRowProperties` / `TcxDBEditorRowProperties` |
| Multi editor | `TcxCustomMultiEditorRow` (abstract), `TcxMultiEditorRow`, `TcxDBMultiEditorRow` (`cxDBVGrid`) | Several header/data cell pairs in one row | `TcxMultiEditorRowProperties` (`Editors` collection) |

Code that walks `Rows` gets `TcxCustomRow`; type-check (`is` / `InheritsFrom`) and cast before using
`Properties`. Per-row settings: `Options` (`TcxRowOptions`), `Styles` (`TcxCategoryRowStyles` /
`TcxEditorRowStyles`).

## Category Rows

Add related rows as **children** of a `TcxCategoryRow` (`AddChild`) so users can expand/collapse the
group — code: [SKILL.md Quick Start](../SKILL.md#quick-start-example). Categories can be nested
(sub-categories). `OptionsView.CategoryExplorerStyle := True` paints categories in Explorer style
(overrides `Styles.Header` of category rows); `False` (default) paints a tree-view style.

## Multi Editor Rows

In the `.dfm`: items of the row's `Properties.Editors = < item … end>` collection, each with `Caption`,
`DataBinding.FieldName` (DB rows) or `DataBinding.ValueType`, and `EditPropertiesClassName`
([design-time-dfm.md](design-time-dfm.md)). In code, each `Editors.Add` item behaves like a small editor row:

# [Delphi](#tab/tabid-delphi)
```delphi
// Unbound TcxMultiEditorRow
with MultiEditorRow1.Properties.Editors.Add do
begin
  Caption := 'MPG City';
  DataBinding.ValueTypeClass := TcxIntegerValueType;
  EditPropertiesClass := TcxSpinEditProperties;
  Value := 16;
end;

// Data-aware TcxDBMultiEditorRow
with DBMultiEditorRow1.Properties.Editors.Add do
begin
  Caption := 'MPG City';
  DataBinding.FieldName := 'MPG_City';
  EditPropertiesClass := TcxSpinEditProperties;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unbound TcxMultiEditorRow
TcxEditorRowItemProperties *AItem = MultiEditorRow1->Properties->Editors->Add();
AItem->Caption = "MPG City";
AItem->DataBinding->ValueTypeClass = __classid(TcxIntegerValueType);
AItem->EditPropertiesClass = __classid(TcxSpinEditProperties);
AItem->Value = 16;

// Data-aware TcxDBMultiEditorRow
TcxDBEditorRowItemProperties *ADBItem = DBMultiEditorRow1->Properties->Editors->Add();
ADBItem->Caption = "MPG City";
ADBItem->DataBinding->FieldName = "MPG_City";
ADBItem->EditPropertiesClass = __classid(TcxSpinEditProperties);
```

***

Units: `cxDataStorage` (value types), `cxSpinEdit` (`TcxSpinEditProperties`), `cxDBVGrid` (DB rows).

Each item also has `Width`, `ImageIndex` (from the grid's `Images`), `HeaderAlignmentHorz`/`HeaderAlignmentVert`,
`Hint`, `Options.Editing`/`Options.Filtering`, `RepositoryItem`, and the row events (`OnGetDisplayText`,
`OnValidateDrawValue`, ...). Row-level: `Properties.SeparatorKind` (`skVertLine` default; `skString` draws `Properties.SeparatorString`,
for example `'and'`, between the cells), `SeparatorAlignmentVert`, `Fixed`. In the `.dfm` (verified):

```dfm
    object rowMPG: TcxDBMultiEditorRow
      Properties.Editors = <
        item
          Caption = 'City'
          HeaderAlignmentHorz = taCenter
          DataBinding.FieldName = 'MPG City'
          Options.Editing = False
        end
        item
          Caption = 'Highway'
          HeaderAlignmentHorz = taCenter
          DataBinding.FieldName = 'MPG Highway'
        end>
      Properties.SeparatorKind = skString
      Properties.SeparatorString = 'and'
      ID = 8
      ParentID = 4
      Index = 5
      Version = 1
    end
```

## Rearrange the Tree

`Add` creates top-level rows, `AddChild(AParent, ARowClass)` creates children; order follows call order.
In the `.dfm`: each row's `ID`/`ParentID`/`Index` lines ([design-time-dfm.md](design-time-dfm.md)).
Runtime: users can drag rows while the Customization Form is open ([customization-and-persistence.md](customization-and-persistence.md)).

# [Delphi](#tab/tabid-delphi)
```delphi
rowID.Index := 0;                          // first position within its level
rowHP.Parent := rowPerformance;            // move under a category...
rowHP.Index := 0;                          // ...as its first child
rowHP.Parent := nil;                       // back to the end of the top level
```

# [C++](#tab/tabid-cpp)
```cpp
rowID->Index = 0;                          // first position within its level
rowHP->Parent = rowPerformance;            // move under a category...
rowHP->Index = 0;                          // ...as its first child
rowHP->Parent = NULL;                      // back to the end of the top level
```

***

## Access, Scroll, Focus, Expand

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ARow: TcxCustomRow;
  I: Integer;
begin
  ARow := cxDBVerticalGrid1.RowByName('rowLiter');     // first match; also RowByCaption('Liter')
  cxDBVerticalGrid1.Rows[rowLiter.AbsoluteIndex].Visible := False;
  for I := 0 to cxDBVerticalGrid1.Rows.Count - 1 do    // collapse every category with its sub-tree
    if cxDBVerticalGrid1.Rows[I] is TcxCategoryRow then
      cxDBVerticalGrid1.Rows[I].Collapse(True);

  rowPrice.MakeVisible;                                 // expand parents + scroll into view
  cxDBVerticalGrid1.TopVisibleRowIndex := rowPrice.AbsoluteIndex; // scroll only
  cxDBVerticalGrid1.FocusedRow := rowPrice;             // requires rowPrice.Options.Focusing = True

  rowPerformance.Expanded := True;                      // this row only (= Expand(False))
  rowPerformance.Expand(True);                          // with all descendants
  cxDBVerticalGrid1.FullExpand;                         // or FullCollapse: every parent row
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomRow *ARow = cxDBVerticalGrid1->RowByName("rowLiter"); // first match; also RowByCaption("Liter")
cxDBVerticalGrid1->Rows->Items[rowLiter->AbsoluteIndex]->Visible = false;
for (int I = 0; I < cxDBVerticalGrid1->Rows->Count; I++)        // collapse every category with its sub-tree
  if (cxDBVerticalGrid1->Rows->Items[I]->InheritsFrom(__classid(TcxCategoryRow)))
    cxDBVerticalGrid1->Rows->Items[I]->Collapse(true);

rowPrice->MakeVisible();                                         // expand parents + scroll into view
cxDBVerticalGrid1->TopVisibleRowIndex = rowPrice->AbsoluteIndex; // scroll only
cxDBVerticalGrid1->FocusedRow = rowPrice;                        // requires rowPrice->Options->Focusing

rowPerformance->Expanded = true;                                 // this row only (= Expand(false))
rowPerformance->Expand(true);                                    // with all descendants
cxDBVerticalGrid1->FullExpand();                                 // or FullCollapse(): every parent row
```

***

`NextRow`/`PrevRow`/`FirstRow`/`LastRow` include hidden rows; `NextVisibleRow`/`PrevVisibleRow`/
`FirstVisibleRow`/`LastVisibleRow` skip rows hidden in the Customization Form.

## `TcxRowOptions` (`Row.Options`, all default `True`)

`Focusing` (row can be focused/edited), `Moving` (user can drag it), `CanMovedToCustomizationForm`,
`ShowInCustomizationForm`, `ShowExpandButton`, `CanResized`, `TabStop`.
