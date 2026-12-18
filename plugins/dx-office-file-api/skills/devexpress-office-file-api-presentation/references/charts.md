# Charts and ChartEx — DevExpress Presentation API

Programmatic chart creation for PowerPoint presentations.

## When You Need to:
- Add a standard chart (bar, line, pie, scatter, area, etc.) to a slide
- Add an Office 2016+ chart type (waterfall, funnel, treemap, sunburst, etc.)
- Configure chart data series programmatically (inline arrays or embedded cell references)
- Customize axes: titles, scale, labels, gridlines, secondary axes
- Add data labels: values, category names, percentages, custom number format
- Add data labels to Area, Bar3D, Line3D, Radar, Funnel, Pareto, Sunburst, and Treemap series, including per-point labels
- Show text from a cell range in data labels (`DataLabelsRange`)
- Store dates, booleans, and number formats in chart data cells (`ChartCellValue`)
- Bind series to cells with a reference expression such as `Sheet1!$A$2:$A$5` (`ChartDataExpressionReference`)
- Create combo charts combining multiple series types (e.g., bar + line)
- Add error bars or trend lines to a series

## Chart vs. ChartEx

| | `Chart` | `ChartEx` |
|---|---|---|
| **Namespace** | `DevExpress.Docs.Presentation` | `DevExpress.Docs.Presentation` |
| **File format** | Standard OOXML chart | Office 2016+ extended chart |
| **Types** | Bar, Line, Pie, Scatter, Area, Bubble, Radar, Stock, Surface, Doughnut, etc. | Waterfall, Funnel, Histogram, Pareto, Box & Whisker, Treemap, Sunburst, Filled Map |
| **`ChartType` enum** | `DevExpress.Docs.Office.ChartType` | — |
| **`ChartExType` enum** | — | `DevExpress.Docs.Office.ChartExType` |
| **Series base class** | Series-specific (e.g., `BarSeries`, `LineSeries`) | Series-specific (e.g., `WaterfallSeries`, `FunnelSeries`) |

Use `Chart` for all standard chart types. Use `ChartEx` for Office 2016+ types.

## Add a Chart to a Slide

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

Presentation presentation = new Presentation();
presentation.Slides.Clear();

Slide slide = new Slide(SlideLayoutType.Blank);
presentation.Slides.Add(slide);

// Standard chart
Chart chart = new Chart();
slide.Shapes.Add(chart);
chart.Width = 800;
chart.Height = 500;

// Add two bar series
BarSeries series1 = new BarSeries();
series1.Arguments = new ChartStringData(new[] { "Q1", "Q2", "Q3", "Q4", "Q5" });
series1.Values    = new ChartNumericData(new double[] { 10, 13, 4, 7, 5 });
chart.Series.Add(series1);

BarSeries series2 = new BarSeries();
series2.Arguments = new ChartStringData(new[] { "Q1", "Q2", "Q3", "Q4", "Q5" });
series2.Values    = new ChartNumericData(new double[] { 5, 6, 4, 9, 11 });
chart.Series.Add(series2);

// Customize the view (data labels)
BarChartView barView = (BarChartView)chart.Views[0];
barView.DataLabels.ShowCategoryName = true;
barView.DataLabels.ShowValue = true;

using FileStream outStream = new FileStream("output.pptx", FileMode.Create);
presentation.Save(outStream);
```

```vb
Imports DevExpress.Docs.Office
Imports DevExpress.Docs.Presentation

Dim presentation As New Presentation()
presentation.Slides.Clear()

Dim slide As New Slide(SlideLayoutType.Blank)
presentation.Slides.Add(slide)

Dim chart As New Chart()
slide.Shapes.Add(chart)
chart.Width = 800
chart.Height = 500

Dim series1 As New BarSeries()
series1.Arguments = New ChartStringData(New String() {"Q1", "Q2", "Q3", "Q4", "Q5"})
series1.Values    = New ChartNumericData(New Double() {10, 13, 4, 7, 5})
chart.Series.Add(series1)

Dim series2 As New BarSeries()
series2.Arguments = New ChartStringData(New String() {"Q1", "Q2", "Q3", "Q4", "Q5"})
series2.Values    = New ChartNumericData(New Double() {5, 6, 4, 9, 11})
chart.Series.Add(series2)

Dim barView As BarChartView = DirectCast(chart.Views(0), BarChartView)
barView.DataLabels.ShowCategoryName = True
barView.DataLabels.ShowValue = True

