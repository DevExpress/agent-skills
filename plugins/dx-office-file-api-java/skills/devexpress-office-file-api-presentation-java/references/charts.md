# Charts

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a bar, line, pie, area, scatter, bubble, radar, stock, surface, or 3D chart to a slide
- Fill a chart from Java collections or from chart data cells
- Read or change chart data in an existing presentation
- Set the chart title, style, colors, blanks, markers, data point colors, or picture fills

Office 2016 charts (waterfall, funnel, histogram, Pareto, box and whisker, sunburst, treemap), combo charts and secondary axes, stacked bar, bar of pie, bubble, stock, and 3D charts, and external chart workbooks: [charts-advanced.md](charts-advanced.md).
Axes, legends, data labels, error bars, and trend lines: [chart-elements.md](chart-elements.md).

Two chart classes exist, both in `com.devexpress.docs.presentation` and both shapes (`ShapeBase`):
- **`Chart`**: standard charts. The series class sets the chart type (`BarSeries` = bar/column chart).
- **`ChartEx`**: chart types introduced in Office 2016 (`WaterfallSeries`, `FunnelSeries`, ...).

Series, views, axes, and data classes live in `com.devexpress.docs.office`. Positions and sizes are **document units (1/300 inch)**; a new presentation's slide is 4000 x 2250. `new Chart()` / `new ChartEx()` is **600 x 400 at (0, 0)**; constructors: `Chart(x)`, `Chart(x, y)`, `Chart(x, y, width)`, `Chart(x, y, width, height)` (same for `ChartEx`).

