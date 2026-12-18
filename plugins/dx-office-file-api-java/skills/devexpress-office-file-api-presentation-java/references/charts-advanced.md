# Advanced Charts

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a waterfall, funnel, histogram, Pareto, box and whisker, sunburst, or treemap chart (Office 2016, `ChartEx`)
- Combine chart types (combo chart) and plot a series on secondary axes
- Build stacked bar, bar of pie, bubble, stock, or 3D charts
- Store chart data in external workbooks and load linked workbooks

Creating a chart, series, chart data, appearance, and export: [charts.md](charts.md). Axes, legends, data labels, error bars, and trend lines: [chart-elements.md](chart-elements.md). Series, views, and data classes are in `com.devexpress.docs.office`; `Chart` and `ChartEx` are in `com.devexpress.docs.presentation`.

## Office 2016 Charts (ChartEx)
| ChartEx type | Series class | `ChartExType` | Data and settings |
|---|---|---|---|
| Waterfall | `WaterfallSeries` | `WATERFALL` | `getSubtotalDataPoints().add(index)` (total columns), `setShowConnectorLines(boolean)` |
| Funnel | `FunnelSeries` | `FUNNEL` | arguments + values |
| Histogram | `HistogramSeries` | `HISTOGRAM` | values only; `setBinType(HistogramBinType.AUTOMATIC/BIN_SIZE/BIN_COUNT/BY_CATEGORY)`, `setBinSize(double)`, `setBinCount(int)`, `setOverflowType`/`setUnderflowType(HistogramOverflowType.NONE/AUTOMATIC/FIXED)`, `setOverflow`/`setUnderflow(double)` |
| Pareto | `HistogramSeries` + `ParetoSeries(histogram)` | `PARETO` | add the histogram first, then `new ParetoSeries(histogram)` |
| Box and whisker | `BoxAndWhiskerSeries` | `BOX_AND_WHISKER` | values (+ categories); `setShowMeanMarkers`, `setShowMeanLine`, `setShowInnerPoints`, `setShowOutlierPoints`, `setQuartileCalculationMode(QuartileCalculationMode.INCLUSIVE/EXCLUSIVE)` |
| Sunburst | `SunburstSeries` | `SUNBURST` | hierarchical arguments |
| Treemap | `TreemapSeries` | `TREEMAP` | hierarchical arguments; `setGroupLabelLayout(TreemapGroupLabelLayout.NONE/BANNER/OVERLAPPING)` |
| Filled map | `MapSeries` | `MAP` | listed by the API; no docs sample |

All ChartEx series have `setText`, `setHidden`, `setProperties(ChartElement)`, `getCustomDataPoints()`, and (except `ParetoSeries`) `setArguments`/`setValues`. `SeriesExBase.getChartType()` returns the `ChartExType`.

