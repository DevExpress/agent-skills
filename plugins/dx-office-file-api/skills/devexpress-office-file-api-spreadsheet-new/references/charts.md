# Charts and Chart Sheets

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a column, bar, line, pie, area, scatter, stock, radar, or surface chart bound to worksheet cells
- Build a combo chart (columns + line) or plot a series on a secondary axis
- Create Excel 2016 charts: waterfall, funnel, histogram, Pareto, box and whisker, treemap, sunburst, map
- Customize the title, legend, axes, data labels, trend lines, or individual data points
- Place a chart at a fixed position or anchor it to cells
- Put a chart on its own chart sheet, protect, hide, copy, or remove chart sheets
- Change the data range of an existing chart, copy or delete charts

## Concept

There are two chart classes in `DevExpress.Docs.Spreadsheet`: `Chart` (standard types, `ChartType` enum) and `ChartEx` (Excel 2016 types, `ChartExType` enum). You never set a chart type on the chart: the **series class** defines it (`BarSeries` = column/bar, `LineSeries` = line, `WaterfallSeries` = waterfall, ...). When you add a series, `Chart` creates the matching view in `Chart.Views` (for example, `BarChartView`) and the axes. Views hold settings shared by all series of one type (grouping, direction, data labels).

A chart is a drawing object: create it with `new Chart()`, set `ShapeAnchor`, and add it to `worksheet.Shapes` (or pass it to `new ChartSheet(name, chart)`). Series, views, axes, titles, fills, and other chart model types live in `DevExpress.Docs.Office` (shared with the Presentation API), so chart code needs `using DevExpress.Docs.Office;` next to `using DevExpress.Docs.Spreadsheet;` (plus `System.Drawing` for `Color`, `PointF`, `SizeF`, and `System.Linq` for `OfType<T>()`). These namespaces import together without chart-related conflicts: the only type name defined in both `DevExpress.Docs.Office` and `DevExpress.Docs.Spreadsheet` is `ScriptType` (a font setting); qualify it (`DevExpress.Docs.Spreadsheet.ScriptType`) if you use it, or you get error CS0104.

Legacy names that do **not** exist here: `worksheet.Charts`, `ChartCollection`, `ChartObject`, `worksheet.Charts.Add(ChartType.ColumnClustered, range)`, `chart.SelectData(...)`, `chart.Series.Add(range)`, `ChartType.ColumnClustered`/`BarStacked`/`Pie3D` style composite values, `chart.TopLeftCell`/`BottomRightCell`, `BeginUpdate`/`EndUpdate`.

## Create a Chart on a Worksheet

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

// Source data: A1:C5 (header row + 4 months)
string[] months = { "Jan", "Feb", "Mar", "Apr" };
double[] revenue = { 42000, 48500, 51200, 57800 };
double[] target = { 45000, 47000, 50000, 55000 };
worksheet.Cells["A1"].Value = "Month";
worksheet.Cells["B1"].Value = "Revenue";
worksheet.Cells["C1"].Value = "Target";
for (int i = 0; i < months.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = months[i];
    worksheet.Cells[i + 1, 1].Value = revenue[i];
    worksheet.Cells[i + 1, 2].Value = target[i];
}

// One series per data column; GetExpressionReference() yields "Sheet1!$B$2:$B$5"
Chart chart = new Chart();
chart.Series.Add(new BarSeries {
    TextReference = worksheet["B1"].GetExpressionReference(),   // series name from a cell
    Arguments = worksheet["A2:A5"].GetExpressionReference(),    // categories
    Values = worksheet["B2:B5"].GetExpressionReference()
});
chart.Series.Add(new BarSeries {
    Text = "Target",                                            // series name as a literal
    Arguments = worksheet["A2:A5"].GetExpressionReference(),
    Values = worksheet["C2:C5"].GetExpressionReference()
});

