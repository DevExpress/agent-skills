# Charts and Chart Sheets

## When you need to:
- Add a column, bar, line, pie, area, scatter, or combo chart to a worksheet and place it over cells
- Bind series to cells, a table column, or a defined name on any sheet
- Set the chart title, legend, axis titles, number formats, and data labels
- Create a waterfall, funnel, histogram, or other Office 2016 chart (`ChartEx`)
- Show a chart on its own chart sheet, reorder or protect chart sheets
- Read the charts of an existing workbook, copy or remove a chart, export charts to PDF

## Concept

| Class | Chart types | Series |
|---|---|---|
| `com.devexpress.docs.spreadsheet.Chart` | Standard: `ChartType.BAR`, `LINE`, `PIE`, `DOUGHNUT`, `AREA`, `SCATTER`, `BUBBLE`, `RADAR`, `STOCK`, `SURFACE` | `chart.getSeries()` |
| `com.devexpress.docs.spreadsheet.ChartEx` | Office 2016: `ChartExType.WATERFALL`, `FUNNEL`, `HISTOGRAM`, `PARETO`, `BOX_AND_WHISKER`, `TREEMAP`, `SUNBURST`, `MAP` | `chartEx.getSeries()` |

The **series class sets the chart type** (`BarSeries` = column/bar chart, `LineSeries`, `PieSeries`, `WaterfallSeries`...). Series, views, axes, titles, and legends are shared Office types in `com.devexpress.docs.office` (import both packages). Both chart classes derive from `ChartBase` -> `ShapeBase`: a worksheet keeps charts in `worksheet.getShapes()` with pictures and shapes ([pictures-and-shapes.md](pictures-and-shapes.md) has the anchor details).

- `new Chart()` has an absolute anchor at the sheet's top-left corner, **1500 x 900 document units** (1/300 inch), a legend, no title, and no axes.
- Adding the first series creates a view (`chart.getViews().get(0)`, cast to `BarChartView`, `LineChartView`, `PieChartView`...) and the axes the series needs. A series that does not fit the existing axis group (scatter next to bar) throws `InvalidOperationException` from `getSeries().add`.
- `series.setArguments(...)`, `setValues(...)`, `setTextReference(...)` take `IChartArgumentData` / `IChartValueData` / `IChartDataReference`. Use **`range.getExpressionReference()`**: it carries the sheet name (`Sales!$C$2:$C$7`).
- `new ChartDataReference("A1", "A4")` has no sheet: it **always refers to the first worksheet**, even when the chart is on another sheet. Use `new ChartDataReference(sheetIndex, "A1", "A4")` or `getExpressionReference()`.
- `new ChartDataExpressionReference("Sheet1!$A$2:$A$5")` also accepts `Table[Column]`, `Table[#All]`, and defined names. `series.setText("name")` names a series without a cell.

## Combo Chart over Cells