```java
import com.devexpress.system.drawing.Color;

ChartEx waterfall = new ChartEx(100, 600, 1900, 1600);
slide.getShapes().add(waterfall);
WaterfallSeries w = new WaterfallSeries();
w.setText("Cash Flow");
w.setArguments(new ChartStringData(List.of("Start", "Jan", "Feb", "Mar", "End")));
w.setValues(new ChartNumericData(List.of(10.0, 12.0, -5.0, 8.0, 25.0)));
w.getSubtotalDataPoints().add(0);                    // first and last columns are totals
w.getSubtotalDataPoints().add(4);
w.setShowConnectorLines(true);
waterfall.getSeries().add(w);
waterfall.setColorPalette(ChartColorPalette.MONOCHROMATIC_1);
waterfall.setStyle(ChartExStyle.STYLE_3);
waterfall.setTitle(new ChartTitleEx(new TextArea("Cash Flow")));
DataPointEx red = new DataPointEx();                 // per-point fill
red.setFill(new SolidFill(Color.getRed()));
w.getCustomDataPoints().put(2, red);

// Treemap with two category levels in code (or bind arguments to two adjacent cell columns)
ChartEx treemap = new ChartEx(2100, 600, 1800, 800);
slide.getShapes().add(treemap);
TreemapSeries t = new TreemapSeries();
t.setArguments(new ChartHierarchicalStringData(
        List.of("Fruit", "Fruit", "Veg", "Veg"),       // level 1
        List.of("Apple", "Pear", "Leek", "Kale")));    // level 2
t.setValues(new ChartNumericData(List.of(4.0, 7.0, 3.0, 9.0)));
t.setGroupLabelLayout(TreemapGroupLabelLayout.BANNER);
treemap.getSeries().add(t);                           // SunburstSeries works the same way

// Histogram with 5-unit bins and an overflow bin, plus a Pareto chart
ChartEx hist = new ChartEx(2100, 1450, 900, 750);
slide.getShapes().add(hist);
HistogramSeries h = new HistogramSeries();
h.setValues(new ChartNumericData(List.of(2.0, 4.0, 4.0, 6.0, 8.0, 11.0, 14.0, 22.0, 35.0)));
h.setBinType(HistogramBinType.BIN_SIZE);
h.setBinSize(5);
h.setOverflowType(HistogramOverflowType.FIXED);
h.setOverflow(20);
hist.getSeries().add(h);

ChartEx pareto = new ChartEx(3050, 1450, 900, 750);
slide.getShapes().add(pareto);
HistogramSeries defects = new HistogramSeries();
defects.setArguments(new ChartStringData(List.of("Scratch", "Dent", "Crack")));
defects.setValues(new ChartNumericData(List.of(42.0, 25.0, 15.0)));
defects.setBinType(HistogramBinType.BY_CATEGORY);
pareto.getSeries().add(defects);
pareto.getSeries().add(new ParetoSeries(defects));   // after the histogram
```
- Box and whisker: one value per item; `setArguments` with the category of each value (for example five `"Math"` then five `"Science"`); one series per group.
- Hierarchy from cells: put the top level in column A (only on the first row of each group), the next level in column B, values in C; `setArguments(new ChartDataReference("A1", "B4"))`.
- `ChartColorPalette`: `COLORFUL_1`..`COLORFUL_4`, `MONOCHROMATIC_1`..`MONOCHROMATIC_13`. `ChartExStyle`: `STYLE_1`..`STYLE_9`, `CUSTOM`. Color palette exists only on `ChartEx`.

## Combo Charts and Secondary Axes
Add series of different types to one `Chart`. Each chart type and axis group gets its own view (`getViews()`; identify with `getChartType()` and `getAxisGroup()`). Call `setAxisGroup(ChartAxisGroupType.SECONDARY)` **before** adding the series; the chart then creates `getSecondaryArgumentAxis()` and `getSecondaryValueAxis()`.
```java
Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
List<String> months = List.of("Jan", "Feb", "Mar", "Apr");
BarSeries revenue = new BarSeries();
revenue.setText("Revenue");
revenue.setArguments(new ChartStringData(months));
revenue.setValues(new ChartNumericData(List.of(42000.0, 48500.0, 51200.0, 57800.0)));
chart.getSeries().add(revenue);                       // add bar series first (see note)

LineSeries margin = new LineSeries();
margin.setText("Margin");
margin.setArguments(new ChartStringData(months));
margin.setValues(new ChartNumericData(List.of(0.12, 0.15, 0.14, 0.19)));
margin.setAxisGroup(ChartAxisGroupType.SECONDARY);
chart.getSeries().add(margin);

chart.getSecondaryArgumentAxis().setVisible(false);
chart.getSecondaryValueAxis().setCrossType(AxisCrossType.MAX);   // secondary value axis on the right
chart.getSecondaryValueAxis().setMajorGridlines(null);

// Convert an existing series to another type (same data and axis group), then replace it
SeriesBase asArea = chart.getSeries().get(0).convertTo(ChartType.AREA);
chart.getSeries().set(0, asArea);
System.out.println(chart.getViews().size() + " views");
```
- `setAxisGroup` exists on `BarSeries`, `LineSeries`, `AreaSeries`, `ScatterSeries`, `RadarSeries`, `StockSeries`, `PieSeries`/`DoughnutSeries`.
- Axes come from the first view of an axis group. If an area view comes first, columns are cut in half at the plot edges: add bar series first, or call `chart.getValueAxis().setCrossPositionType(AxisCrossPositionType.BETWEEN_TICK_MARKS)`.
- Compatible in one axis group: area, bar, line, radar, stock (category + value axis); scatter + bubble (two value axes); 3D line, surface, 3D surface, and 3D area/3D bar with standard grouping (adds a series axis). 3D area/bar with stacked or clustered grouping behave like 2D.
- **Incompatible series throw `com.devexpress.system.InvalidOperationException` from `add`/`set` and the collection is unchanged**, for example *"Views with incompatible axis types cannot share an axis group."* (bar + scatter on primary axes), secondary series that need a series axis, 3-axis series with scatter/bubble, `Pie3DSeries` with 2-axis series.
- **Do not mix 3D series with other types**: PowerPoint cannot open such charts.