## Create a Chart
Build a column chart from Java collections, save it, reopen it, and export it to PDF.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class CreateColumnChart {
    public static void main(String[] args) throws Exception {
        Map<String, double[]> sales = new LinkedHashMap<>();   // quarter -> {2025, 2026}
        sales.put("Q1", new double[] { 120, 135 });
        sales.put("Q2", new double[] { 95, 128 });
        sales.put("Q3", new double[] { 140, 151 });
        sales.put("Q4", new double[] { 160, 172 });

        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();
            Slide slide = new Slide(SlideLayoutType.BLANK);
            presentation.getSlides().add(slide);

            // Position and size in document units (1/300 inch)
            Chart chart = new Chart(200, 150, 3600, 1950);
            chart.setName("Sales Chart");
            slide.getShapes().add(chart);

            // Chart data cells: series names in row 1, categories in column A, values in B and C
            ChartData data = chart.getData();
            data.get("B1").setTextValue("2025");
            data.get("C1").setTextValue("2026");
            int row = 2;
            for (Map.Entry<String, double[]> e : sales.entrySet()) {
                data.get("A" + row).setTextValue(e.getKey());
                data.get("B" + row).setNumericValue(e.getValue()[0]);
                data.get("C" + row).setNumericValue(e.getValue()[1]);
                row++;
            }
            int last = row - 1;
            for (String col : new String[] { "B", "C" }) {
                BarSeries series = new BarSeries();
                series.setTextReference(new ChartDataReference(col + "1"));      // series name from a cell
                series.setArguments(new ChartDataReference("A2", "A" + last));
                series.setValues(new ChartDataReference(col + "2", col + last));
                chart.getSeries().add(series);
            }

            // The chart created a BarChartView for the series
            BarChartView view = (BarChartView) chart.getViews().get(0);
            view.setGapWidth(80);

            TextProperties titleText = new TextProperties();
            titleText.setFontSize(28f);
            titleText.setFill(new SolidFill(Color.getDarkBlue()));
            chart.setTitle(new ChartTitle(new TextArea("Sales by Quarter", new TextParagraphProperties(titleText))));
            chart.getLegend().setPosition(LegendPositionType.BOTTOM);

            try (OutputStream output = Files.newOutputStream(Path.of("chart-out.pptx"))) {
                presentation.save(output);
            }
        }

        // Reopen: the chart, its series, and the cell values survive
        try (InputStream input = Files.newInputStream(Path.of("chart-out.pptx"));
             Presentation presentation = new Presentation(input)) {
            Chart chart = presentation.getSlides().get(0).getShapes().find(Chart.class, c -> true);
            for (SeriesBase series : chart.getSeries()) {
                // getText() is null when the name comes from a cell: read the referenced cell
                String name = series.getTextReference() instanceof ChartDataReference nameRef
                        ? chart.getData().get(nameRef).get(0).getTextValue() : series.getText();
                if (series.getValues() instanceof ChartDataReference ref) {
                    List<Double> values = new ArrayList<>();
                    for (ChartCellValue cell : chart.getData().get(ref)) values.add(cell.getNumericValue());
                    System.out.println(name + ": " + values);
                }
            }
            try (OutputStream pdf = Files.newOutputStream(Path.of("chart-out.pdf"))) {
                presentation.exportToPdf(pdf);
            }
            System.out.println("PDF bytes: " + Files.size(Path.of("chart-out.pdf")));
        }
    }
}
```
- Add series with `chart.getSeries().add(series)` (a `java.util.List`: `set`, `remove`, `size` work too).
- A new `Chart` has a legend on the right, no title, style `ChartStyle.COLOR`, and no views or axes until the first series is added. A new `ChartEx` has a legend, palette `COLORFUL_1`, style `STYLE_1`.
- `series.setText("Name")` sets a literal series name; `setTextReference(ref)` takes it from a cell. **With a text reference, `getText()` returns `null`**: read the cell through `getTextReference()`.
- Find charts in a loaded file: `slide.getShapes().find(Chart.class, c -> true)`, `findAll(ChartEx.class, c -> true)`, or `instanceof Chart chart` in a loop.

## Chart Types
The first series added creates the view; cast `chart.getViews().get(i)` to the view class to change view settings. `ChartViewBase.getChartType()` returns the `ChartType`.

| Chart type | Series class | View class | `ChartType` | View / series settings |
|---|---|---|---|---|
| Column, bar | `BarSeries` | `BarChartView` | `BAR` | `setBarDirection(BarChartDirection.COLUMN/BAR)`, `setBarGrouping(BarChartGrouping.CLUSTERED/STACKED/PERCENT_STACKED/STANDARD)`, `setGapWidth(int)`, `setOverlap(int)` (-100..100) |
| 3D column, bar | `Bar3DSeries` | `Bar3DChartView` | `BAR_3_D` | as bar + `setGapDepth(int)`, `setBarShapeType(BarChartShapeType)` on view or series |
| Line | `LineSeries` | `LineChartView` | `LINE` | `setGrouping(ChartGrouping.STANDARD/STACKED/PERCENT_STACKED)`, `setShowDropLines`, `setShowHighLowLines`, `setShowUpDownBars`; series `setMarker`, `setSmooth(Boolean)` |
| 3D line | `Line3DSeries` | `Line3DChartView` | `LINE_3_D` | `setGapDepth(int)` |
| Area | `AreaSeries` | `AreaChartView` | `AREA` | `setGrouping(ChartGrouping)`, `setShowDropLines(boolean)` |
| 3D area | `Area3DSeries` | `Area3DChartView` | `AREA_3_D` | `setGrouping`, `setGapDepth` |
| Pie | `PieSeries` | `PieChartView` | `PIE` | view `setVaryColors(true)`, `setFirstSliceAngle(float)`; series `setExplosion(float)` |
| 3D pie | `Pie3DSeries` | `Pie3DChartView` | `PIE_3_D` | as pie |
| Doughnut | `DoughnutSeries` | `DoughnutChartView` | `DOUGHNUT` | `setHoleSize(int)` (%), `setFirstSliceAngle`, `setVaryColors` |
| Pie of pie, bar of pie | `ChartOfPieSeries` | `ChartOfPieView` | `OF_PIE` | `setSecondChartType(ChartOfPieType.PIE/BAR)`, `setSplitType(ChartOfPieSplitType.AUTO/CUSTOM/PERCENT/POSITION/VALUE)`, `setSplitPosition(double)`, `setSecondPlotSize(int)`, `setGapWidth`, `setSeriesLineProperties(ChartElement)` |
| Scatter | `ScatterSeries` | `ScatterChartView` | `SCATTER` | view `setStyle(ScatterChartStyle.LINE_MARKER/LINE/MARKER/SMOOTH/SMOOTH_MARKER)`; series `setMarker`, `setSmooth` |
| Bubble | `BubbleSeries` | `BubbleChartView` | `BUBBLE` | series `setBubbleSize(IChartValueData)`; view `setBubbleScale(int)` (%), `setSizeRepresentation(BubbleSizeRepresentation.AREA/WIDTH)`, `setShowNegativeBubbles`, `setDisplayBubblesAs3D` |
| Radar | `RadarSeries` | `RadarChartView` | `RADAR` | `setStyle(RadarChartStyle.MARKER/FILLED)`; series `setMarker` |
| Stock | `StockSeries` | `StockChartView` | `STOCK` | `setShowHighLowLines`, `setShowUpDownBars`, `setUpBarProperties`/`setDownBarProperties(ChartElement)`, `setShowDropLines` |
| Surface | `SurfaceSeries` | `SurfaceChartView` | `SURFACE` | `setDisplayAsWireframe(boolean)` |
| 3D surface | `Surface3DSeries` | `Surface3DChartView` | `SURFACE_3_D` | `setDisplayAsWireframe(boolean)` |

**`ChartType` 3D constants have an extra underscore: `BAR_3_D`, `LINE_3_D`, `PIE_3_D`, `AREA_3_D`, `SURFACE_3_D`** (not `BAR_3D`). Bar of pie is `OF_PIE`.

Office 2016 chart types (`ChartEx`) and their series classes: [charts-advanced.md](charts-advanced.md#office-2016-charts-chartex).

## Chart Data
Pass one of these to `setValues(...)` / `setArguments(...)` (also `BubbleSeries.setBubbleSize`, `ErrorBar.setPlus/setMinus`):

| Class | Use |
|---|---|
| `ChartDataReference` | Cells of the embedded chart workbook: `("B2")`, `("B2", "B5")`, `(sheetIndex, "B2", "B5")`, `(CellPosition, CellPosition)` |
| `ChartDataExpressionReference` | A formula reference without `=`, for example `"Sheet1!$B$2:$B$5"`; the sheet of a new chart is `Sheet1` |
| `ChartNumericData(Iterable<Double>)` | Numbers in code (values, or X values of scatter/bubble) |
| `ChartStringData(Iterable<String>)` | Category names in code (arguments only) |
| `ChartHierarchicalStringData(Iterable<String>... levels)` | Multi-level categories in code; sunburst and treemap only; first list = top level |

- `chart.getData().get("A1")` (sheet 0) or `get(sheetIndex, "A1")` returns a `ChartCellValue`, created if missing. `get(ChartDataReference)` returns `List<ChartCellValue>`.
- `ChartCellValue`: `setNumericValue(double)`, `setTextValue(String)`, `setBooleanValue(boolean)`, `setDateTimeValue(java.time.Instant)`, `setNumberFormat("MMM yyyy")`; readers `getNumericValue()` ... and `getIsNumeric()`, `getIsText()`, `getIsBoolean()`, `getIsDateTime()`.
- A reference passed to `setValues` or `setTextReference` must be one cell, row, or column. Changing a cell later changes the chart.
- **`ChartNumericData`/`ChartStringData` cannot hold dates.** For a date axis, write dates to cells with `setDateTimeValue` and bind the arguments to the cells.
- `getType()` of any data object returns `ChartDataType.REFERENCE`, `VALUES`, or `HIERARCHICAL`. A `ChartDataExpressionReference` that points to one range is read back as a `ChartDataReference` after save and reload.
- Values set in code are still `ChartNumericData` after save and reload.

```java
// Data from Java collections without cells; dates need cells (see above)
Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
List<String> products = List.of("Product A", "Product B", "Product C", "Other");
List<Double> share = List.of(45.0, 25.0, 20.0, 10.0);
PieSeries pie = new PieSeries();
pie.setText("Market Share");
pie.setArguments(new ChartStringData(products));
pie.setValues(new ChartNumericData(share));
chart.getSeries().add(pie);
((PieChartView) chart.getViews().get(0)).setVaryColors(true);   // one color per slice

