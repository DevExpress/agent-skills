# Save/Restore Layout — DevExpress ExpressPivotGrid (VCL)

All types are in unit `cxCustomPivotGrid` unless noted. Customization form and end-user rights:
[customization-and-ui.md](customization-and-ui.md).

## When You Need This

- Save/restore the layout: what `StoreToIniFile` keeps, and how to add the data field header settings

## Save/restore layout

`StoreToIniFile`/`RestoreFromIniFile(AStorageName)` (also `...Registry`, `...Stream`) persist field
layout (areas, order), field filters, and prefilter criteria. A grid created in code must get a `Name`
(`PivotGrid.Name := 'SalesPivot';`, before creating fields — `CreateAllFields` then names fields
`SalesPivotRegion`, …); without it `RestoreFromIniFile` silently restores nothing. A field created in code
needs a `Name` too (`AField.Name := 'pgfCommission'`) — otherwise it is stored under a generated
`ClassName + Index` name.

What is stored (2026.1 source):

| Object | Stored properties |
|---|---|
| Each field | `SortOrder`, `GroupExpanded`, `Visible`, `Width`, `Area`, `AreaIndex`, `Filter` |
| The grid | Prefilter criteria and its `Active` state |

**Extend the stored layout.** View settings are outside it: `OptionsDataField` (`Area`, `AreaIndex`, and `Width` —
the width of the data field header column, e.g. the "Data" column when data field headers are in the row area) and
the `OptionsView`/`OptionsSelection` settings keep their current values on a restore. To make them part of the
layout — for example, to keep a data field header column the user resized — add them with the grid's
`OnGetStoredProperties`/`OnGetStoredPropertyValue`/`OnSetStoredPropertyValue` events (published on the grid, so they
can also be assigned in the `.dfm`; event types in unit `cxStorage`):

# [Delphi](#tab/tabid-delphi)
```delphi
// PivotGrid1.OnGetStoredProperties := PivotGridGetStoredProperties; (and the other two) - before Store/Restore
procedure TMyForm.PivotGridGetStoredProperties(Sender: TObject; AProperties: TStrings);
begin
  AProperties.Add('DataFieldArea');
  AProperties.Add('DataFieldAreaIndex');
  AProperties.Add('DataFieldWidth');
end;

procedure TMyForm.PivotGridGetStoredPropertyValue(Sender: TObject; const AName: string; var AValue: Variant);
var
  AOptions: TcxPivotGridOptionsDataField;
begin
  AOptions := TcxCustomPivotGrid(Sender).OptionsDataField;
  if AName = 'DataFieldArea' then
    AValue := Ord(AOptions.Area)
  else if AName = 'DataFieldAreaIndex' then
    AValue := AOptions.AreaIndex
  else if AName = 'DataFieldWidth' then
    AValue := AOptions.Width;
end;

procedure TMyForm.PivotGridSetStoredPropertyValue(Sender: TObject; const AName: string; const AValue: Variant);
var
  AOptions: TcxPivotGridOptionsDataField;
begin
  AOptions := TcxCustomPivotGrid(Sender).OptionsDataField;
  if AName = 'DataFieldArea' then
    AOptions.Area := TcxPivotGridDataFieldArea(Integer(AValue))
  else if AName = 'DataFieldAreaIndex' then
    AOptions.AreaIndex := AValue
  else if AName = 'DataFieldWidth' then
    AOptions.Width := AValue;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) - translated from the Delphi sample.
void __fastcall TMyForm::PivotGridGetStoredProperties(TObject *Sender, TStrings *AProperties)
{
  AProperties->Add("DataFieldArea");
  AProperties->Add("DataFieldAreaIndex");
  AProperties->Add("DataFieldWidth");
}

void __fastcall TMyForm::PivotGridGetStoredPropertyValue(TObject *Sender, const String AName, Variant &AValue)
{
  TcxPivotGridOptionsDataField *AOptions = static_cast<TcxCustomPivotGrid*>(Sender)->OptionsDataField;
  if (AName == "DataFieldArea")
    AValue = (int)AOptions->Area;
  else if (AName == "DataFieldAreaIndex")
    AValue = AOptions->AreaIndex;
  else if (AName == "DataFieldWidth")
    AValue = AOptions->Width;
}

void __fastcall TMyForm::PivotGridSetStoredPropertyValue(TObject *Sender, const String AName, const Variant &AValue)
{
  TcxPivotGridOptionsDataField *AOptions = static_cast<TcxCustomPivotGrid*>(Sender)->OptionsDataField;
  if (AName == "DataFieldArea")
    AOptions->Area = (TcxPivotGridDataFieldArea)(int)AValue;
  else if (AName == "DataFieldAreaIndex")
    AOptions->AreaIndex = AValue;
  else if (AName == "DataFieldWidth")
    AOptions->Width = AValue;
}
```

***

Layouts saved before the handlers were added do not contain these values — save again before testing a restore.