Units as columns, price as a line on a secondary axis, from the `Sales` sheet (A1:E21: Product, Region, Units, Price, Date), placed on a new `Dashboard` sheet.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class SalesComboChart {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "sales-chart.xlsx");
        Files.createDirectories(output.getParent());

        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet sales = workbook.getWorksheets().get("Sales");
            if (sales == null)
                throw new IllegalStateException("The workbook has no 'Sales' sheet.");
            Worksheet dashboard = new Worksheet("Dashboard");
            workbook.getWorksheets().add(dashboard);

            // Series refer to the Sales sheet; the chart lives on Dashboard.
            BarSeries units = new BarSeries();
            units.setTextReference(sales.get("C1").getExpressionReference());       // "Units"
            units.setArguments(sales.get("A2:A7").getExpressionReference());
            units.setValues(sales.get("C2:C7").getExpressionReference());

            LineSeries price = new LineSeries();
            price.setText("Price");
            price.setArguments(sales.get("A2:A7").getExpressionReference());
            price.setValues(sales.get("D2:D7").getExpressionReference());
            price.setAxisGroup(ChartAxisGroupType.SECONDARY);                       // own value axis

            Chart chart = new Chart();
            chart.getSeries().add(units);
            chart.getSeries().add(price);

            BarChartView columns = (BarChartView) chart.getViews().get(0);
            columns.setBarDirection(BarChartDirection.COLUMN);
            columns.setBarGrouping(BarChartGrouping.CLUSTERED);
            columns.getDataLabels().setShowValue(true);
            columns.getDataLabels().setLabelPosition(BarDataLabelPosition.OUTSIDE_END);

            chart.setTitle(new ChartTitle(new TextArea("Units and Price, First Six Orders")));
            chart.getLegend().setPosition(LegendPositionType.BOTTOM);
            chart.getArgumentAxis().setTitle(new ChartTitleOptions("Product"));
            chart.getValueAxis().setTitle(new ChartTitleOptions("Units"));
            NumberFormatOptions currency = new NumberFormatOptions();
            currency.setFormatCode("$#,##0");
            chart.getSecondaryValueAxis().setNumberFormat(currency);
            chart.setStyle(ChartStyle.ACCENT_1);

            // Top-left corner in B2, bottom-right corner in J20 (zero-based row, column).
            chart.setShapeAnchor(new TwoCellAnchor(1, 1, 19, 9));
            chart.setName("SalesCombo");
            chart.setAlternativeText("Units sold and unit price for the first six orders");
            dashboard.getShapes().add(chart);

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);
            }
            // PDF export renders charts; index 1 = the Dashboard sheet in workbook.getSheets().
            try (OutputStream pdf = Files.newOutputStream(Path.of("output", "sales-chart.pdf"))) {
                workbook.exportToPdf(pdf, workbook.getSheets().indexOf(dashboard));
            }
        }

        // Reopen and read the chart back.
        try (InputStream input = Files.newInputStream(output);
             Workbook check = new Workbook(input)) {
            Worksheet dashboard = check.getWorksheets().get("Dashboard");
            for (ShapeBase shape : dashboard.getShapes()) {
                if (shape instanceof Chart chart) {
                    System.out.println(chart.getName() + ": " + chart.getSeries().size() + " series, views=" + chart.getViews().size());
                    for (SeriesBase series : chart.getSeries())
                        if (series.getValues() instanceof ChartDataExpressionReference values)
                            System.out.println("  " + series.getClass().getSimpleName() + " " + values.getExpression());
                }
            }
        }
        System.out.println("PDF bytes: " + Files.size(Path.of("output", "sales-chart.pdf")));
    }
}
```

| Element | Members (`com.devexpress.docs.office`) |
|---|---|
| Title | `chart.setTitle(new ChartTitle(new TextArea("text")))`, `new ChartTitle(IChartDataReference)` for a cell; `setTitle(null)` removes |
| Legend | `chart.getLegend().setPosition(LegendPositionType.BOTTOM/TOP/LEFT/RIGHT)`; `setLegend(null)` hides, `setLegend(new Legend())` shows |
| Axes | `getArgumentAxis()` (`Axis`, cast to `CategoryAxis`/`DateAxis`/`ValueAxis`), `getValueAxis()`, `getSeriesAxis()` (3D), `getSecondaryArgumentAxis()`, `getSecondaryValueAxis()`; `null` until a series needs them, never for pie |
| Axis settings | `setTitle(new ChartTitleOptions("text"))`, `setNumberFormat(NumberFormatOptions)`, `setScaling(AxisScaling)` (`setMin(Double)`, `setMax(Double)`, `setLogScale`, `setOrientation`), `ValueAxis.setMajorUnit(double)`, `setMajorGridlines(ChartLineOptions)` (`null` hides), `setVisible(boolean)` |
| Data labels | `view.getDataLabels()` (all series of the view) or `series.getDataLabels()`: `setShowValue`, `setShowCategoryName`, `setShowPercent` (pie), `setLabelPosition(...)` |
| View | `BarChartView`: `setBarDirection(COLUMN/BAR)`, `setBarGrouping(CLUSTERED/STACKED/PERCENT_STACKED/STANDARD)`, `setGapWidth`, `setOverlap`; `PieChartView.setVaryColors(true)`; `LineChartView.setSmooth(true)` |
| Appearance | `chart.setStyle(ChartStyle.ACCENT_1...)`, `ChartBase.setFill(Fill)`, `setOutlineStyle(OutlineStyle)`, `getPlotArea().setFill(...)`, `chart.getOptions().setRoundedCorners(true)`, `setDataTable(DataTableOptions)`, `setView3D(View3DOptions)` |
| Series extras | `BarSeries.setTrendLine(TrendLine)`, `getCustomDataPoints().put(index, dataPoint)`, `convertTo(ChartType.LINE)` returns a new series (remove the old one, add the new one) |

- After you assign new **arguments** to an existing series, call `chart.rebuildAxis(workbook)`: it recreates axes from current cell data and drops axis customizations.
- Charts plot cell values. Formula cells have no value until `workbook.calculate()` (saving does not calculate by default; PDF export does), so calculate before you save a chart over formula results.

## Chart Data Reference Trap

```java
Worksheet report = new Worksheet("Report");
workbook.getWorksheets().add(report);
for (int i = 0; i < 4; i++) {
    cells.get(i, 0).setValue(CellValue.fromText("Sheet1 Q" + (i + 1)));
    report.getCells().get(i, 0).setValue(CellValue.fromText("Report Q" + (i + 1)));
    report.getCells().get(i, 1).setValue(CellValue.fromNumeric(100 + i * 25));
}