Using outStream As New FileStream("output.pptx", FileMode.Create)
    presentation.Save(outStream)
End Using
```

## Add a ChartEx (Office 2016+ Types)

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

Presentation presentation = new Presentation();
presentation.Slides.Clear();

Slide slide = new Slide(SlideLayoutType.Blank);
presentation.Slides.Add(slide);

ChartEx chart = new ChartEx();
slide.Shapes.Add(chart);
chart.Width = 800;
chart.Height = 600;

// Waterfall series
WaterfallSeries series = new WaterfallSeries();
series.Text = "Cash Flow";
series.Arguments = new ChartStringData(new[] { "Start", "Jan", "Feb", "Mar", "End" });
series.Values    = new ChartNumericData(new[] { 0.0, 12.0, -5.0, 8.0, 15.0 });
chart.Series.Add(series);

using FileStream outStream = new FileStream("output.pptx", FileMode.Create);
presentation.Save(outStream);
```

```vb
Imports DevExpress.Docs.Office
Imports DevExpress.Docs.Presentation

Dim presentation As New Presentation()
presentation.Slides.Clear()

Dim slide As New Slide(SlideLayoutType.Blank)
presentation.Slides.Add(slide)

Dim chart As New ChartEx()
slide.Shapes.Add(chart)
chart.Width = 800
chart.Height = 600

Dim series As New WaterfallSeries()
series.Text = "Cash Flow"
series.Arguments = New ChartStringData(New String() {"Start", "Jan", "Feb", "Mar", "End"})
series.Values    = New ChartNumericData(New Double() {0.0, 12.0, -5.0, 8.0, 15.0})
chart.Series.Add(series)

Using outStream As New FileStream("output.pptx", FileMode.Create)
    presentation.Save(outStream)
End Using
```

## Standard Chart Types (`Chart` class)

| Chart Types | Series Class | View Class |
|-------------|-------------|------------|
| Area, Stacked Area, 100% Stacked Area | `AreaSeries` | `AreaChartView` |
| 3D Area variants | `Area3DSeries` | `Area3DChartView` |
| Bar, Clustered Bar, Stacked Bar, Column variants | `BarSeries` | `BarChartView` |
| 3D Bar/Column variants | `Bar3DSeries` | `Bar3DChartView` |
| Bubble, 3D Bubble | `BubbleSeries` | `BubbleChartView` |
| Doughnut | `DoughnutSeries` | `DoughnutChartView` |
| Line, Stacked Line, 100% Stacked Line | `LineSeries` | `LineChartView` |
| 3D Line | `Line3DSeries` | `Line3DChartView` |
| Pie of Pie, Bar of Pie | `ChartOfPieSeries` | `ChartOfPieView` |
| Pie | `PieSeries` | `PieChartView` |
| Pie 3D | `Pie3DSeries` | `Pie3DChartView` |
| Radar, Filled Radar | `RadarSeries` | `RadarChartView` |
| Scatter | `ScatterSeries` | `ScatterChartView` |
| Stock (High-Low-Close, OHLC, Volume variants) | `StockSeries` | `StockChartView` |
| Surface | `SurfaceSeries` | `SurfaceChartView` |
| Surface 3D | `Surface3DSeries` | `Surface3DChartView` |

## Office 2016+ Chart Types (`ChartEx` class)

| Chart Type | Series Class |
|------------|-------------|
| Box and Whisker | `BoxAndWhiskerSeries` |
| Funnel | `FunnelSeries` |
| Histogram | `HistogramSeries` |
| Pareto | `ParetoSeries` |
| Filled Map | `MapSeries` |
| Sunburst | `SunburstSeries` |
| Treemap | `TreemapSeries` |
| Waterfall | `WaterfallSeries` |

## Key API

