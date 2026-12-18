# Visual & Data Editors — DevExpress ExpressEditors (VCL)

Reference for ExpressEditors sparklines and barcodes. `TcxImage`/`TcxDBImage` (zoom, centering, scrolling, BLOB
binding) → [image-editor.md](image-editor.md).

## When You Need This

- `TdxSparklineEdit`, `TdxLookupSparklineEdit`, `TdxBarCode` (QR code)

## TdxSparklineEdit (unit `dxSparkline`)

An unbound editor that draws a lightweight chart (sparkline). Data is supplied through
`Properties.DataController` / `Properties.Series`.

| Member | On | Description |
|---|---|---|
| `Properties.Series` | `TdxSparklineProperties` | Sparkline series definition |
| `Properties.DataController` | `TdxSparklineProperties` | Data controller feeding the sparkline |
| `Properties.Categories` | `TdxSparklineProperties` | Category axis values |
| `Properties.Antialiasing` | `TdxSparklineProperties` | Smooth rendering |

Series (`TdxSparklineSeries`, `Properties.Series.Add`):

| Member | Description |
|---|---|
| `SeriesType` | `stLine` (default), `stPoint`, `stArea`, `stBar` (`TdxSparklineSeriesType`) |
| `Color`, `LineWidth` (default 1), `AreaOpacity` (default 127), `Visible` | Look |
| `MarkerColor` / `MarkerSize` (default 3) | Point markers; `clNone` (default) hides them |
| `StartPointColor`, `EndPointColor`, `MinPointColor`, `MaxPointColor`, `NegativePointColor` | Highlight special points; `clNone` = off |
| `DataIndex` (public) | Value column of this series in `Properties.DataController` |
| `DataBinding` | Field binding for grid/lookup use |

**Value (Y) range** — on the series collection, shared by all series (`TdxSparklineSeriesCollection`, both editors):
`Properties.Series.MinMaxRangeType` = `mmrtAuto` (default; from the data minimum to maximum), `mmrtZeroBasedAuto`
(axis starts at 0 — bars of positive values grow from zero), `mmrtCustom` (uses `Properties.Series.MinValue` /
`MaxValue`; assigning either one switches to `mmrtCustom`). `Properties.Categories` has the same three members for
the argument (X) range. `.dfm`: `Properties.Series.MinMaxRangeType = mmrtZeroBasedAuto` (before the
`Properties.Series = <...>` item list).

**Unbound data**: a standalone `TdxSparklineEdit` stores its points in `Properties.DataController`
(`TcxCustomDataController`, unit `cxCustomData`) — one record per point, one value column per series. Add the series
first (that creates the column), then set `RecordCount` and write `Values[ARecordIndex, Series.DataIndex]`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSparkline, cxCustomData;
var
  ASeries: TdxSparklineSeries;
  ADataController: TcxCustomDataController;
  I: Integer;
begin
  ASeries := dxSparklineEdit1.Properties.Series.Add;
  ASeries.SeriesType := stArea;
  ASeries.Color := clGreen;
  ASeries.MaxPointColor := clRed;
  ADataController := dxSparklineEdit1.Properties.DataController;
  ADataController.BeginUpdate;
  try
    ADataController.RecordCount := 20;
    for I := 0 to 19 do
      ADataController.Values[I, ASeries.DataIndex] := 80 - Sqr(I - 10);
  finally
    ADataController.EndUpdate;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxSparkline.hpp"