## Standard Chart Variations
```java
import com.devexpress.system.drawing.Color;
List<String> q = List.of("Q1", "Q2", "Q3", "Q4");

// Horizontal stacked bars
Chart bars = new Chart(100, 600, 1900, 800);
slide.getShapes().add(bars);
for (double k : new double[] { 1, 2 }) {
    BarSeries s = new BarSeries();
    s.setArguments(new ChartStringData(q));
    s.setValues(new ChartNumericData(List.of(10 * k, 12 * k, 9 * k, 14 * k)));
    bars.getSeries().add(s);
}
BarChartView bv = (BarChartView) bars.getViews().get(0);
bv.setBarDirection(BarChartDirection.BAR);
bv.setBarGrouping(BarChartGrouping.STACKED);
bv.setOverlap(100);                                   // stack series bars on top of each other

// Bar of pie: values below 15 go to the secondary bar
Chart ofPie = new Chart(2100, 600, 1800, 800);
slide.getShapes().add(ofPie);
ChartOfPieSeries op = new ChartOfPieSeries();
op.setArguments(new ChartStringData(List.of("North", "South", "East", "West", "Online")));
op.setValues(new ChartNumericData(List.of(32.0, 25.0, 21.0, 12.0, 6.0)));
ofPie.getSeries().add(op);
ChartOfPieView opv = (ChartOfPieView) ofPie.getViews().get(0);
opv.setSecondChartType(ChartOfPieType.BAR);
opv.setSplitType(ChartOfPieSplitType.VALUE);
opv.setSplitPosition(15);
opv.setVaryColors(true);

// Bubble: X = arguments, Y = values, size = bubble size
Chart bubble = new Chart(100, 1450, 1900, 750);
slide.getShapes().add(bubble);
BubbleSeries b = new BubbleSeries();
b.setArguments(new ChartNumericData(List.of(10.0, 25.0, 40.0)));
b.setValues(new ChartNumericData(List.of(30.0, 55.0, 20.0)));
b.setBubbleSize(new ChartNumericData(List.of(120.0, 60.0, 200.0)));
bubble.getSeries().add(b);
((BubbleChartView) bubble.getViews().get(0)).setBubbleScale(60);

// Stock: add Open, High, Low, Close series in this order
Chart stock = new Chart(2100, 1450, 1800, 750);
slide.getShapes().add(stock);
double[][] ohlc = { { 96, 88, 77 }, { 100, 110, 105 }, { 80, 73, 72 }, { 90, 100, 81 } };
for (double[] v : ohlc) {
    StockSeries s = new StockSeries();
    s.setArguments(new ChartStringData(List.of("Mon", "Tue", "Wed")));
    s.setValues(new ChartNumericData(List.of(v[0], v[1], v[2])));
    OutlineStyle noLine = new OutlineStyle();
    noLine.setFill(new NoFill());
    ChartElement props = new ChartElement();
    props.setOutlineStyle(noLine);
    s.setProperties(props);                           // hide the connecting line
    Marker none = new Marker();
    none.setSymbol(MarkerStyle.NONE);
    s.setMarker(none);
    stock.getSeries().add(s);
}
StockChartView sv = (StockChartView) stock.getViews().get(0);
sv.setShowHighLowLines(true);
sv.setShowUpDownBars(true);
ChartElement up = new ChartElement();
up.setFill(new SolidFill(Color.getSeaGreen()));
sv.setUpBarProperties(up);
```
Other one-liners: `((DoughnutChartView) v).setHoleSize(50)`, `((RadarChartView) v).setStyle(RadarChartStyle.FILLED)`, `((ScatterChartView) v).setStyle(ScatterChartStyle.MARKER)`, `((SurfaceChartView) v).setDisplayAsWireframe(true)`, `pieSeries.setExplosion(0.1f)`, `((LineChartView) v).setGrouping(ChartGrouping.STACKED)`. Scatter series take `ChartNumericData` arguments (X values).