| Member | Description |
|--------|-------------|
| `Chart` | Standard chart shape — add to `slide.Shapes` |
| `ChartEx` | Office 2016+ chart shape — add to `slide.Shapes` |
| `Chart.Series` | `SeriesCollection` — add `BarSeries`, `LineSeries`, etc. |
| `ChartEx.Series` | `DataSeriesExCollection` — add `WaterfallSeries`, etc. |
| `Chart.Views` | Associated chart views — auto-created when series are added |
| `ChartBase.Data` | Embedded spreadsheet (`ChartData`) — set cell values by reference |
| `ChartDataReference(from, to)` | References a range in the embedded spreadsheet |
| `ChartDataExpressionReference(expression)` | References cells by an expression such as `Sheet1!$B$2:$B$5` |
| `ChartCellValue` | Value of an embedded spreadsheet cell (`chart.Data[...]`): `TextValue`, `NumericValue`, `DateTimeValue`, `BooleanValue`, `NumberFormat`, `IsText`/`IsNumeric`/`IsDateTime`/`IsBoolean` |
| `ChartStringData(string[])` | Inline string category/argument data |
| `ChartNumericData(double[])` | Inline numeric value data |
| `BarChartView.DataLabels` | `BarDataLabels` with `ShowValue`, `ShowCategoryName` |
| `<Series>.DataLabels` | Series-level labels for every series type; the only level for Area, Bar3D, Line3D, Radar, and ChartEx series |
| `<Series>.DataLabelsRange` | Cell range whose text the labels display (standard chart series) |
| `Chart.ArgumentAxis` | Primary X-axis (`CategoryAxis` or `DateAxis` or `ValueAxis`) |
| `Chart.ValueAxis` | Primary Y-axis (`ValueAxis`) |
| `Chart.SecondaryArgumentAxis` / `.SecondaryValueAxis` | Secondary axes |
| `ChartEx.ArgumentAxis` | `CategoryAxisEx` — ChartEx X-axis |
| `ChartEx.ValueAxis` | `ValueAxisEx` — ChartEx Y-axis |
| `AxisScaling` | Min/Max/LogBase/Orientation for axis scale |
| `ErrorBar` | Error bar on a series |
| `TrendLine` | Trend line on a series |
| `ShapeBase.Width` / `.Height` | Chart size in points |

## Load Data from Embedded Spreadsheet Cells

Use `ChartDataReference` to point series to cells in the chart's embedded spreadsheet (`Chart.Data`). This is the primary approach when data comes from the same spreadsheet cells. Use `ChartStringData` / `ChartNumericData` for purely inline data.

```csharp
Chart chart = new Chart();
slide.Shapes.Add(chart);

// Populate the embedded spreadsheet
chart.Data[0, "A1"].TextValue = "Q1";
chart.Data[0, "A2"].TextValue = "Q2";
chart.Data[0, "A3"].TextValue = "Q3";
chart.Data[0, "B1"].NumericValue = 120;
chart.Data[0, "B2"].NumericValue = 95;
chart.Data[0, "B3"].NumericValue = 140;

BarSeries series = new BarSeries();
series.Arguments = new ChartDataReference(sheetIndex: 0, fromCellReference: "A1", toCellReference: "A3");
series.Values    = new ChartDataReference(sheetIndex: 0, fromCellReference: "B1", toCellReference: "B3");
chart.Series.Add(series);
```

`ChartDataReference(string from, string to)` uses the default sheet (index 0). Add a `sheetIndex` parameter when you have multiple sheets.

### Cell Values: Dates, Booleans, Number Formats

The `chart.Data` indexer returns a `ChartCellValue`. Besides `TextValue` and `NumericValue`, it stores `DateTimeValue` and `BooleanValue`, and a `NumberFormat` that data labels and category axis labels use.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

Chart chart = new Chart { Width = presentation.SlideSize.Width, Height = presentation.SlideSize.Height };
slide.Shapes.Add(chart);

chart.Data[0, "B1"].TextValue = "Market Share";
DateTime[] months = { new DateTime(2026, 1, 1), new DateTime(2026, 2, 1), new DateTime(2026, 3, 1) };
double[] shares = { 0.42, 0.37, 0.51 };
for (int i = 0; i < months.Length; i++) {
    ChartCellValue dateCell = chart.Data[0, $"A{i + 2}"];
    dateCell.NumberFormat = "mmm yyyy";
    dateCell.DateTimeValue = months[i];

    ChartCellValue valueCell = chart.Data[0, $"B{i + 2}"];
    valueCell.NumericValue = shares[i];
    valueCell.NumberFormat = "0%";
}

LineSeries series = new LineSeries {
    TextReference = new ChartDataReference(0, "B1"),   // series name from a cell
    Arguments = new ChartDataReference(0, "A2", "A4"),
    Values = new ChartDataReference(0, "B2", "B4")
};
chart.Series.Add(series);
series.DataLabels.ShowValue = true;   // labels show 42%, 37%, 51%