// Bind another chart to cells with a formula reference
Chart chart2 = new Chart(200, 2300, 1800, 900);
slide.getShapes().add(chart2);
for (int i = 0; i < 3; i++) {
    chart2.getData().get("A" + (i + 1)).setTextValue("M" + (i + 1));
    chart2.getData().get("B" + (i + 1)).setNumericValue(10 * (i + 1));
}
LineSeries line = new LineSeries();
line.setArguments(new ChartDataExpressionReference("Sheet1!$A$1:$A$3"));
line.setValues(new ChartDataExpressionReference("Sheet1!$B$1:$B$3"));
chart2.getSeries().add(line);
```

### Read and Modify Data in an Existing Presentation
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class UpdateChartData {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("chart.pptx"));
             Presentation presentation = new Presentation(input)) {
            for (Slide slide : presentation.getSlides()) {
                for (ShapeBase shape : slide.getShapes()) {
                    if (shape instanceof Chart chart) {
                        for (SeriesBase series : chart.getSeries()) {
                            IChartValueData values = series.getValues();
                            if (values instanceof ChartDataReference ref) {
                                for (ChartCellValue cell : chart.getData().get(ref))
                                    cell.setNumericValue(cell.getNumericValue() * 1.1);   // +10%
                            } else if (values.getType() == ChartDataType.VALUES) {
                                System.out.println(series.getText() + " (code data): " + values.getNumericValues());
                            }
                        }
                    } else if (shape instanceof ChartEx chartEx) {
                        for (SeriesExBase series : chartEx.getSeries())
                            System.out.println("ChartEx series: " + series.getChartType());
                    }
                }
            }
            try (OutputStream output = Files.newOutputStream(Path.of("chart-updated.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```
