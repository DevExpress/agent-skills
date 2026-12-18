# Design Time: Writing the `.dfm` — DevExpress ExpressDataController (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## Data Controller Settings in a `.dfm`

A data controller has no `object` block of its own. Its settings are `DataController.*` lines inside the owning
View or control block, for example `TcxGridDBTableView`. Only the controller's **published** members can appear
there. Data mode switches (`CustomDataSource`), record data, and filter conditions are set in code.

### Minimal Form (verified)

A bound grid View on a `TdxMemData` with fields defined in the `.dfm`. The `.dfm` sets the key field, footer
and group summaries, and the footer. Code loads records and adds a filter condition.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 300
  ClientWidth = 500
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object cxGrid1: TcxGrid
    Left = 0
    Top = 0
    Width = 500
    Height = 300
    Align = alClient
    TabOrder = 0
    object tvOrders: TcxGridDBTableView
      Navigator.Buttons.CustomButtons = <>
      DataController.DataSource = DataSource1
      DataController.KeyFieldNames = 'ID'
      DataController.Summary.DefaultGroupSummaryItems = <
        item
          Kind = skCount
          Position = spFooter
          Column = tvOrdersProduct
        end>
      DataController.Summary.FooterSummaryItems = <
        item
          Kind = skCount
          Column = tvOrdersProduct
        end
        item
          Format = '0'
          Kind = skSum
          Column = tvOrdersQty
        end
        item
          Format = ',0.00'
          Kind = skSum
          FieldName = 'Price'
          Column = tvOrdersPrice
        end>
      DataController.Summary.SummaryGroups = <>
      OptionsView.ColumnAutoWidth = True
      OptionsView.Footer = True
      object tvOrdersProduct: TcxGridDBColumn
        DataBinding.FieldName = 'Product'
      end
      object tvOrdersQty: TcxGridDBColumn
        DataBinding.FieldName = 'Qty'
      end
      object tvOrdersPrice: TcxGridDBColumn
        DataBinding.FieldName = 'Price'
      end
    end
    object cxGrid1Level1: TcxGridLevel
      GridView = tvOrders
    end
  end
  object dxMemData1: TdxMemData
    Active = True
    Indexes = <>
    SortOptions = []
    Left = 40
    Top = 200
    object dxMemData1ID: TIntegerField
      FieldName = 'ID'
    end
    object dxMemData1Product: TStringField
      FieldName = 'Product'
      Size = 50
    end
    object dxMemData1Qty: TIntegerField
      FieldName = 'Qty'
    end
    object dxMemData1Price: TCurrencyField
      FieldName = 'Price'
    end
  end
  object DataSource1: TDataSource
    DataSet = dxMemData1
    Left = 120
    Top = 200
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses // the IDE may add more DevExpress units on save; that is harmless
  System.Classes, Vcl.Controls, Vcl.Forms, Data.DB, cxFilter, cxGridCustomTableView,
  cxGridTableView, cxGridDBTableView, cxGridLevel, cxGrid, dxmdaset;

type
  TForm1 = class(TForm)
    cxGrid1: TcxGrid;
    tvOrders: TcxGridDBTableView;
    tvOrdersProduct: TcxGridDBColumn;
    tvOrdersQty: TcxGridDBColumn;
    tvOrdersPrice: TcxGridDBColumn;
    cxGrid1Level1: TcxGridLevel;
    dxMemData1: TdxMemData;
    dxMemData1ID: TIntegerField;
    dxMemData1Product: TStringField;
    dxMemData1Qty: TIntegerField;
    dxMemData1Price: TCurrencyField;
    DataSource1: TDataSource;
    procedure FormCreate(Sender: TObject);
  end;

// implementation
procedure TForm1.FormCreate(Sender: TObject);

  procedure AddOrder(AID: Integer; const AProduct: string; AQty: Integer; APrice: Currency);
  begin
    dxMemData1.Append;
    dxMemData1ID.Value := AID;
    dxMemData1Product.Value := AProduct;
    dxMemData1Qty.Value := AQty;
    dxMemData1Price.Value := APrice;
    dxMemData1.Post;
  end;

begin
  // Records are run-time data; the .dfm holds only the fields
  AddOrder(1, 'Dive kayak', 2, 3999.95);
  AddOrder(2, 'Regulator System', 5, 250.00);
  AddOrder(3, 'Depth Gauge', 3, 206.00);
  // Filter conditions are code-only (binary Filter.Criteria in an IDE-written .dfm)
  tvOrders.DataController.Filter.AddItem(nil, tvOrdersQty, foGreater, 2, '2');
  tvOrders.DataController.Filter.Active := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <Data.DB.hpp>
#include "cxFilter.hpp"
#include "cxGridCustomTableView.hpp"
#include "cxGridTableView.hpp"
#include "cxGridDBTableView.hpp"
#include "cxGridLevel.hpp"
#include "cxGrid.hpp"
#include "dxmdaset.hpp"