// Check the stored value type
bool isDate = chart.Data[0, "A2"].IsDateTime;   // true
```

Inline `ChartStringData` / `ChartNumericData` cannot hold dates — use cells with `DateTimeValue` for date arguments.

### Reference Cells by Expression

`ChartDataExpressionReference` accepts a reference expression instead of separate cell arguments. The API does not validate the expression — make sure it points to existing cells. The default sheet of a new chart is `Sheet1`.

```csharp
chart.Data["A2"].TextValue = "North";
chart.Data["A3"].TextValue = "South";
chart.Data["B1"].TextValue = "Revenue";
chart.Data["B2"].NumericValue = 120;
chart.Data["B3"].NumericValue = 95;

BarSeries revenue = new BarSeries {
    TextReference = new ChartDataExpressionReference("Sheet1!$B$1"),
    Arguments = new ChartDataExpressionReference("Sheet1!$A$2:$A$3"),
    Values = new ChartDataExpressionReference("Sheet1!$B$2:$B$3")
};
chart.Series.Add(revenue);
```

`ChartDataReference`, `ChartDataExpressionReference`, `ChartStringData`, and `ChartNumericData` expose `Type` (`ChartDataType`: `Reference`, `Values`, `Hierarchical`) to tell inline data from cell references.

## Axes

Chart axes are created automatically when the first series is added. Primary axes:

| Property | Type | Series types |
|----------|------|-------------|
| `Chart.ArgumentAxis` | `CategoryAxis` or `DateAxis` | Bar, Line, Area, Column |
| `Chart.ArgumentAxis` | `ValueAxis` | Scatter, Bubble |
| `Chart.ValueAxis` | `ValueAxis` | all of the above |
| `Chart.SeriesAxis` | `SeriesAxis` | Surface, Bar3D |

```csharp
// Customize primary argument axis
CategoryAxis xAxis = chart.ArgumentAxis as CategoryAxis;
if (xAxis != null) {
    xAxis.Scaling = new AxisScaling { Min = 1, Max = 3 };
    xAxis.MajorTickMark = AxisTickMarkType.Cross;
    xAxis.Title = new ChartTitleOptions(new TextArea("Quarter"));
}

// Customize primary value axis
ValueAxis yAxis = chart.ValueAxis;
if (yAxis != null) {
    yAxis.NumberFormat = new NumberFormatOptions { FormatCode = "$0" };
    yAxis.LabelTextProperties = new TextProperties { FontSize = 14 };
}
```

### Secondary Axes

```csharp
// Assign a series to secondary axes
series3.AxisGroup = ChartAxisGroupType.Secondary;
chart.SecondaryArgumentAxis.Visible = false;
chart.SecondaryValueAxis.Position = AxisPositionType.Right;
```

### ChartEx Axes

`ChartEx` uses `CategoryAxisEx` and `ValueAxisEx`:

```csharp
CategoryAxisEx xAxis = chartEx.ArgumentAxis;
if (xAxis != null)
    xAxis.LabelTextProperties = new TextProperties { FontSize = 24 };

ValueAxisEx yAxis = chartEx.ValueAxis;
if (yAxis != null)
    yAxis.LabelTextProperties = new TextProperties { FontSize = 24 };
```

## Data Labels

Configure `DataLabels` on a view (affects all series in that view) or on an individual series (overrides view settings). `DataLabels` properties are read-only: set the properties of the existing object instead of assigning a new one.

```csharp
// View-level: all bar series
BarChartView view = (BarChartView)chart.Views[0];
view.DataLabels.ShowValue = true;
view.DataLabels.ShowCategoryName = true;
view.DataLabels.LabelPosition = BarDataLabelPosition.OutsideEnd;
view.DataLabels.NumberFormat = new NumberFormatOptions { FormatCode = "#,##0.00", IsSourceLinked = false };

// Series-level
barSeries.DataLabels.ShowValue = true;

// Per-data-point override (zero-based index)
barSeries.DataLabels.Add(1, new BarDataLabel { ShowCategoryName = true, LabelPosition = BarDataLabelPosition.InsideEnd });

// Hide a specific point label
barSeries.DataLabels[2] = new BarDataLabel { Hidden = true };