BarSeries wrong = new BarSeries();
wrong.setArguments(new ChartDataReference("A1", "A4"));          // first worksheet (Sheet1), not Report
BarSeries right = new BarSeries();
right.setArguments(report.get("A1:A4").getExpressionReference()); // Report!$A$1:$A$4
right.setValues(report.get("B1:B4").getExpressionReference());
BarSeries alsoRight = new BarSeries();
int reportIndex = workbook.getWorksheets().indexOf(report);
alsoRight.setValues(new ChartDataReference(reportIndex, "B1", "B4"));

System.out.println(((ChartDataReference) wrong.getArguments()).getSheetIndex() + " vs "
    + ((ChartDataExpressionReference) right.getArguments()).getExpression());
```

## Office 2016 Charts (ChartEx)

```java
String[] steps = { "Start", "Sales", "Returns", "Costs", "End" };
double[] amounts = { 1000, 450, -120, -300, 1030 };
for (int i = 0; i < steps.length; i++) {
    cells.get(i + 1, 0).setValue(CellValue.fromText(steps[i]));
    cells.get(i + 1, 1).setValue(CellValue.fromNumeric(amounts[i]));
}

WaterfallSeries cash = new WaterfallSeries();
cash.setText("Cash Flow");
cash.setArguments(worksheet.get("A2:A6").getExpressionReference());
cash.setValues(worksheet.get("B2:B6").getExpressionReference());
cash.setSubtotalDataPoints(List.of(4));          // "End" is a total bar, not a change

ChartEx waterfall = new ChartEx();
waterfall.getSeries().add(cash);
waterfall.setTitle(new ChartTitleEx(new TextArea("Cash Flow")));
waterfall.setStyle(ChartExStyle.STYLE_2);        // STYLE_1..STYLE_9; CUSTOM throws InvalidOperationException
waterfall.setColorPalette(ChartColorPalette.COLORFUL_2);
waterfall.setShapeAnchor(new TwoCellAnchor(1, 3, 17, 10));
worksheet.getShapes().add(waterfall);

FunnelSeries funnel = new FunnelSeries();
funnel.setArguments(worksheet.get("A2:A4").getExpressionReference());
funnel.setValues(worksheet.get("B2:B4").getExpressionReference());
ChartEx funnelChart = new ChartEx();
funnelChart.getSeries().add(funnel);
funnelChart.setShapeAnchor(new TwoCellAnchor(18, 3, 34, 10));
worksheet.getShapes().add(funnelChart);

System.out.println(worksheet.getShapes().size() + " charts, first type " + cash.getChartType());
```

`ChartEx` has its own title (`ChartTitleEx`), legend (`LegendEx`), axes (`CategoryAxisEx`, `ValueAxisEx`), `setStyle(ChartExStyle)`, and `setColorPalette(ChartColorPalette)`. A Pareto chart is a `HistogramSeries` plus a `ParetoSeries` linked to it (`new ParetoSeries(histogram)` or `setHistogramSeries(histogram)`). `ChartEx` series cannot be mixed with `Chart` series.

## Chart Sheets

A chart sheet shows one chart on its own tab. `workbook.getChartSheets()` lists chart sheets only; `workbook.getSheets()` lists worksheets and chart sheets in tab order, and its indexes are the ones `exportToPdf(..., sheetIndexes)` takes.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class RegionChartSheet {
    public static void main(String[] args) throws Exception {
        // Secrets do not belong in source code: read the protection password from the environment.
        String password = System.getenv("SHEET_PASSWORD");
        if (password == null || password.isBlank())
            throw new IllegalStateException("Set the SHEET_PASSWORD environment variable.");
        Path output = Path.of("output", "region-chart.xlsx");
        Files.createDirectories(output.getParent());

        try (Workbook workbook = new Workbook()) {
            Worksheet data = workbook.getWorksheets().get(0);
            data.setName("Data");
            String[] regions = { "North", "South", "West" };
            double[] sales = { 420, 310, 270 };
            for (int i = 0; i < regions.length; i++) {
                data.getCells().get(i, 0).setValue(CellValue.fromText(regions[i]));
                data.getCells().get(i, 1).setValue(CellValue.fromNumeric(sales[i]));
            }

            PieSeries series = new PieSeries();
            series.setText("Sales by Region");
            series.setArguments(data.get("A1:A3").getExpressionReference());
            series.setValues(data.get("B1:B3").getExpressionReference());
            Chart pie = new Chart();
            pie.getSeries().add(series);
            ((PieChartView) pie.getViews().get(0)).setVaryColors(true);
            pie.setTitle(new ChartTitle(new TextArea("Sales by Region")));
            pie.getLegend().setPosition(LegendPositionType.RIGHT);

            // The chart fills the chart sheet: no anchor needed.
            ChartSheet chartSheet = new ChartSheet("Region Chart", pie);
            workbook.getChartSheets().add(chartSheet);              // after the last sheet
            workbook.getSheets().move(chartSheet, 0);                // make it the first tab

            // Lock the chart (content) and other objects; a password from the environment.
            chartSheet.protect(new ChartSheetProtectionOptions(password));
            System.out.println("protected=" + chartSheet.getIsProtected() + " mode=" + chartSheet.getProtectionMode());

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);
            }
            byte[] chartPdf = workbook.exportToPdf(workbook.getSheets().indexOf(chartSheet));
            Files.write(Path.of("output", "region-chart.pdf"), chartPdf);
        }

        try (InputStream input = Files.newInputStream(output);
             Workbook check = new Workbook(input)) {
            for (Sheet sheet : check.getSheets())
                System.out.print(sheet.getName() + " (" + sheet.getType() + ") ");
            ChartSheet chartSheet = check.getChartSheets().get("Region Chart");
            if (chartSheet == null)
                throw new IllegalStateException("Chart sheet 'Region Chart' not found.");
            System.out.println("\nchart: " + chartSheet.getChart().getClass().getSimpleName()
                + ", protected=" + chartSheet.getIsProtected());
        }
    }
}
```