// View settings (created automatically when the first BarSeries was added)
BarChartView columns = chart.Views.OfType<BarChartView>().First();
columns.BarDirection = BarChartDirection.Column;   // default; Bar = horizontal bars
columns.BarGrouping = BarChartGrouping.Clustered;  // Stacked, PercentStacked, Standard
columns.DataLabels.ShowValue = true;
columns.DataLabels.LabelPosition = BarDataLabelPosition.OutsideEnd;

// Title, legend, value axis
chart.Title = new ChartTitle(new TextArea("Revenue vs. Target"));
chart.Legend = new Legend { Position = LegendPositionType.Bottom };
chart.ValueAxis.Title = new ChartTitleOptions("USD");
chart.ValueAxis.Scaling.Min = 0;
chart.ValueAxis.NumberFormat = new NumberFormatOptions { FormatCode = "#,##0", IsSourceLinked = false };
chart.Style = ChartStyle.Accent1;

// Top-left corner in E2 (row 1, col 4), bottom-right corner in L18 (row 17, col 11)
chart.ShapeAnchor = new TwoCellAnchor(1, 4, 17, 11);
worksheet.Shapes.Add(chart);

using (FileStream output = File.Create("Sales.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
using (FileStream pdf = File.Create("Sales.pdf"))
    workbook.ExportToPdf(pdf);   // charts are rendered in PDF output
```

Data binding options for `Arguments`, `Values`, and `TextReference`:

| Source | Example | Notes |
|---|---|---|
| `CellRange.GetExpressionReference()` | `worksheet["B2:B5"].GetExpressionReference()` | Recommended. Includes the sheet name (quoted if needed: `'My Data'!$A$1:$B$4`). |
| `new ChartDataExpressionReference(expr)` | `"Sheet1!$A$2:$A$5"`, `"Sales[Amount]"`, `"Sales[#All]"`, `"SalesRange"` | Sheet-qualified ranges, table structured references, defined names. |
| `new ChartDataReference(sheetIndex, from, to)` | `new ChartDataReference(1, "A1", "A4")` | Explicit zero-based sheet index. |
| `new ChartDataReference(from, to)` | `new ChartDataReference("A1", "A4")` | Always sheet index **0** - see Gotchas. |
| `new ChartStringData(strings)` / `new ChartNumericData(doubles)` | `new ChartNumericData(new[] { 1.0, 2.0 })` | Literal data stored in the chart, not in cells. |

Use `Text` for a literal series name. `ChartEx` series (`DataSeriesExBase`) have `Arguments`/`Values` and `Text`, but no `TextReference`.

## Combo Chart, Secondary Axis, Trend Line, Data Points

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Quarter";
worksheet.Cells["B1"].Value = "Units";
worksheet.Cells["C1"].Value = "Margin";
double[] units = { 1200, 1500, 1350, 1800 };
double[] margins = { 0.18, 0.21, 0.17, 0.24 };
for (int i = 0; i < 4; i++) {
    worksheet.Cells[i + 1, 0].Value = "Q" + (i + 1);
    worksheet.Cells[i + 1, 1].Value = units[i];
    worksheet.Cells[i + 1, 2].Value = margins[i];
}

BarSeries unitSeries = new BarSeries {
    TextReference = worksheet["B1"].GetExpressionReference(),
    Arguments = worksheet["A2:A5"].GetExpressionReference(),
    Values = worksheet["B2:B5"].GetExpressionReference()
};
// Linear trend, forecast one period ahead
unitSeries.TrendLine = new TrendLine { Type = TrendLineType.Linear, ForecastForward = 1, ShowEquationLabel = true };
// Highlight the 4th column (zero-based point index 3)
unitSeries.CustomDataPoints.Add(3, new DataPoint { Fill = new SolidFill(Color.Orange) });

// A line on the secondary value axis: the chart creates a second view and secondary axes
LineSeries margin = new LineSeries {
    TextReference = worksheet["C1"].GetExpressionReference(),
    Arguments = worksheet["A2:A5"].GetExpressionReference(),
    Values = worksheet["C2:C5"].GetExpressionReference(),
    AxisGroup = ChartAxisGroupType.Secondary
};

Chart chart = new Chart();
chart.Series.Add(unitSeries);
chart.Series.Add(margin);
// Secondary axes are created with default settings: hide the duplicate category axis,
// move the value axis to the right side (crosses at max category), and drop its extra gridlines
chart.SecondaryArgumentAxis.Visible = false;
chart.SecondaryValueAxis.CrossType = AxisCrossType.Max;
chart.SecondaryValueAxis.MajorGridlines = null;
chart.SecondaryValueAxis.NumberFormat = new NumberFormatOptions { FormatCode = "0%", IsSourceLinked = false };
chart.ValueAxis.MajorGridlines = new ChartLineOptions {
    OutlineStyle = new OutlineStyle { Fill = new SolidFill(Color.LightGray) }
};
chart.PlotArea.Fill = new SolidFill(Color.WhiteSmoke);
chart.Options.RoundedCorners = true;
chart.DataTable = new DataTableOptions { ShowLegendKeys = true, ShowOutline = true };  // grid under the plot; null hides it
chart.ShapeAnchor = new TwoCellAnchor(0, 4, 18, 12);
worksheet.Shapes.Add(chart);

using (FileStream output = File.Create("Combo.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

The secondary axes keep default settings (bottom category axis, left value axis, gridlines) until you change them as shown above. The saved XLSX then shows the secondary value axis on the right in Excel; the PDF renderer may still draw it on the left.

Series in the same axis group must use compatible axes. Adding, for example, a `ScatterSeries` to a chart that already has a `BarSeries` in the primary group throws `InvalidOperationException` ("Views with incompatible axis types cannot share an axis group").

## Other Standard Chart Types

| Series class | View class (`chart.Views`) | `ChartType` |
|---|---|---|
| `BarSeries` / `Bar3DSeries` (columns or bars) | `BarChartView` (`BarDirection`, `BarGrouping`, `GapWidth`, `Overlap`) / `Bar3DChartView` | `Bar` / `Bar3D` |
| `LineSeries` / `Line3DSeries` | `LineChartView` / `Line3DChartView` | `Line` / `Line3D` |
| `AreaSeries` / `Area3DSeries` | `AreaChartView` / `Area3DChartView` | `Area` / `Area3D` |
| `PieSeries` / `Pie3DSeries` / `DoughnutSeries` | `PieChartView` / `Pie3DChartView` / `DoughnutChartView` | `Pie` / `Pie3D` / `Doughnut` |
| `ChartOfPieSeries` (pie of pie, bar of pie) | `ChartOfPieView` | `OfPie` |
| `ScatterSeries` / `BubbleSeries` | `ScatterChartView` / `BubbleChartView` | `Scatter` / `Bubble` |
| `StockSeries` / `RadarSeries` | `StockChartView` / `RadarChartView` | `Stock` / `Radar` |
| `SurfaceSeries` / `Surface3DSeries` | `SurfaceChartView` / `Surface3DChartView` | `Surface` / `Surface3D` |

"Column" vs "bar" and "stacked" vs "clustered" are view settings, not separate types. 3D settings go to `chart.View3D = new View3DOptions { XRotation = 20, YRotation = 30, Perspective = 30 }`.

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
string[] regions = { "North", "South", "East", "West" };
double[] y2025 = { 320, 210, 180, 290 };
double[] y2026 = { 350, 240, 170, 310 };
for (int i = 0; i < regions.Length; i++) {
    worksheet.Cells[i, 0].Value = regions[i];
    worksheet.Cells[i, 1].Value = y2025[i];
    worksheet.Cells[i, 2].Value = y2026[i];
}
ChartDataExpressionReference categories = worksheet["A1:A4"].GetExpressionReference();

// Pie chart with percentage labels
Chart pie = new Chart();
pie.Series.Add(new PieSeries { Text = "2026", Arguments = categories, Values = worksheet["C1:C4"].GetExpressionReference() });
PieChartView pieView = pie.Views.OfType<PieChartView>().First();
pieView.DataLabels.ShowPercent = true;
pieView.DataLabels.ShowCategoryName = true;
pieView.DataLabels.LabelPosition = PieDataLabelPosition.BestFit;
pie.Title = new ChartTitle(new TextArea("Share by Region"));
pie.ShapeAnchor = new TwoCellAnchor(0, 4, 15, 10);
worksheet.Shapes.Add(pie);

// Horizontal stacked bars
Chart bars = new Chart();
bars.Series.Add(new BarSeries { Text = "2025", Arguments = categories, Values = worksheet["B1:B4"].GetExpressionReference() });
bars.Series.Add(new BarSeries { Text = "2026", Arguments = categories, Values = worksheet["C1:C4"].GetExpressionReference() });
BarChartView barView = bars.Views.OfType<BarChartView>().First();
barView.BarDirection = BarChartDirection.Bar;
barView.BarGrouping = BarChartGrouping.Stacked;
barView.Overlap = 100;   // stacked bars are usually drawn with full overlap (Excel default)
bars.ShapeAnchor = new TwoCellAnchor(16, 4, 31, 10);
worksheet.Shapes.Add(bars);

// Convert a series to another type: ConvertTo returns a NEW series (column -> area here)
Chart area = new Chart();
BarSeries source = new BarSeries { Text = "2025", Arguments = categories, Values = worksheet["B1:B4"].GetExpressionReference() };
area.Series.Add(source);
SeriesBase converted = source.ConvertTo(ChartType.Area);
area.Series.Remove(source);
area.Series.Add(converted);   // area.Views now holds an AreaChartView
area.ShapeAnchor = new TwoCellAnchor(32, 4, 47, 10);
worksheet.Shapes.Add(area);

using (FileStream output = File.Create("ChartTypes.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

## Excel 2016 Charts (ChartEx)

| Series class (`DevExpress.Docs.Office`) | `ChartExType` |
|---|---|
| `WaterfallSeries` / `FunnelSeries` | `Waterfall` / `Funnel` |
| `HistogramSeries` / `ParetoSeries` (needs a `HistogramSeries` in the same chart) | `Histogram` / `Pareto` |
| `BoxAndWhiskerSeries` | `BoxAndWhisker` |
| `TreemapSeries` / `SunburstSeries` | `Treemap` / `Sunburst` |
| `MapSeries` | `Map` |

```csharp
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
string[] items = { "Start", "Sales", "Returns", "Costs", "End" };
double[] amounts = { 1000, 450, -120, -300, 1030 };
for (int i = 0; i < items.Length; i++) {
    worksheet.Cells[i, 0].Value = items[i];
    worksheet.Cells[i, 1].Value = amounts[i];
}

ChartEx waterfall = new ChartEx();
waterfall.Series.Add(new WaterfallSeries {
    Text = "Cash Flow",
    Arguments = worksheet["A1:A5"].GetExpressionReference(),
    Values = worksheet["B1:B5"].GetExpressionReference()
});
waterfall.Title = new ChartTitleEx(new TextArea("Cash Flow"));   // ChartEx uses ChartTitleEx / LegendEx
waterfall.Legend = new LegendEx { Position = LegendPositionType.Bottom };
waterfall.ColorPalette = ChartColorPalette.Colorful2;
waterfall.Style = ChartExStyle.Style2;
waterfall.ShapeAnchor = new TwoCellAnchor(0, 3, 16, 10);
worksheet.Shapes.Add(waterfall);

// Histogram with a Pareto line: create the histogram first, then pass it to ParetoSeries
HistogramSeries histogram = new HistogramSeries {
    Values = worksheet["B1:B5"].GetExpressionReference(),
    BinType = HistogramBinType.BinCount,
    BinCount = 3
};
ChartEx pareto = new ChartEx();
pareto.Series.Add(histogram);
pareto.Series.Add(new ParetoSeries(histogram));
pareto.ShapeAnchor = new TwoCellAnchor(17, 3, 33, 10);
worksheet.Shapes.Add(pareto);

using (FileStream output = File.Create("ChartEx.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`ChartEx` has `ArgumentAxis` (`CategoryAxisEx`), `ValueAxis`, and `SecondaryValueAxis` (`ValueAxisEx`), but no `Views`, `Options`, `DataTable`, `View3D`, `SeriesAxis`, or `RebuildAxis`.

## Chart Sheets

A chart sheet shows one chart (`Chart` or `ChartEx`) as a separate sheet tab. `workbook.ChartSheets` holds chart sheets only; `workbook.Sheets` holds worksheets and chart sheets in tab order.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet data = workbook.Worksheets[0];
data.Name = "Data";
for (int i = 0; i < 4; i++) {
    data.Cells[i, 0].Value = "Q" + (i + 1);
    data.Cells[i, 1].Value = (i + 1) * 25;
}

Chart chart = new Chart();
chart.Series.Add(new LineSeries {
    Text = "Orders",
    Arguments = data["A1:A4"].GetExpressionReference(),   // sheet-qualified: safe on a chart sheet
    Values = data["B1:B4"].GetExpressionReference()
});
chart.Title = new ChartTitle(new TextArea("Orders per Quarter"));

// The chart fills the sheet: no ShapeAnchor needed
ChartSheet chartSheet = new ChartSheet("Orders Chart", chart);
workbook.ChartSheets.Add(chartSheet);           // the tab goes after all existing sheets
workbook.Sheets.Move(chartSheet, 0);            // make it the first tab
workbook.ActiveSheet = chartSheet;

// Copy: Clone() then give the copy a unique name before adding it
ChartSheet copy = chartSheet.Clone();
copy.Name = "Orders Chart (2)";
workbook.ChartSheets.Add(copy);
copy.Visibility = SheetVisibility.Hidden;       // Visible, Hidden, VeryHidden
copy.Chart = new ChartEx();                     // replace the chart on a chart sheet

// Protect: LockContent locks the chart, LockObjects locks other graphic objects on the sheet
// (HashAlgorithmType is in DevExpress.Docs.Office; Sha512 is the default)
// Never hardcode passwords: read them from configuration, user secrets, or a vault
string sheetPassword = Environment.GetEnvironmentVariable("SHEET_PASSWORD")
    ?? throw new InvalidOperationException("SHEET_PASSWORD is not set.");
chartSheet.Protect(new ChartSheetProtectionOptions(sheetPassword, HashAlgorithmType.Sha512) {
    LockContent = true,
    LockObjects = true
});
// chartSheet.ProtectionMode == ChartSheetProtectionMode.LockContent | LockObjects; RemoveProtection() unlocks

workbook.ChartSheets.Remove(copy);              // or RemoveAt(index)

using (FileStream output = File.Create("ChartSheet.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
using (FileStream pdf = File.Create("ChartSheet.pdf"))
    workbook.ExportToPdf(pdf, 0);               // index in workbook.Sheets: the chart sheet is now 0
```

The index in `workbook.ChartSheets.Insert(index, sheet)` is a position among chart sheets, not the tab position: in a workbook with one worksheet, `ChartSheets.Insert(0, sheet)` still places the tab after that worksheet. Use `workbook.Sheets.Move(sheet, index)` to set the tab order. `ExportToPdf(stream, sheetIndexes)` takes indexes in `workbook.Sheets`.

Chart sheet names follow worksheet rules: unique across `workbook.Sheets`, 1-31 characters, no `\ / ? : * [ ]`, not starting or ending with `'`. The workbook must keep at least one visible sheet (worksheets and chart sheets count together); removing or hiding the last visible one throws `InvalidOperationException`.

## Modify, Copy, and Remove Existing Charts

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("Sales.xlsx");
using Workbook workbook = new Workbook(input);
Worksheet worksheet = workbook.Worksheets[0];

// Append a month to the source data
worksheet.Cells["A6"].Value = "May";
worksheet.Cells["B6"].Value = 60100;
worksheet.Cells["C6"].Value = 58000;

// Charts are shapes: filter the Shapes collection by type
foreach (Chart chart in worksheet.Shapes.OfType<Chart>().ToList()) {   // ChartEx: OfType<ChartEx>()
    for (int i = 0; i < chart.Series.Count; i++) {
        SeriesBase series = chart.Series[i];
        series.Arguments = worksheet["A2:A6"].GetExpressionReference();
        series.Values = worksheet.GetRange(1, 1 + i, 5, 1).GetExpressionReference();   // B2:B6, C2:C6
    }
    chart.RebuildAxis(workbook);   // recreate axes from the new cell data; resets customized axes

    // Copy below the original, then remove the original
    Chart copy = chart.Clone();
    copy.ShapeAnchor = new TwoCellAnchor(19, 4, 35, 11);
    worksheet.Shapes.Add(copy);
    worksheet.Shapes.Remove(chart);
}

using (FileStream output = File.Create("Sales_updated.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

## Position and Size

A new chart has an `AbsoluteAnchor` at (0, 0). Assign `new TwoCellAnchor(topRow, leftCol, bottomRow, rightCol)` (moves and resizes with cells), `new CellAnchor { TopLeftRowIndex = 1, TopLeftColumnIndex = 3, Size = new SizeF(1200, 750) }` (fixed size), or set `chart.ShapeAnchor.AsAbsoluteAnchor().Location`/`Size`. Sizes are in document units (1/300 inch); indexes are zero-based. Anchors, z-order, `Name`, `AlternativeText`, and `Lock` work as for other shapes: see [Pictures and Shapes](pictures-and-shapes.md).

## Gotchas

- `new ChartDataReference("A1", "A4")` (no sheet index) always points to the **first sheet** (`SheetIndex == 0`), even if the chart is on another worksheet or on a chart sheet. Use `range.GetExpressionReference()` or the `ChartDataReference(sheetIndex, ...)` overloads.
- Call `chart.RebuildAxis(workbook)` when the argument type changes (for example, text categories to dates); extending the same kind of categories works without it. Call it only after the chart is in `worksheet.Shapes` or on a chart sheet, otherwise it throws `ArgumentException` ("The chart does not belong to the specified workbook."). A chart that is not attached yet cannot read cell data, so date arguments produce a `CategoryAxis` until you attach the chart and call `RebuildAxis`. It recreates the axes from current cell data and discards axis customizations, so reapply titles, scaling, and number formats afterwards.
- `chart.Views` is empty until you add a series, and `chart.ArgumentAxis`/`ValueAxis` are `null` until then. Configure views and axes after adding series. Find a view by type (`Views.OfType<BarChartView>()`) instead of assuming an index.
- A new `BarSeries` gives vertical columns with `BarGrouping = Standard`. Set `BarDirection = BarChartDirection.Bar` for horizontal bars and `BarGrouping = Clustered`/`Stacked`/`PercentStacked` explicitly.
- A `ParetoSeries` without a `HistogramSeries` in the same `ChartEx` throws `InvalidOperationException`.
- Series without `Text`/`TextReference` appear as "Series 1", "Series 2" in the legend. `ChartEx` takes `ChartTitleEx`/`LegendEx`, not `ChartTitle`/`Legend`.
- Do not add the same `Chart` instance to two places (a worksheet and a chart sheet, or two worksheets): the API does not stop you. Use `chart.Clone()` for the second copy.
- Charts are rendered by `workbook.ExportToPdf`; chart sheets export as one page each. See [Export to PDF](export-pdf.md).
- No pivot charts, sparklines, or chart-to-image export in this API.