// Pie / doughnut
pieSeries.DataLabels.ShowValue = true;
pieSeries.DataLabels.ShowPercent = true;
pieSeries.DataLabels.Separator = "\n";
```

Available `Show*` properties: `ShowValue`, `ShowCategoryName`, `ShowSeriesText`, `ShowLegendKey`, `ShowPercent` (pie), `ShowBubbleSize` (bubble), `ShowDataLabelRange`.

View-level `DataLabels` exist only on `BarChartView`, `BubbleChartView`, `DoughnutChartView`, `LineChartView`, `PieChartView`, `Pie3DChartView`, `ChartOfPieView`, `ScatterChartView`, and `StockChartView`. For other chart types, configure labels on each series.

### Labels for Area, Bar3D, Line3D, and Radar Series

These series have labels at the series level only. Their label collections are typed (`AreaDataLabels`, `Bar3DDataLabels`, `Line3DDataLabels`, `RadarDataLabels`); per-point labels use `AreaDataLabel`, `Bar3DDataLabel`, `Line3DDataLabel`, `RadarDataLabel`. They have no `LabelPosition`.

```csharp
AreaSeries areaSeries = new AreaSeries {
    Arguments = new ChartStringData(new[] { "Jan", "Feb", "Mar" }),
    Values = new ChartNumericData(new double[] { 10, 14, 9 })
};
chart.Series.Add(areaSeries);
areaSeries.DataLabels.ShowValue = true;

// Per-point override and hiding work as for bar labels
areaSeries.DataLabels.Add(1, new AreaDataLabel { ShowValue = true, ShowCategoryName = true });

RadarSeries radarSeries = new RadarSeries();
radarSeries.DataLabels.ShowValue = true;
radarSeries.DataLabels[0] = new RadarDataLabel { Hidden = true };
```

### Labels for Funnel, Pareto, Sunburst, and Treemap Series

`ChartEx` series have labels only at the series level. These series use typed collections: `FunnelDataLabels`, `ParetoDataLabels`, `SunburstDataLabels`, `TreemapDataLabels` (like `WaterfallDataLabels`, `HistogramDataLabels`, `BoxAndWhiskerDataLabels`); per-point labels use `FunnelDataLabel`, `ParetoDataLabel`, etc. They support `ShowValue`, `ShowCategoryName`, `ShowSeriesText`, `Separator`, `NumberFormat`, `TextProperties`, and `Properties`.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

ChartEx funnelChart = new ChartEx { Width = presentation.SlideSize.Width, Height = presentation.SlideSize.Height };
slide.Shapes.Add(funnelChart);

FunnelSeries funnel = new FunnelSeries {
    Arguments = new ChartStringData(new[] { "Leads", "Qualified", "Proposals", "Won" }),
    Values = new ChartNumericData(new double[] { 1200, 640, 210, 85 })
};
funnelChart.Series.Add(funnel);

funnel.DataLabels.ShowValue = true;
funnel.DataLabels.ShowCategoryName = true;
funnel.DataLabels.Separator = ": ";
funnel.DataLabels.NumberFormat = new NumberFormatOptions { FormatCode = "#,##0", IsSourceLinked = false };
funnel.DataLabels.TextProperties = new TextProperties { FontSize = 16, Bold = true };

// Override the label of the last stage
funnel.DataLabels[3] = new FunnelDataLabel { ShowValue = true, ShowCategoryName = false };
```

```csharp
TreemapSeries treemap = new TreemapSeries {
    Arguments = new ChartStringData(new[] { "Hardware", "Software", "Services" }),
    Values = new ChartNumericData(new double[] { 5, 3, 2 })
};
chartEx.Series.Add(treemap);
treemap.DataLabels.ShowCategoryName = true;
treemap.DataLabels.ShowValue = true;
```

### Show Cell Text in Labels

Set a series `DataLabelsRange` to a `ChartDataReference` or `ChartDataExpressionReference`. The API sets `DataLabels.ShowDataLabelRange` to `true`; each label shows the cell with the same index. Set `DataLabelsRange` to `null` to remove cell values from labels. Available on standard chart series (bar, line, area, pie, doughnut, scatter, bubble, stock, radar, Bar3D, Line3D).

```csharp
chart.Data["C2"].TextValue = "Launch";
chart.Data["C3"].TextValue = "Dip";
chart.Data["C4"].TextValue = "Record";

lineSeries.DataLabelsRange = new ChartDataReference(0, "C2", "C4");
lineSeries.DataLabels.ShowValue = true;   // optional: value and cell text together
```