`ChartEx` data series: `((DataSeriesExBase) series).getValues()` works the same way with `chartEx.getData()`.
External chart workbooks: [charts-advanced.md](charts-advanced.md#external-chart-workbooks).

## Chart Appearance
```java
import com.devexpress.drawing.DXImage;
import com.devexpress.system.drawing.Color;

Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
chart.getData().get("D1").setTextValue("Title from a cell");
chart.setTitle(new ChartTitle(new ChartDataReference("D1")));
chart.setStyle(ChartStyle.ACCENT_2_GRADIENT);
chart.setFill(new SolidFill(Color.getWhiteSmoke()));       // chart background
chart.getPlotArea().setFill(new SolidFill(Color.getAliceBlue()));
chart.getOptions().setRoundedCorners(true);
chart.getOptions().setDisplayBlanksAs(DisplayBlanksAsType.GAP);   // ZERO (default), SPAN, GAP

LineSeries line = new LineSeries();
line.setArguments(new ChartStringData(List.of("Jan", "Feb", "Mar", "Apr")));
line.setValues(new ChartNumericData(List.of(5.0, 9.0, 7.0, 11.0)));
Marker marker = new Marker();                        // default: MarkerStyle.AUTO, size 5
marker.setSymbol(MarkerStyle.DIAMOND);
marker.setSize(9);
marker.setFill(new SolidFill(Color.getOrange()));
line.setMarker(marker);
line.setSmooth(true);
chart.getSeries().add(line);
DataPoint highlight = new DataPoint();               // one data point, zero-based index
Marker big = new Marker();
big.setSymbol(MarkerStyle.CIRCLE);
big.setSize(14);
highlight.setMarker(big);
line.getCustomDataPoints().put(3, highlight);

// Picture fill for columns, stacked
BarSeries bars = new BarSeries();
bars.setArguments(new ChartStringData(List.of("Jan", "Feb", "Mar", "Apr")));
bars.setValues(new ChartNumericData(List.of(3.0, 4.0, 2.0, 5.0)));
bars.setAxisGroup(ChartAxisGroupType.SECONDARY);
try (InputStream in = Files.newInputStream(Path.of("logo.png"))) {
    ChartElement fill = new ChartElement();
    fill.setFill(new PictureFill(DXImage.fromStream(in)));
    bars.setProperties(fill);
}
bars.setPictureFillOptions(new PictureFillOptions(PictureFillMode.STACK));   // or new PictureFillOptions(unitsPerPicture)
chart.getSeries().add(bars);
```
- Title: `new ChartTitle(TextArea)`, `new ChartTitle(IChartDataReference)`, `new ChartTitle(ref, TextProperties)`; `setAllowOverlapChart(true)`; `chart.setTitle(null)` removes it. `ChartEx` uses `ChartTitleEx(TextArea)`.
- `ChartStyle`: `GRAY`, `COLOR`, `ACCENT_1`..`ACCENT_6`, each also with `_OUTLINE`, `_GRADIENT`, `_BEVEL`, `_AREA`, `_DARK` suffix (`ACCENT_1_DARK`). Chart-wide text: `chart.setTextProperties(TextProperties)`.
- Series fill/line: `series.setProperties(ChartElement)` (`setFill`, `setOutlineStyle`, `setEffects`). `DataPoint` also has `setFill`, `setOutlineStyle`, `setExplosion(int)` (pie slice), `setInvertNegative`. `getCustomDataPoints()` exists on bar, line, area, pie, doughnut, scatter, bubble, radar, and stock series (not surface).
- `MarkerStyle`: `AUTO`, `NONE`, `CIRCLE`, `DASH`, `DIAMOND`, `DOT`, `PICTURE`, `PLUS`, `SQUARE`, `STAR`, `TRIANGLE`, `X`. Hide markers with `MarkerStyle.NONE`.
- `PictureFillMode`: `STRETCH`, `STACK`, `STACK_SCALE`; options take effect only with a `PictureFill`. Available on bar, 3D bar, area, and 3D area series.
- Blanks: leave the cell empty (do not write `NaN`) and set `DisplayBlanksAsType`.

## Export and Rendering
`presentation.exportToPdf(OutputStream)` and `exportToImages()` draw charts. Checked by rendering one chart per slide:
- Bar, line, area, pie, doughnut, radar, scatter, bubble, stock, 3D bar/line/area/pie, and all ChartEx types (waterfall, funnel, histogram, Pareto, box and whisker, sunburst, treemap) render.
- **Pie of pie / bar of pie (`ChartOfPieSeries`), surface, and 3D surface charts render as an empty frame** in PDF and image export. They save to .pptx correctly and open in PowerPoint.
- Rendering 3D charts needs the OpenGL natives at run time: `org.lwjgl:lwjgl-opengl:3.4.3:natives-<os>` (with the other Skija/LWJGL natives).

## API Reference
| Type | Key members |
|---|---|
| `Chart` | `getSeries()`, `getViews()`, `getData()`, `setTitle(ChartTitle)`, `getLegend()/setLegend`, `getArgumentAxis()`, `getValueAxis()`, `getSeriesAxis()`, `getSecondaryArgumentAxis()`, `getSecondaryValueAxis()`, `setStyle(ChartStyle)`, `setView3D`, `getOptions()`, `setTextProperties`, `getPlotArea()`, `setFill`, `setOutlineStyle` |
| `SeriesBase` | `setValues`, `setArguments`, `setText`, `setTextReference`, `setProperties(ChartElement)`, `convertTo(ChartType)` |
| `ChartData` / `ChartCellValue` | `get("A1")`, `get(sheet, "A1")`, `get(ChartDataReference)`; `setNumericValue`, `setTextValue`, `setBooleanValue`, `setDateTimeValue(Instant)`, `setNumberFormat` |
| `ChartOptions` | `setDisplayBlanksAs`, `setRoundedCorners`, `setPlotVisibleOnly`, `setShowDataLabelsOverMax` |