| Task | Code |
|---|---|
| Create | `new ChartSheet(name, chart)`, `new ChartSheet(name)` (empty `Chart`), `new ChartSheet()` (generated name `Chart1`) |
| Add, insert | `getChartSheets().add(cs)`; `getChartSheets().insert(i, cs)`: `i` counts chart sheets only, the new sheet goes before the chart sheet at `i` |
| Find | `getChartSheets().get(name)` (case-insensitive, `null` if missing), `get(index)`, `contains(name)` |
| Move tab | `workbook.getSheets().move(sheet, newIndex)` or `move(oldIndex, newIndex)` |
| Replace the chart | `chartSheet.setChart(chartOrChartEx)`; `setChart(null)` throws `ArgumentNullException` |
| Copy | `ChartSheet copy = cs.deepClone(); copy.setName("Copy"); getChartSheets().add(copy);` |
| Hide | `cs.setVisibility(SheetVisibility.HIDDEN)` (a workbook needs one visible sheet) |
| Protect | `cs.protect(new ChartSheetProtectionOptions(password))`: `LockContent` and `LockObjects` are on by default; `cs.removeProtection()` unprotects |
| Remove | `getChartSheets().remove(cs)`, `removeAt(i)` |

## Copy, Remove, and Find Charts

```java
for (int i = 0; i < 4; i++) {
    cells.get(i, 0).setValue(CellValue.fromText("Q" + (i + 1)));
    cells.get(i, 1).setValue(CellValue.fromNumeric(120 + i * 15));
}
BarSeries series = new BarSeries();
series.setArguments(worksheet.get("A1:A4").getExpressionReference());
series.setValues(worksheet.get("B1:B4").getExpressionReference());
Chart chart = new Chart();
chart.getSeries().add(series);
chart.setName("Quarterly");
worksheet.getShapes().add(chart);

// Copy: same series references, title, legend, and views. Place the copy below the source.
Chart copy = chart.deepClone();
copy.setName("Quarterly Line");
copy.setShapeAnchor(new TwoCellAnchor(19, 4, 35, 11));
SeriesBase line = copy.getSeries().get(0).convertTo(ChartType.LINE);
copy.getSeries().remove(0);
copy.getSeries().add(line);
worksheet.getShapes().add(copy);

// Find by name and remove.
for (ShapeBase shape : List.copyOf(worksheet.getShapes()))
    if (shape instanceof ChartBase && "Quarterly".equals(shape.getName()))
        worksheet.getShapes().remove(shape);
System.out.println(worksheet.getShapes().size() + " chart(s): " + worksheet.getShapes().get(0).getName()
    + ", view " + ((Chart) worksheet.getShapes().get(0)).getViews().get(0).getClass().getSimpleName());
```

## Gotchas

- Bind series with `range.getExpressionReference()`. A `ChartDataReference` without a sheet index points at the **first worksheet** whatever sheet holds the chart; this silently charts the wrong data.
- `getArgumentAxis()`, `getValueAxis()`, and the secondary axes return `null` before a series that needs them is added (and always for pie). Add series first, then style axes. Cast the view from `getViews().get(i)` to the class that matches the series.
- Anchor values are document units (1/300 inch); `TwoCellAnchor(topRow, leftColumn, bottomRow, rightColumn)` takes zero-based indexes. A chart on a chart sheet needs no anchor.
- `exportToPdf(..., sheetIndexes)` indexes are positions in `workbook.getSheets()` (worksheets **and** chart sheets), not in `getWorksheets()`.
- Chart sheet passwords: never hard-code them; see [security.md](security.md) for worksheet and workbook protection and for loading untrusted workbooks.
