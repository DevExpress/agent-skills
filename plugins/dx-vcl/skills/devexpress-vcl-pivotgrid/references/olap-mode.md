# OLAP Mode — DevExpress ExpressPivotGrid (VCL)

An unbound `TcxPivotGrid` can display multidimensional data from Microsoft Analysis Services
cubes (local cube files or SQL Server). Each field represents a cube measure, dimension, named set, or KPI.

## When You Need This

- Analysis Services cube or `.cub` file, providers, connection string and dialog, cube fields, OLAP limitations

## Key Classes and Units

| Class/Member | Unit | Purpose |
|---|---|---|
| `TcxPivotGridOLAPDataSource` | `cxPivotGridOLAPDataSource` | `ProviderClass` / `Provider` / `ProviderClassName`, `Cube`, `Active`; assign to the grid's `OLAPDataSource` |
| `ConnectionString` | `cxPivotGridOLAPOLEDBProvider` / `cxPivotGridOLAPADOMDProvider` | Connection string, published on `TcxPivotGridOLAPOLEDBProvider`/`TcxPivotGridOLAPADOMDProvider` (protected on the base `TcxCustomPivotGridOLAPProvider`) — cast `OLAPDataSource.Provider` to the concrete class. The data source's own `ConnectionString` is deprecated |
| `TcxPivotGridOLAPADOMDProvider` | `cxPivotGridOLAPADOMDProvider` | ADO MD provider class (MDAC) |
| `TcxPivotGridOLAPOLEDBProvider` | `cxPivotGridOLAPOLEDBProvider` | OLE DB provider class |
| `RetrieveFields(APivotGrid)` | `cxCustomPivotGrid` (`TcxPivotGridCustomOLAPDataSource`) | Creates fields and field groups for all cube elements |
| `TcxPivotGridOLAPField` | `cxCustomPivotGrid` | `FieldType` (`oftDimension`, `oftMeasure`, `oftKPI`, `oftSet`), `SortMode` (`osmValue`, `osmDisplayText`, `osmKey`, `osmID`, `osmNone`) |
| `TcxPivotGridField.UniqueName` | `cxCustomPivotGrid` | Cube element the field is bound to (OLAP mode only) |

## Connect and retrieve fields

In the `.dfm`: a `TcxPivotGrid` block with `OLAPDataSource = <data source name>` and a
`TcxPivotGridOLAPDataSource` block (`ProviderClassName`, `Provider.ConnectionString`, `Cube`) —
[design-time-dfm.md](design-time-dfm.md) rule 7. Saving `Active = True` in the `.dfm` makes the form fail to
load ("Provider cannot be found…") on any machine without the provider or server — for a shipped form, leave it `False` in the `.dfm` and set `Active := True` in code. In code:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxCustomPivotGrid, cxPivotGrid, cxPivotGridOLAPDataSource, cxPivotGridOLAPOLEDBProvider;

