# Fields & Layout — DevExpress ExpressPivotGrid (VCL)

A field is a subset of source data shown as a field header in one of four areas. The area defines its role:

| Area (`Area`) | Role |
|---|---|
| `faColumn` | Values listed along the top edge (column headers) |
| `faRow` | Values listed down the left edge (row headers); several row/column fields form a hierarchy |
| `faData` | Values summarized in data cells (`SummaryType`) |
| `faFilter` | End-users filter the whole report via the field's filter dropdown; also a parking area |

## When You Need This

- Create and place fields (`Area`, `AreaIndex`, `AllowedAreas`), layouts, binding, calculated unbound fields, field groups

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxPivotGridField` | `cxCustomPivotGrid` | Base field (see SKILL.md field table) |
| `TcxDBPivotGridField` | `cxDBPivotGrid` | Data-aware field; `DataBinding` is `TcxDBPivotGridFieldDataBinding` (`FieldName`, `Field`, `DBField`, `FieldCaption`) |
| `TcxPivotGridFieldDataBinding` | `cxCustomPivotGrid` | `ValueType` (string name) / `ValueTypeClass` — auto-assigned for bound fields |
| `TcxPivotGridFieldGroup` / `TcxPivotGridFieldGroupCollection` | `cxCustomPivotGrid` | Field groups via the grid's `Groups` |
| `TcxPivotGridOptionsDataField` | `cxCustomPivotGrid` | Data field anchor: `Area` (`dfaNone` default \| `dfaColumn` \| `dfaRow`), `AreaIndex`, `Caption`, `Moving` |

## Create and place fields

- Bound: `DataSource` + `CreateAllFields` (one field per `DataSet.Fields` item, all in `faFilter`, visible when the dataset field is visible), then set `Area` — [Quick Start](../SKILL.md#quick-start-example). In the `.dfm`: one nested field block per field ([design-time-dfm.md](design-time-dfm.md)).
- Unbound: `CreateField` + `Caption`/`Area`/`DataBinding.ValueType`/`Visible := True` + `Values[]` — [examples/quickstart.pas](../examples/quickstart.pas).
- `CreateField` on a `TcxDBPivotGrid` returns a data-aware field; it is unbound until `DataBinding.FieldName` is set. Setting `FieldName := ''` turns a bound field into an unbound one.
- Several fields may bind to the same dataset field (for example, one `PurchaseDate` field grouped by year, another by month) — give them distinct captions.

## Add an unbound calculated field to a bound grid

Adds a flat 10% "Discount" field and a "Discount value" field computed from the bound `DBPivotGridPaymentAmount` field:

# [Delphi](#tab/tabid-delphi)
```delphi
var
  I: Integer;
  ADiscountField: TcxPivotGridField;
begin
  DBPivotGrid.BeginUpdate;
  try
    ADiscountField := DBPivotGrid.CreateField;
    with ADiscountField do
    begin
      Caption := 'Discount';
      DisplayFormat := '0.0%';
      SummaryType := stMin;
      Visible := True;
      Area := faData;
      DataBinding.ValueType := 'Float';
      for I := 0 to DBPivotGrid.DataController.RecordCount - 1 do
        Values[I] := 10;
    end;
    with DBPivotGrid.CreateField do
    begin
      Caption := 'Discount value';
      SummaryType := stSum;
      Visible := True;
      Area := faData;
      DataBinding.ValueType := 'Currency';
      for I := 0 to DBPivotGrid.DataController.RecordCount - 1 do
        Values[I] := DBPivotGridPaymentAmount.Values[I] * ADiscountField.Values[I] / 100;
    end;
  finally
    DBPivotGrid.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