### 3D Charts
```java
Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
for (BarChartShapeType shape : new BarChartShapeType[] { BarChartShapeType.CYLINDER, BarChartShapeType.PYRAMID }) {
    Bar3DSeries s = new Bar3DSeries();
    s.setText(shape.toString());
    s.setArguments(new ChartStringData(List.of("Q1", "Q2", "Q3")));
    s.setValues(new ChartNumericData(List.of(12.0, 18.0, 15.0)));
    s.setBarShapeType(shape);
    chart.getSeries().add(s);
}
((Bar3DChartView) chart.getViews().get(0)).setBarGrouping(BarChartGrouping.CLUSTERED);

View3DOptions view3D = new View3DOptions();
view3D.setXRotation(20);
view3D.setYRotation(40);
view3D.setPerspective(60);
view3D.setDepthPercent(1.5f);                        // a ratio: 1.5 = 150%, range 0.2..20
SurfaceOptions floor = new SurfaceOptions();
floor.setFill(new SolidFill(Color.getLightGray()));
view3D.setFloor(floor);                              // also setBackWall, setSideWall
chart.setView3D(view3D);
```
`View3DOptions`: `setXRotation(int)`, `setYRotation(int)`, `setPerspective(int)`, `setRightAngleAxes(boolean)`, `setDepthPercent(float)` (**a ratio from 0.2 to 20, not a percent: `2f` = 200%; `150f` throws `ArgumentOutOfRangeException`**), `setHeightPercent(float)`, `setAutoHeight(boolean)`, `setFloor/setBackWall/setSideWall(SurfaceOptions)` (`setFill`, `setOutlineStyle`, `setThickness`). `BarChartShapeType`: `AUTO`, `BOX`, `CONE`, `CONE_TO_MAX`, `CYLINDER`, `PYRAMID`, `PYRAMID_TO_MAX`.


## External Chart Workbooks
By default the chart workbook is embedded. `SaveOptions.setChartDataStorage(IChartDataStorage)` stores each workbook elsewhere and links the chart to the returned URI; `LoadOptions.setChartDataProvider(IChartDataProvider)` loads linked workbooks (without it, linked workbooks are not loaded). Both are functional interfaces.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.channels.Channels;
import java.nio.file.*;
import java.util.List;

public class ExternalChartData {
    public static void main(String[] args) throws Exception {
        Path folder = Files.createDirectories(Path.of("charts-out")).toAbsolutePath();
        try (Presentation presentation = new Presentation()) {
            Chart chart = new Chart(200, 200, 2400, 1600);
            chart.setName("Sales Chart");
            presentation.getSlides().get(0).getShapes().add(chart);
            BarSeries series = new BarSeries();
            series.setArguments(new ChartStringData(List.of("Q1", "Q2", "Q3")));
            series.setValues(new ChartNumericData(List.of(120.0, 150.0, 170.0)));
            chart.getSeries().add(series);

            SaveOptions saveOptions = new SaveOptions();
            saveOptions.setChartDataStorage((context, dataChannel) -> {     // ChartDataContext, ReadableByteChannel
                Path workbook = folder.resolve(context.getChartName() + ".xlsx");
                try (InputStream data = Channels.newInputStream(dataChannel)) {
                    Files.copy(data, workbook, StandardCopyOption.REPLACE_EXISTING);
                }
                return workbook.toUri();                                      // link stored in the .pptx
            });
            try (OutputStream output = Files.newOutputStream(folder.resolve("linked.pptx"))) {
                presentation.save(output, saveOptions);
            }
        }
        LoadOptions loadOptions = new LoadOptions();
        loadOptions.setChartDataProvider(uri -> Files.newByteChannel(Path.of(uri)));
        try (InputStream input = Files.newInputStream(folder.resolve("linked.pptx"));
             Presentation presentation = new Presentation(input, loadOptions)) {
            Chart chart = presentation.getSlides().get(0).getShapes().find(Chart.class, c -> true);
            System.out.println(chart.getName() + ": " + chart.getSeries().size() + " series");
        }
    }
}
```
To drop embedded chart data and workbook links on load: `PresentationSecurityLoadingOptions o = new PresentationSecurityLoadingOptions(); o.setRemoveEmbeddedChartData(true); loadOptions.setSecurityLoadingOptions(o);`.

## API Reference
| Type | Key members |
|---|---|
| `ChartEx` | `getSeries()`, `getData()`, `setTitle(ChartTitleEx)`, `getLegend()` (`LegendEx`), `getArgumentAxis()`, `getValueAxis()`, `getSecondaryValueAxis()`, `setColorPalette`, `setStyle(ChartExStyle)` |