#include "cxCustomData.hpp"
#pragma link "dxSparkline"
TdxSparklineSeries *ASeries = dxSparklineEdit1->Properties->Series->Add();
ASeries->SeriesType = stArea;
ASeries->Color = clGreen;
ASeries->MaxPointColor = clRed;
TcxCustomDataController *ADataController = dxSparklineEdit1->Properties->DataController;
ADataController->BeginUpdate();
try
{
  ADataController->RecordCount = 20;
  for (int I = 0; I < 20; I++)
    ADataController->Values[I][ASeries->DataIndex] = 80 - (I - 10) * (I - 10);
}
__finally
{
  ADataController->EndUpdate();
}
```
***

In the `.dfm` the standalone editor is just `object dxSparklineEdit1: TdxSparklineEdit` with `Properties.Series = <>`
(or series items with `SeriesType`/`Color` lines); the data is always set in code.

---

## TdxLookupSparklineEdit (unit `dxDBSparkline`)

A lookup sparkline that retrieves data for records whose key field equals `EditValue` (or the bound
field value).

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | Key value used to look up sparkline data |
| `Properties.LookupDataSource` | `TdxLookupSparklineProperties` | Data source with the sparkline records |
| `Properties.LookupKeyFieldName` | `TdxLookupSparklineProperties` | Key field matched against `EditValue` |
| `Properties.Series` | `TdxLookupSparklineProperties` (`TdxLookupSparklineSeriesCollection`) | Series; each item's `DataBinding.FieldName` names the value field in `LookupDataSource` (plus the series look members above) |
| `Properties.Categories.DataBinding.FieldName` / `.ValueType` | `TdxLookupSparklineProperties` | Argument (X) field and its value type name (`'DateTime'`, `'Integer'`, `'Float'`, ...) |

Typical use is a grid column (`PropertiesClassName = 'TdxLookupSparklineProperties'` on the column — Data Grid
side). The same `Properties.*` lines go on a standalone `TdxLookupSparklineEdit` (verified):

```dfm
object dxLookupSparklineEdit1: TdxLookupSparklineEdit
  Left = 16
  Top = 16
  Properties.Categories.DataBinding.ValueType = 'DateTime'
  Properties.Categories.DataBinding.FieldName = 'PurchaseDate'
  Properties.Series.MinMaxRangeType = mmrtZeroBasedAuto
  Properties.Series = <
    item
      DataBinding.FieldName = 'PaymentAmount'
      SeriesType = stArea
    end>
  Properties.LookupDataSource = dsOrderDetails
  Properties.LookupKeyFieldName = 'ProductID'
  TabOrder = 0
  Height = 40
  Width = 250
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxDBSparkline;
FLookupSpark := TdxLookupSparklineEdit.Create(Self);
FLookupSpark.Parent := Self;
FLookupSpark.Properties.LookupDataSource := DataSource1;  // records that hold the series data
FLookupSpark.Properties.LookupKeyFieldName := 'CategoryID';
FLookupSpark.EditValue := 1;                              // pick the record whose key = 1
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxDBSparkline.hpp"
#pragma link "dxDBSparkline"
FLookupSpark = new TdxLookupSparklineEdit(this);
FLookupSpark->Parent = this;
FLookupSpark->Properties->LookupDataSource = DataSource1;  // records that hold the series data
FLookupSpark->Properties->LookupKeyFieldName = "CategoryID";
FLookupSpark->EditValue = 1;                               // pick the record whose key = 1
```
***

---

## TdxBarCode (unit `dxBarCode`)

Generates a barcode from `Text` using a symbology. Symbology classes live in `dxBarCodeUtils`.

| Member | On | Description |
|---|---|---|
| `Text` | editor (from `TdxCustomBarCode`) | Source text to encode |
| `Properties.BarCodeSymbologyClass` | `TdxCustomBarCodeProperties` | Symbology class (from `dxBarCodeUtils`) |
| `Properties.BarCodeSymbologyClassName` | `TdxCustomBarCodeProperties` | Symbology by class name (string) |
| `Properties.ShowText` | `TdxBarCodeProperties` | Show the encoded text under the barcode |
| `Properties.ModuleWidth` | `TdxBarCodeProperties` | Bar module width |
| `Properties.Symbology` | `TdxCustomBarCodeProperties` | Settings object of the active symbology |
| `Properties.FitMode` | `TdxBarCodeFitMode` | `ifmNormal` (default), `ifmStretch`, `ifmProportionalStretch`, `ifmFit` |
| `Properties.RotationAngle` | `TcxRotationAngle` (unit `cxCustomCanvas`) | `ra0` (default), `raPlus90`, `raMinus90`, `ra180` |
| `Style.Font` | editor | Font of the text under the bars (`ShowText`) |

Symbology-specific settings (cast `Properties.Symbology` to the class from `dxBarCodeUtils`; set them after
choosing the symbology, inside `Properties.BeginUpdate`/`EndUpdate` when changing several):

| Class | Members |
|---|---|
| `TdxBarCodeQRCodeSymbology` | `CompactionMode` (`qrmNumeric`, `qrmAlphaNumeric`, `qrmByte` default), `ErrorCorrectionLevel` (`eclL`, `eclM` default, `eclQ`, `eclH`), `Version` (0 = auto, 1..40) |
| `TdxBarCode128Symbology` | `CharacterSet` (`csAuto`, `csA`, `csB`, `csC`) |
| `TdxBarCode39Symbology`, `TdxBarCode39ExtendedSymbology`, `TdxBarCodeInterleaved2Of5Symbology` | `Checksum` (default `True`), `WideNarrowRatio` (`Single`, 2..3) |

Verified `.dfm`:

```dfm
object dxBarCode1: TdxBarCode
  Left = 16
  Top = 16
  Properties.BarCodeSymbologyClassName = 'TdxBarCodeQRCodeSymbology'
  Properties.ModuleWidth = 5
  Properties.ShowText = False
  Properties.Symbology.ErrorCorrectionLevel = eclH
  Text = 'https://www.devexpress.com/'
  Height = 150
  Width = 150
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBarCode, dxBarCodeUtils;
dxBarCode1.Properties.BarCodeSymbologyClass := TdxBarCodeQRCodeSymbology;
TdxBarCodeQRCodeSymbology(dxBarCode1.Properties.Symbology).ErrorCorrectionLevel := eclH;
dxBarCode1.Properties.FitMode := ifmProportionalStretch;
```
# [C++](#tab/tabid-cpp)
```cpp
dxBarCode1->Properties->BarCodeSymbologyClass = __classid(TdxBarCodeQRCodeSymbology);
static_cast<TdxBarCodeQRCodeSymbology*>(dxBarCode1->Properties->Symbology)->ErrorCorrectionLevel = eclH;
dxBarCode1->Properties->FitMode = ifmProportionalStretch;
```
***

Symbology classes (unit `dxBarCodeUtils`): `TdxBarCodeQRCodeSymbology`, `TdxBarCode128Symbology`,
`TdxBarCode39Symbology`/`...Extended...`, `TdxBarCode93Symbology`/`...Extended...`, `TdxBarCodeEAN13Symbology`,
`TdxBarCodeEAN8Symbology`, `TdxBarCodeUPCASymbology`, `TdxBarCodeUPCESymbology`, `TdxBarCode11Symbology`,
`TdxBarCodeInterleaved2Of5Symbology`, `TdxBarCodeITFTypeSymbology`, `TdxBarCodeMSISymbology`.

Set the symbology by class:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBarCode,
  dxBarCodeUtils;  // Symbology classes are declared in this unit
//...
  dxBarCode1.Properties.BarCodeSymbologyClass := TdxBarCode93ExtendedSymbology;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxBarCode.hpp"
#include "dxBarCodeUtils.hpp"  // Symbology classes are declared in this unit
//...
  dxBarCode1->Properties->BarCodeSymbologyClass = __classid(TdxBarCode93ExtendedSymbology);
```
***

Or by class name:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBarCode;
//...
  dxBarCode1.Properties.BarCodeSymbologyClassName := 'TdxBarCode93ExtendedSymbology';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxBarCode.hpp"
//...
  dxBarCode1->Properties->BarCodeSymbologyClassName = "TdxBarCode93ExtendedSymbology";
```
***

Minimal create + encode:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBarCode;
FBarcode := TdxBarCode.Create(Self);
FBarcode.Parent := Self;
FBarcode.Text := '1234567890';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxBarCode.hpp"
#pragma link "dxBarCode"
FBarcode = new TdxBarCode(this);
FBarcode->Parent = this;
FBarcode->Text = "1234567890";
```
***

---

## Troubleshooting

- **Barcode empty**: set `Text` and a valid symbology (`Properties.BarCodeSymbologyClass` or `...ClassName`).
- **Sparkline blank**: configure `Properties.Series` and a `Properties.DataController`/`LookupDataSource`.