procedure TMyForm.FormCreate(Sender: TObject);
begin
  PivotGridOLAPDataSource1.ProviderClass := TcxPivotGridOLAPOLEDBProvider;
  (PivotGridOLAPDataSource1.Provider as TcxPivotGridOLAPOLEDBProvider).ConnectionString := '<OLAP connection string>';
  PivotGridOLAPDataSource1.Cube := 'Adventure Works';
  PivotGridOLAPDataSource1.Active := True;
  PivotGrid1.OLAPDataSource := PivotGridOLAPDataSource1;
  PivotGridOLAPDataSource1.RetrieveFields(PivotGrid1);
  // Then set Area/Visible on the fields to show (or let users drag them from the customization form)
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomPivotGrid.hpp"
#include "cxPivotGrid.hpp"
#include "cxPivotGridOLAPDataSource.hpp"
#include "cxPivotGridOLAPOLEDBProvider.hpp"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  PivotGridOLAPDataSource1->ProviderClass = __classid(TcxPivotGridOLAPOLEDBProvider);
  static_cast<TcxPivotGridOLAPOLEDBProvider*>(PivotGridOLAPDataSource1->Provider)->ConnectionString = "<OLAP connection string>";
  PivotGridOLAPDataSource1->Cube = "Adventure Works";
  PivotGridOLAPDataSource1->Active = true;
  PivotGrid1->OLAPDataSource = PivotGridOLAPDataSource1;
  PivotGridOLAPDataSource1->RetrieveFields(PivotGrid1);
}
```

***

- **Local cube file** (`.cub`): connection string `'Provider=MSOLAP;Persist Security Info=False;Data Source=' + ACubeFilePath`; `Cube` can stay empty for a single-cube file.
- **Reconnect / switch cube**: inside `PivotGrid.BeginUpdate`/`EndUpdate` call `PivotGrid.DeleteAllFields`, then
  `RetrieveFields` again (it adds fields; it does not remove old ones). Then place the fields: `GetFieldByName(<caption>)`
  (`nil` if the cube lacks it) → `Area`, `Visible := True`; finish with `PivotGrid.ApplyBestFit`.
- **Switch provider at run time**: `OLAPDataSource.ProviderClass := TcxPivotGridOLAPADOMDProvider` (or
  `TcxPivotGridOLAPOLEDBProvider`) — this deactivates the data source; set the connection string and `Active := True` again.
- **End-user connection dialog**: `cxPivotGridOLAPCreateConnectionString(var ACube: string; AProviderClass:
  TcxCustomPivotGridOLAPProviderClass; ALookAndFeel: TcxLookAndFeel = nil): string` (unit
  `cxPivotGridOLAPConnectionDesigner`) shows the connection dialog at run time (server or cube file + cube) and
  returns the connection string (`''` if canceled) and the chosen cube in `ACube`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxPivotGridOLAPConnectionDesigner;

procedure TMyForm.btnConnectClick(Sender: TObject);
var
  AConnection, ACube: string;
begin
  AConnection := cxPivotGridOLAPCreateConnectionString(ACube, OLAPDataSource1.ProviderClass, PivotGrid1.LookAndFeel);
  if AConnection = '' then Exit;
  PivotGrid1.BeginUpdate;
  try
    OLAPDataSource1.Active := False;
    (OLAPDataSource1.Provider as TcxPivotGridOLAPADOMDProvider).ConnectionString := AConnection; // match ProviderClass
    OLAPDataSource1.Cube := ACube;
    OLAPDataSource1.Active := True;
    PivotGrid1.DeleteAllFields;
    OLAPDataSource1.RetrieveFields(PivotGrid1);
  finally
    PivotGrid1.EndUpdate;
  end;
  PivotGrid1.Customization.Visible := True; // let the user pick fields
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxPivotGridOLAPConnectionDesigner.hpp"
#pragma link "cxPivotGridOLAPConnectionDesigner"

void __fastcall TMyForm::btnConnectClick(TObject *Sender)
{
  String ACube;
  String AConnection = cxPivotGridOLAPCreateConnectionString(ACube, OLAPDataSource1->ProviderClass, PivotGrid1->LookAndFeel);
  if (AConnection.IsEmpty()) return;
  PivotGrid1->BeginUpdate();
  try {
    OLAPDataSource1->Active = false;
    static_cast<TcxPivotGridOLAPADOMDProvider*>(OLAPDataSource1->Provider)->ConnectionString = AConnection;
    OLAPDataSource1->Cube = ACube;
    OLAPDataSource1->Active = true;
    PivotGrid1->DeleteAllFields();
    OLAPDataSource1->RetrieveFields(PivotGrid1);
  }
  __finally {
    PivotGrid1->EndUpdate();
  }
  PivotGrid1->Customization->Visible = true;
}
```

***

Drill-down (`CreateDrillDownDataSource`) works in OLAP mode (see the ADO MD note under limitations) — build the drill-down
columns from the data source's own fields: [drilldown-and-datasets.md](drilldown-and-datasets.md). Custom totals
(`TotalsVisibility := tvCustom` + `CustomTotals.Add`) are supported on OLAP dimension fields.

**Manual binding**: create a field and set its `UniqueName` to the cube element's unique name. Create
fields for hierarchy levels in hierarchy order (most summarized first) and put them in a field group.

## Requirements

| Provider | Server side | Client side |
|---|---|---|
| ADO MD | No specific requirement for supported Analysis Services installations | 10.0 (MSOLAP) OLE DB Provider |
| OLE DB | Analysis Services 2005: SQL Server 2005 SP1+ (SP3 recommended); 2000: SP4 | Analysis Services 8.0, 9.0, or 10.0 (MSOLAP) OLE DB Provider |

Client providers ship in Microsoft's "Feature Pack for SQL Server".

## OLAP Mode Limitations

Not supported: custom summaries, custom sorting (`OnCompare`) and sort by summary (use a dimension's
`SortMode`), summary variation, grouping values (`GroupInterval`), prefiltering, Top N values
(`TopValueCount`). The documentation lists KPIs, `TcxPivotGridDrillDownDataSet`, and
`TcxPivotGridCrossCell.CreateDrillDownDataSource` as unsupported by the ADO MD provider; the installed 2026.1
provider source implements drill-down and KPI retrieval, and the product's OLAP Drill Down demo uses ADO MD — still
test drill-down at run time against the target server when using ADO MD.

Field rules:

- Measures/KPIs go only to the data area; dimensions/named sets never go to the data area.
- A field with an empty or wrong `UniqueName` is not displayed; two fields bound to the same cube element are not supported.
- `DisplayFormat` has no effect (values come formatted from the cube); assign an editor to the field's `Properties` and format via its options instead.