## Combo Charts

Add multiple series of different compatible types to the same `Chart`:

```csharp
// Line + Bar + Area
LineSeries lineSeries = new LineSeries();
lineSeries.Arguments = new ChartDataReference("A1", "A4");
lineSeries.Values    = new ChartDataReference("B1", "B4");
chart.Series.Add(lineSeries);

BarSeries barSeries = new BarSeries();
barSeries.Arguments = new ChartDataReference("A1", "A4");
barSeries.Values    = new ChartDataReference("C1", "C4");
chart.Series.Add(barSeries);

AreaSeries areaSeries = new AreaSeries();
areaSeries.Arguments = new ChartDataReference("A1", "A4");
areaSeries.Values    = new ChartDataReference("D1", "D4");
chart.Series.Add(areaSeries);
```

Series types can be combined only if they share compatible axes. 3D series cannot be combined with 2D series (throws `InvalidOperationException`).

## Customize Individual Series Points

Use the series `CustomDataPoints` property to customize individual data points. It is a dictionary mapping zero-based point indices to `DataPoint` objects:

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;
using System.Drawing;

// Customize markers on a line series
lineSeries.Marker.Symbol = MarkerStyle.Circle;
lineSeries.Marker.Size = 20;

// Override the first data point with a red fill
// CustomDataPoints is read-only: add entries to the existing dictionary
lineSeries.CustomDataPoints.Add(0, new DataPoint { Marker = new Marker { Fill = new SolidFill(Color.Red) } });
```

```vb
Imports DevExpress.Docs.Office
Imports DevExpress.Docs.Presentation
Imports System.Drawing

lineSeries.Marker.Symbol = MarkerStyle.Circle
lineSeries.Marker.Size = 20

lineSeries.CustomDataPoints = New DataPointDictionary() From {
    {0, New DataPoint() With {
        .Marker = New Marker() With {.Fill = New SolidFill(Color.Red)}
    }}
}
```

## Legend

`Chart.Legend` (or `ChartEx.Legend`) returns a `Legend` (`LegendEx` for ChartEx) object. The legend is visible only when the chart has at least one series. Set `chart.Legend = null` to remove it.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;
using System.Drawing;

Legend legend = chart.Legend;

// Position and appearance
legend.Position = LegendPositionType.TopRight;
legend.AllowOverlapChart = true;
legend.TextProperties = new TextProperties { FontSize = 16, Bold = true };
legend.Fill = new SolidFill(Color.AliceBlue);
legend.OutlineStyle = new OutlineStyle {
    Fill = new SolidFill(Color.SlateGray),
    Width = 2
};

// Customize an individual entry (index = series index)
legend.CustomEntries.Add(0, new LegendEntry {
    TextProperties = new TextProperties { Fill = new SolidFill(Color.Red) }
});
```

```vb
Imports DevExpress.Docs.Office
Imports DevExpress.Docs.Presentation
Imports System.Drawing

Dim legend As Legend = chart.Legend

legend.Position = LegendPositionType.TopRight
legend.AllowOverlapChart = True
legend.TextProperties = New TextProperties() With {.FontSize = 16, .Bold = True}
legend.Fill = New SolidFill(Color.AliceBlue)

legend.CustomEntries.Add(0, New LegendEntry() With {
    .TextProperties = New TextProperties() With {.Fill = New SolidFill(Color.Red)}
})
```

`LegendPositionType` values: `Bottom`, `Top`, `Left`, `Right`, `TopRight`.  
`LegendEntry.Hidden = true` hides an individual legend entry.

## Error Bars and Trend Lines

Supported on `LineSeries`, `BarSeries`, `AreaSeries`, `BubbleSeries`, `ScatterSeries`.

```csharp
// Error bars (ErrorBars is read-only: add to the existing collection)
lineSeries.ErrorBars.Add(new ErrorBar {
    Axis      = ErrorBarAxis.Vertical,
    Direction = ErrorBarDirection.Both,
    Type      = ErrorValueType.FixedValue,
    Value     = 1.5,
    ShowCap   = true
});

// Trend line
lineSeries.TrendLine = new TrendLine {
    Type                = TrendLineType.Linear,
    ShowEquationLabel   = true,
    ShowRSquaredValue   = true,
    ForecastForward     = 1
};
```

`TrendLine.Type` values: `Linear`, `Exponential`, `Logarithmic`, `Polynomial`, `Power`.