DBPivotGrid->BeginUpdate();
try {
  TcxPivotGridField *ADiscountField = DBPivotGrid->CreateField();
  ADiscountField->Caption = "Discount";
  ADiscountField->DisplayFormat = "0.0%";
  ADiscountField->SummaryType = stMin;
  ADiscountField->Visible = true;
  ADiscountField->Area = faData;
  ADiscountField->DataBinding->ValueType = "Float";
  for (int I = 0; I < DBPivotGrid->DataController->RecordCount; I++)
    ADiscountField->Values[I] = 10;

  TcxPivotGridField *ADiscountValueField = DBPivotGrid->CreateField();
  ADiscountValueField->Caption = "Discount value";
  ADiscountValueField->SummaryType = stSum;
  ADiscountValueField->Visible = true;
  ADiscountValueField->Area = faData;
  ADiscountValueField->DataBinding->ValueType = "Currency";
  for (int I = 0; I < DBPivotGrid->DataController->RecordCount; I++)
    ADiscountValueField->Values[I] = DBPivotGridPaymentAmount->Values[I] *
      ADiscountField->Values[I] / 100;
}
__finally {
  DBPivotGrid->EndUpdate();
}
```

***

## Field groups

Grouped fields move together, stay in one area in a fixed order, and cannot be separated or hidden
individually by end-users. Position a group via its own `Area`/`AreaIndex` (or those of its first
field — changes to later fields are ignored). `GroupExpanded` collapses/expands a grouped field.

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AGroup: TcxPivotGridFieldGroup;
begin
  AGroup := PivotGrid1.Groups.Add;
  AGroup.Caption := 'Purchase Date';
  AGroup.Add(pgfYear);
  AGroup.Add(pgfMonth);
  AGroup.Area := faColumn;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxPivotGridFieldGroup *AGroup = PivotGrid1->Groups->Add();
AGroup->Caption = "Purchase Date";
AGroup->Add(pgfYear);
AGroup->Add(pgfMonth);
AGroup->Area = faColumn;
```

***

`Groups.Add.AddFields([pgfYear, pgfQuarter, pgfMonth])` adds several fields at once (C++: `AddFields(OPENARRAY(TcxPivotGridField*, (pgfYear, pgfQuarter, pgfMonth)))`); `Groups.Clear` dissolves all groups. Each group's `FullExpand` / `FullCollapse` expands/collapses all its levels; `Field.Group` (`nil` if ungrouped) and `Group.Index` identify a field's group (e.g. in `Styles.OnGetFieldHeaderStyle`).

**In the `.dfm`** a group is an item of the grid's `Groups` collection and each member field names it by
collection index in `GroupIndex` (default `-1` = no group); `GroupExpanded = False` collapses a level. All
member fields go to the same area with consecutive `AreaIndex` values (verified):

```dfm
    Groups = <
      item
        IsCaptionAssigned = True
        Caption = 'Order Date'
      end>
    object pgfYear: TcxPivotGridField
      Area = faColumn
      AreaIndex = 0
      IsCaptionAssigned = True
      Caption = 'Year'
      DataBinding.ValueType = 'DateTime'
      GroupIndex = 0
      GroupInterval = giDateYear
      Visible = True
    end
    object pgfQuarter: TcxPivotGridField
      Area = faColumn
      AreaIndex = 1
      IsCaptionAssigned = True
      Caption = 'Quarter'
      DataBinding.ValueType = 'DateTime'
      GroupIndex = 0
      GroupExpanded = False
      GroupInterval = giDateQuarter
      Visible = True
    end
```

## Layout options

| Property | Default | Description |
|---|---|---|
| `Area` / `AreaIndex` | `faFilter` / — | Area and order within it |
| `AllowedAreas` | all | Set of areas the field may be dragged to, e.g. `[faRow, faColumn]` (C++: `TcxPivotGridFieldAreas() << faRow << faColumn`) |
| `Visible` / `Hidden` | `False` / `False` | Show in area / hide from the customization form too |
| `OptionsView.ColumnFields` / `RowFields` / `DataFields` / `FilterFields` | `True` | Show/hide each header area |
| `OptionsDataField.Area` | `dfaNone` | Data field anchor (appears with 2+ data fields) in the column (`dfaColumn`) or row (`dfaRow`) header area; moves all data fields at once |
| `OnFieldPosChanged` (grid event) | — | Fires after a field changes position |
| `Width` / `MinWidth`, `ApplyBestFit` (field or grid) | `0` = auto | Column/row-header width; best-fit in code |
| `Field.ExpandAll` / `CollapseAll` | — | Expand/collapse every value of a row/column field |

**Switch report layouts in code**: inside `BeginUpdate`/`EndUpdate`, hide every field (`Visible := False`),
then for each field of the new layout set `Area`, `AreaIndex` (0, 1, … per area) and `Visible := True`.

## Troubleshooting

- **Field missing from the report**: `Visible` is `False`, or the field is still in `faFilter`.
- **`GetFieldByName` returns `nil`**: It matches `Caption`, not the component `Name`.