class TForm1 : public TForm
{
__published:
  TcxGrid *cxGrid1;
  TcxGridDBTableView *tvOrders;
  TcxGridDBColumn *tvOrdersProduct;
  TcxGridDBColumn *tvOrdersQty;
  TcxGridDBColumn *tvOrdersPrice;
  TcxGridLevel *cxGrid1Level1;
  TdxMemData *dxMemData1;
  TIntegerField *dxMemData1ID;
  TStringField *dxMemData1Product;
  TIntegerField *dxMemData1Qty;
  TCurrencyField *dxMemData1Price;
  TDataSource *DataSource1;
  void __fastcall FormCreate(TObject *Sender);
private:
  void AddOrder(int AID, const String AProduct, int AQty, Currency APrice);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma link "cxFilter"
#pragma link "cxGridCustomTableView"
#pragma link "cxGridTableView"
#pragma link "cxGridDBTableView"
#pragma link "cxGridLevel"
#pragma link "cxGrid"
#pragma link "dxmdaset"
#pragma resource "*.dfm"

void TForm1::AddOrder(int AID, const String AProduct, int AQty, Currency APrice)
{
  dxMemData1->Append();
  dxMemData1ID->Value = AID;
  dxMemData1Product->Value = AProduct;
  dxMemData1Qty->Value = AQty;
  dxMemData1Price->Value = APrice;
  dxMemData1->Post();
}

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  AddOrder(1, "Dive kayak", 2, 3999.95);
  AddOrder(2, "Regulator System", 5, 250.00);
  AddOrder(3, "Depth Gauge", 3, 206.00);
  tvOrders->DataController->Filter->AddItem(NULL, tvOrdersQty, foGreater, 2, "2");
  tvOrders->DataController->Filter->Active = true;
}
```

***

### Data Controller DFM Rules

1. **Placement.** Write `DataController.<Prop> = …` lines in the owning block, before its child `object`
   blocks, for example `DataController.Summary.FooterSummaryItems = < … >`. The prefix depends on the owner:
   - Grid DB Views: `DataController.DataSource`, `KeyFieldNames`, `MasterKeyFieldNames`,
     `DetailKeyFieldNames`, `DataModeController.GridMode`, and `Options`.
   - `TcxDBTreeList`: `DataController.DataSource`, `KeyField`, and `ParentField`. These are not
     `KeyFieldNames`, and tree list summaries are set on columns.
   - `TcxDBPivotGrid`: no `DataController.*` lines. Its `DataController` is public, not published, so write
     `DataSource = …` on the pivot grid itself.
2. **Bound mode.** `DataController.DataSource` must name a **`TDataSource`**. If it names the dataset, form load
   fails with an access violation. Put the dataset and its persistent fields under the root, as shown above.
   `KeyFieldNames` lists **dataset field names** separated by `;`. They are not column names, and the key
   field needs no column.
3. **Summary items** are collection items: `< item … end>`.
   - Properties go in the IDE's order: `Format`, `Kind`, `Position`, `FieldName`, `Column`.
   - `Column` links the item to a column and picks the footer cell. In a `.dfm` it replaces code's `ItemLink`.
   - `FieldName` (DB views only) is optional. With `FieldName` alone, the value is calculated but appears in
     no footer cell.
   - `Kind` is one of `skNone`, `skSum`, `skCount`, `skAverage`, `skMin`, or `skMax`.
   - `Position = spGroup | spFooter` takes effect only in `DefaultGroupSummaryItems`.
4. **The footer is a View option.** Write `OptionsView.Footer = True` on the View, not under `DataController`.
   Without it, the footer row and its summaries are hidden.
5. **Filters are code-only.** The IDE saves a design-time filter as binary
   `DataController.Filter.Criteria = { … }`. Never hand-write it, and do not use text such as `'Qty > 2'` or
   `Filter.FilterText`, because both fail. Build conditions in code instead ([filtering.md](filtering.md)).
   These filter lines are safe in text: `Filter.Active`, `Filter.Options = [fcoCaseInsensitive]`,
   `Filter.PercentWildcard = '*'`, and `Filter.UnderscoreWildcard = '?'`.
6. **Events** use the nested path, for example
   `DataController.OnGroupingChanged = tvOrdersDataControllerGroupingChanged`. The same pattern applies to
   `DataController.Summary.OnAfterSummary`, `DataController.Filter.OnGetValueList`, and
   `DataController.DataModeController.OnDetailFirst`. Each handler needs a published method with the exact
   signature.
7. **Design time vs. code, by data mode:**

| Mode | In the `.dfm` | Code only |
|---|---|---|
| Unbound (`TcxGridTableView`) | Columns (`DataBinding.ValueType`), summaries | `RecordCount`, `Values[R, I]` |
| Provider | Same as unbound | `CustomDataSource` (not published) |
| Bound (`TcxGridDB*View`) | `DataSource`, key fields, `DataModeController.*`, summaries | Records, filter conditions |
| Server (`TcxGridServerModeTableView`) | `DataController.DataSource` (published) | Opening the source (`Active`) |

### Data Controller Load Errors

Error texts are prefixed with `Error reading tvOrders.DataController.`.

| Error / symptom | Cause | Fix |
|---|---|---|
| `…CustomDataSource: Property CustomDataSource does not exist` | Provider mode set in the `.dfm` | Assign it in code |
| `…RecordCount: Property RecordCount does not exist` | Unbound data set in the `.dfm` | Set `RecordCount`/`Values` in code |
| `…Summary.FooterSummaryItems: Error reading TcxGridDBTableSummaryItem.ItemLink: Property ItemLink does not exist` | Code name `ItemLink` used | Use `Column = <column>` |
| `…FooterSummaryItems: Error reading TcxGridDBTableSummaryItem.Kind: Invalid property value` | Wrong kind (`skAvg`) | Use `skAverage` and the other kinds in rule 3 |
| `…Filter.Criteria: Invalid property value` | Criteria written as text | Remove the line; filter in code |
| `…Filter.FilterText: Property FilterText does not exist` | `FilterText` is not published | Filter in code |
| `Access violation at address … in module 'Project1.exe'` at startup | `DataController.DataSource` names the dataset | Name the `TDataSource` |
| `Key Field not found.` at startup | `KeyFieldNames` names a field the dataset lacks | Use dataset field names |
| Loads, but one footer summary is missing | `Column` names a column that does not exist; the item is silently dropped | Fix the column name |
| Loads, but a footer cell is empty while `FooterSummaryValues[I]` has a value | Item has `FieldName` and no `Column` | Add `Column = <column>` |
