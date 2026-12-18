# Chart Axes, Legends, Data Labels, Error Bars, and Trend Lines

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Set an axis range, interval, log scale, reverse order, number format, title, gridlines, tick marks, or crossing point
- Use a date axis, multilevel categories, or secondary axes
- Move, resize, format, or hide the legend or single legend entries
- Show values, categories, percentages, or cell text in data labels and position them
- Add error bars or a trend line with its equation and R²

Creating charts, series, and data: [charts.md](charts.md); Office 2016, combo, and 3D charts: [charts-advanced.md](charts-advanced.md). All types below are in `com.devexpress.docs.office`.

## Axes
The chart creates axes when the first series that needs them is added (a new empty `Chart` returns `null` axes). The first series sets the axis types:

| Chart type | `getArgumentAxis()` | `getValueAxis()` | `getSeriesAxis()` |
|---|---|---|---|
| Area, bar, line, radar, stock | `CategoryAxis` or `DateAxis` | `ValueAxis` | `null` |
| 3D line, surface, 3D surface, 3D area/3D bar with standard grouping | `CategoryAxis` or `DateAxis` | `ValueAxis` | `SeriesAxis` |
| Scatter, bubble | `ValueAxis` | `ValueAxis` | `null` |
| Pie, doughnut, 3D pie, pie/bar of pie | none | none | none |

`getArgumentAxis()` returns the base class `Axis`: **cast to `CategoryAxis`, `DateAxis`, or `ValueAxis`** for type-specific setters. Secondary axes (`getSecondaryArgumentAxis()`, `getSecondaryValueAxis()`) exist after a series with `setAxisGroup(ChartAxisGroupType.SECONDARY)` is added ([charts-advanced.md](charts-advanced.md#combo-charts-and-secondary-axes)); they never include a series axis. You can also assign a new axis with `chart.setArgumentAxis(new DateAxis())` and so on; an axis type that does not fit the series throws `InvalidOperationException`.

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;
import java.util.List;

public class CustomizeAxes {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();
            Slide slide = new Slide(SlideLayoutType.BLANK);
            presentation.getSlides().add(slide);
            Chart chart = new Chart(200, 150, 3600, 1950);
            slide.getShapes().add(chart);

            BarSeries series = new BarSeries();
            series.setArguments(new ChartStringData(List.of("Q1", "Q2", "Q3", "Q4")));
            series.setValues(new ChartNumericData(List.of(42000.0, 51500.0, 47800.0, 63200.0)));
            chart.getSeries().add(series);
            chart.setLegend(null);

            TextProperties labelText = new TextProperties();
            labelText.setFontSize(18f);

            CategoryAxis categoryAxis = (CategoryAxis) chart.getArgumentAxis();
            categoryAxis.setLabelTextProperties(labelText);
            categoryAxis.setTitle(new ChartTitleOptions("Quarter"));
            categoryAxis.setMajorTickMark(AxisTickMarkType.CROSS);

            ValueAxis valueAxis = chart.getValueAxis();
            AxisScaling scaling = new AxisScaling();
            scaling.setMin(0.0);                 // Double: null = automatic
            scaling.setMax(70000.0);
            valueAxis.setScaling(scaling);
            valueAxis.setMajorUnit(10000);
            NumberFormatOptions currency = new NumberFormatOptions();
            currency.setFormatCode("$#,##0");
            valueAxis.setNumberFormat(currency);
            valueAxis.setLabelTextProperties(labelText);
            valueAxis.setTitle(new ChartTitleOptions("Revenue"));

            OutlineStyle dashed = new OutlineStyle();
            dashed.setFill(new SolidFill(Color.getGray()));
            dashed.setDashType(LineDashType.DASH);
            ChartLineOptions gridlines = new ChartLineOptions();
            gridlines.setOutlineStyle(dashed);
            valueAxis.setMajorGridlines(gridlines);   // setMajorGridlines(null) hides them

            try (OutputStream output = Files.newOutputStream(Path.of("axes-out.pptx"))) {
                presentation.save(output);
            }
        }
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("axes-out.pptx")))) {
            Chart chart = presentation.getSlides().get(0).getShapes().find(Chart.class, c -> true);
            System.out.println("max=" + chart.getValueAxis().getScaling().getMax()
                    + " unit=" + chart.getValueAxis().getMajorUnit()
                    + " format=" + chart.getValueAxis().getNumberFormat().getFormatCode());
        }
    }
}
```

### Axis Members
| Member | Class | Notes |
|---|---|---|
| `setScaling(AxisScaling)` | `Axis` | `AxisScaling`: `setMin(Double)`, `setMax(Double)`, `setLogScale(boolean)`, `setLogBase(double)`, `setOrientation(AxisOrientationType.MIN_MAX/MAX_MIN)` |
| `setMajorUnit(double)`, `setMinorUnit(double)` | `ValueAxis`, `DateAxis` | interval between tick marks |
| `setDisplayUnit(DisplayUnitOptions)` | `ValueAxis` | `setUnitType(DisplayUnitType.THOUSANDS/MILLIONS/...)`, `setCustomUnit(double)` with `CUSTOM`, `setShowLabel(boolean)` |
| `setCrossPositionType(AxisCrossPositionType.BETWEEN_TICK_MARKS/ON_TICK_MARKS)` | `ValueAxis` | where the value axis crosses the category axis |
| `setBaseTimeUnit`, `setMajorTimeUnit`, `setMinorTimeUnit(AxisTimeUnitType.AUTO/DAYS/MONTHS/YEARS)` | `DateAxis` | |
| `setLabelAlignment(AxisLabelAlignmentType.CENTER/LEFT/RIGHT)`, `setLabelOffset(int)`, `setTickLabelSkip(int)`, `setTickMarkSkip(int)`, `setNoMultilevelLabels(boolean)` | `CategoryAxis` | `SeriesAxis` has the two skip setters |
| `setTitle(ChartTitleOptions)` | `Axis` | `new ChartTitleOptions("text")`, `(TextArea)`, `(IChartDataReference)`, `(ref, TextProperties)`; `setTitle(null)` removes |
| `setPosition(AxisPositionType.BOTTOM/LEFT/RIGHT/TOP)` | `Axis` | |
| `setCrossType(AxisCrossType.AUTO/MIN/MAX/CUSTOM)`, `setCrossesAt(double)` | `Axis` | where **this** axis crosses the other axis |
| `setLabelTextProperties(TextProperties)`, `setNumberFormat(NumberFormatOptions)`, `setTickLabelPosition(AxisTickLabelPositionType.NONE/HIGH/LOW/NEXT_TO)` | `AxisBase` | `NumberFormatOptions.setIsSourceLinked(true)` uses the cell format |
| `setMajorTickMark`, `setMinorTickMark(AxisTickMarkType.CROSS/INSIDE/NONE/OUTSIDE)` | `AxisBase` | |
| `setMajorGridlines`, `setMinorGridlines(ChartLineOptions)` | `AxisBase` | `null` hides |
| `setVisible(boolean)`, `setOutlineStyle(OutlineStyle)` (axis line), `setFill(Fill)` | `AxisBase` | |

```java
Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
// Dates in cells give a DateAxis (code data cannot hold dates)
ChartData data = chart.getData();
for (int i = 0; i < 6; i++) {
    ChartCellValue month = data.get("A" + (i + 1));
    month.setDateTimeValue(java.time.LocalDate.of(2026, i + 1, 1).atStartOfDay(java.time.ZoneOffset.UTC).toInstant());
    month.setNumberFormat("MMM yyyy");
    data.get("B" + (i + 1)).setNumericValue(Math.pow(10, i));
}
LineSeries line = new LineSeries();
line.setArguments(new ChartDataReference("A1", "A6"));
line.setValues(new ChartDataReference("B1", "B6"));
chart.getSeries().add(line);

DateAxis dateAxis = (DateAxis) chart.getArgumentAxis();
dateAxis.setBaseTimeUnit(AxisTimeUnitType.MONTHS);
dateAxis.setMajorUnit(2);
dateAxis.setMajorTimeUnit(AxisTimeUnitType.MONTHS);

AxisScaling log = new AxisScaling();                  // log scale, reversed order
log.setLogScale(true);
log.setLogBase(10);
log.setOrientation(AxisOrientationType.MAX_MIN);
chart.getValueAxis().setScaling(log);

DisplayUnitOptions thousands = new DisplayUnitOptions();
thousands.setUnitType(DisplayUnitType.THOUSANDS);
thousands.setShowLabel(true);
chart.getValueAxis().setDisplayUnit(thousands);

chart.getArgumentAxis().setCrossType(AxisCrossType.CUSTOM);   // category axis crosses the value axis at 100
chart.getArgumentAxis().setCrossesAt(100);
OutlineStyle axisLine = new OutlineStyle();
axisLine.setFill(new SolidFill(Color.getOrange()));
axisLine.setWidth(3);
chart.getArgumentAxis().setOutlineStyle(axisLine);
System.out.println(chart.getArgumentAxis().getClass().getSimpleName());
```
- **Multilevel categories**: bind arguments to two adjacent columns, top level first and written only on the first row of each group: `series.setArguments(new ChartDataReference(0, "A1", "B4"))` with A1 = `2025`, A3 = `2026`, B1..B4 = `H1, H2, H1, H2`. `CategoryAxis.setNoMultilevelLabels(true)` shows one level.
- `AxisScaling` replaces the whole scale: set every value you need on the new object.

### ChartEx Axes
| Chart type | `getArgumentAxis()` | `getValueAxis()` | `getSecondaryValueAxis()` |
|---|---|---|---|
| Box and whisker, histogram, waterfall | `CategoryAxisEx` | `ValueAxisEx` | `null` |
| Pareto | `CategoryAxisEx` | `ValueAxisEx` | `ValueAxisEx` |
| Funnel | `CategoryAxisEx` | `null` | `null` |
| Sunburst, treemap, map | none | none | none |

`AxisEx` adds `setTitle(ChartTitleOptionsEx)` (`new ChartTitleOptionsEx("text")`), `setMajorUnit`, `setMinorUnit`, `setDisplayUnit(DisplayUnitOptionsEx)`; labels, tick marks, gridlines, and visibility use the same `AxisBase` setters. **`ValueAxisEx.getScaling()` returns a `ValueAxisExScaling` without min/max setters in Java**: a ChartEx value range cannot be set.
```java
ChartEx chart = new ChartEx(200, 600, 3600, 1600);
slide.getShapes().add(chart);
WaterfallSeries w = new WaterfallSeries();
w.setArguments(new ChartStringData(List.of("Start", "Jan", "Feb", "Mar")));
w.setValues(new ChartNumericData(List.of(10000.0, 12000.0, -5000.0, 8000.0)));
chart.getSeries().add(w);
ValueAxisEx valueAxis = chart.getValueAxis();
valueAxis.setMajorUnit(5000);
NumberFormatOptions k = new NumberFormatOptions();
k.setFormatCode("$#,##0,\"K\"");
valueAxis.setNumberFormat(k);
valueAxis.setTitle(new ChartTitleOptionsEx("Cash Flow"));
chart.getArgumentAxis().setVisible(false);
```

## Legend
A new chart shows a legend on the right. `Chart.getLegend()` returns `Legend`; `ChartEx.getLegend()` returns `LegendEx`. `setLegend(null)` hides it; `setLegend(new Legend())` shows a default one. Entries follow series order, or data point order when the view varies colors (pie).
```java
import com.devexpress.system.drawing.Color;

Chart chart = new Chart(200, 600, 3600, 1600);
slide.getShapes().add(chart);
PieSeries pie = new PieSeries();
pie.setArguments(new ChartStringData(List.of("Online", "Retail", "Wholesale", "Other")));
pie.setValues(new ChartNumericData(List.of(4200.0, 3100.0, 1800.0, 400.0)));
chart.getSeries().add(pie);
((PieChartView) chart.getViews().get(0)).setVaryColors(true);

Legend legend = chart.getLegend();
legend.setPosition(LegendPositionType.BOTTOM);       // BOTTOM, TOP, LEFT, RIGHT, TOP_RIGHT
TextProperties text = new TextProperties();
text.setFontSize(18f);
text.setBold(true);
legend.setTextProperties(text);
legend.setFill(new SolidFill(Color.getLightYellow()));
OutlineStyle border = new OutlineStyle();
border.setFill(new SolidFill(Color.getGray()));
legend.setOutlineStyle(border);

LegendEntry hidden = new LegendEntry();              // key = zero-based entry index
hidden.setHidden(true);
legend.getCustomEntries().put(3, hidden);
LegendEntry red = new LegendEntry();
TextProperties redText = new TextProperties();
redText.setFill(new SolidFill(Color.getRed()));
red.setTextProperties(redText);
legend.getCustomEntries().put(0, red);

// Manual position over the plot area: fractions of the chart size
legend.setAllowOverlapChart(true);
LayoutOptions layout = new LayoutOptions();
layout.setLeft(new LayoutPosition(LayoutModeType.EDGE, 0.05));
layout.setTop(new LayoutPosition(LayoutModeType.EDGE, 0.05));
layout.setWidth(new LayoutPosition(LayoutModeType.FACTOR, 0.15));
layout.setHeight(new LayoutPosition(LayoutModeType.FACTOR, 0.25));
legend.setLayout(layout);                            // overrides setPosition
```
- `LayoutModeType.EDGE`: left/top are positions from the chart edges, width/height are positions of the right/bottom edges. `FACTOR`: left/top are offsets from the default position, width/height are the size. Values are fractions of the chart size (0.05 = 5%).
- `setAllowOverlapChart(false)` (default) shrinks the plot area to fit the legend.
- **`LegendEx` has no `setLayout` and no `getCustomEntries`**; it supports position, overlap, text, fill, outline, and effects.

## Data Labels
Labels are off until you enable content (`setShowValue(true)` ...). Series-level settings override view-level settings; settings of one point override the series.

| Series | `getDataLabels()` type | View-level labels | Position enum |
|---|---|---|---|
| `BarSeries` | `IBarDataLabels` | `BarChartView` | `BarDataLabelPosition` |
| `Bar3DSeries` | `IBar3DDataLabels` | -- | -- |
| `LineSeries` | `ILineDataLabels` | `LineChartView` | `LineDataLabelPosition` |
| `Line3DSeries` | `ILine3DDataLabels` | -- | -- |
| `AreaSeries`, `Area3DSeries` | `IAreaDataLabels` | -- | -- |
| `PieSeries`, `Pie3DSeries`, `ChartOfPieSeries` | `IPieDataLabels` | `PieChartView`, `Pie3DChartView`, `ChartOfPieView` | `PieDataLabelPosition` |
| `DoughnutSeries` | `IDoughnutDataLabels` | `DoughnutChartView` | -- |
| `ScatterSeries` | `IScatterDataLabels` | `ScatterChartView` | `ScatterDataLabelPosition` |
| `BubbleSeries` | `IBubbleDataLabels` | `BubbleChartView` | `BubbleDataLabelPosition` |
| `StockSeries` | `IStockDataLabels` | `StockChartView` | `StockDataLabelPosition` |
| `RadarSeries` | `IRadarDataLabels` | -- | -- |
| `WaterfallSeries` | `IWaterfallDataLabels` | -- | `WaterfallDataLabelPosition` |
| `HistogramSeries` | `IHistogramDataLabels` | -- | `HistogramDataLabelPosition` |
| `BoxAndWhiskerSeries` | `IBoxAndWhiskerDataLabels` | -- | `BoxAndWhiskerDataLabelPosition` |
| `FunnelSeries`, `ParetoSeries`, `SunburstSeries`, `TreemapSeries` | `IFunnelDataLabels` ... | -- | -- |

Surface series have no data labels.

| Position enum | Values |
|---|---|
| `BarDataLabelPosition`, `WaterfallDataLabelPosition`, `HistogramDataLabelPosition` | `CENTER`, `INSIDE_BASE`, `INSIDE_END`, `OUTSIDE_END`, `DEFAULT` |
| `PieDataLabelPosition` | `CENTER`, `BEST_FIT`, `INSIDE_END`, `OUTSIDE_END`, `DEFAULT` |
| `LineDataLabelPosition`, `ScatterDataLabelPosition`, `StockDataLabelPosition`, `BubbleDataLabelPosition` | `LEFT`, `TOP`, `RIGHT`, `BOTTOM`, `CENTER`, `DEFAULT` |
| `BoxAndWhiskerDataLabelPosition` | `LEFT`, `TOP`, `RIGHT`, `BOTTOM`, `DEFAULT` |

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class DataLabels {
    public static void main(String[] args) throws Exception {
        String[] products = { "Laptops", "Tablets", "Phones", "Monitors" };
        double[] units = { 1200, 850, 2100, 640 };
        String[] notes = { "New model", "Discontinued", "Best seller", "Clearance" };
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();
            Slide slide = new Slide(SlideLayoutType.BLANK);
            presentation.getSlides().add(slide);
            Chart chart = new Chart(200, 150, 3600, 1950);
            slide.getShapes().add(chart);
            ChartData data = chart.getData();
            for (int i = 0; i < products.length; i++) {
                data.get("A" + (i + 1)).setTextValue(products[i]);
                data.get("B" + (i + 1)).setNumericValue(units[i]);
                data.get("C" + (i + 1)).setTextValue(notes[i]);
            }
            BarSeries series = new BarSeries();
            series.setArguments(new ChartDataReference("A1", "A4"));
            series.setValues(new ChartDataReference("B1", "B4"));
            chart.getSeries().add(series);
            chart.setLegend(null);

            IBarDataLabels labels = series.getDataLabels();
            labels.setShowValue(true);
            labels.setLabelPosition(BarDataLabelPosition.OUTSIDE_END);
            labels.setSeparator("\n");                       // default ", "
            NumberFormatOptions format = new NumberFormatOptions();
            format.setFormatCode("#,##0");
            labels.setNumberFormat(format);
            TextProperties text = new TextProperties();
            text.setFontSize(16f);
            text.setFill(new SolidFill(Color.getDarkBlue()));
            labels.setTextProperties(text);
            ChartElement box = new ChartElement();           // label fill and border
            box.setFill(new SolidFill(Color.getLightYellow()));
            labels.setProperties(box);

            series.setDataLabelsRange(new ChartDataReference("C1", "C4"));   // text from cells
            labels.setShowDataLabelRange(true);

            BarDataLabel hidden = new BarDataLabel();        // key = zero-based point index
            hidden.setHidden(true);
            labels.setLabel(1, hidden);
            BarDataLabel custom = new BarDataLabel();
            custom.setCustomText(new TextArea("Record: 2,100"));
            custom.setLabelPosition(BarDataLabelPosition.INSIDE_END);
            labels.setLabel(2, custom);

            try (OutputStream output = Files.newOutputStream(Path.of("labels-out.pptx"))) {
                presentation.save(output);
            }
            System.out.println("range shown=" + labels.getShowDataLabelRange() + ", point labels=" + labels.size());   // 4: one per point
        }
    }
}
```
- Content: `setShowValue`, `setShowCategoryName`, `setShowSeriesText`, `setShowLegendKey`, `setShowDataLabelRange`, `setSeparator(String)`; `setShowPercent` on pie and doughnut labels; `setShowBubbleSize` on bubble labels.
- Appearance: `setTextProperties(TextProperties)`, `setProperties(ChartElement)`, `setNumberFormat(NumberFormatOptions)` (`setIsSourceLinked(true)` uses the cell format and ignores the code).
- Leader lines (standard charts): `labels.setShowLeaderLines(true)`, `labels.setLeaderLineProperties(ChartElement)`.
- The label settings object is also a `Map<Integer, DataLabel>`: `setLabel(index, XxxDataLabel)` / `getLabel(index)`, `remove(index)`, `size()`. Point label classes: `BarDataLabel`, `Bar3DDataLabel`, `LineDataLabel`, `Line3DDataLabel`, `AreaDataLabel`, `PieDataLabel`, `DoughnutDataLabel`, `ScatterDataLabel`, `BubbleDataLabel`, `StockDataLabel`, `RadarDataLabel`; point labels add `setCustomText(TextArea)`, `setTextReference(IChartDataReference)`, `setHidden(boolean)`, `setLayout(LayoutOptions)`, and `setLabelPosition` where the series has positions.
- **A point label starts with all content off**: set `setShowValue(true)` (or other content) on it, or it shows nothing. When a series has point labels, PowerPoint ignores view-level content for that series: set content on the series.
- `setDataLabelsRange(ref)` also turns on `setShowDataLabelRange(true)` and **adds one point label per data point to the label map** (4 points: `size()` becomes 4, keys 0..3). Set label content on the series; a point label you replace with `setLabel` loses the cell text unless you call `setShowDataLabelRange(true)` on it. `setDataLabelsRange(null)` removes the cell text.

```java
// ChartEx labels: no view level, no legend key, cell range, hidden, or leader lines
ChartEx chart = new ChartEx(200, 600, 3600, 1600);
slide.getShapes().add(chart);
FunnelSeries funnel = new FunnelSeries();
funnel.setArguments(new ChartStringData(List.of("Leads", "Qualified", "Deals")));
funnel.setValues(new ChartNumericData(List.of(1200.0, 640.0, 85.0)));
chart.getSeries().add(funnel);
funnel.getDataLabels().setShowValue(true);
TextProperties bold = new TextProperties();
bold.setBold(true);
FunnelDataLabel last = new FunnelDataLabel();
last.setShowValue(true);
last.setTextProperties(bold);
funnel.getDataLabels().setLabel(2, last);
```
Line: `lineSeries.getDataLabels().setLabelPosition(LineDataLabelPosition.TOP)`. Pie: `pieLabels.setShowCategoryName(true); pieLabels.setShowPercent(true); pieLabels.setLabelPosition(PieDataLabelPosition.OUTSIDE_END)`. Waterfall: `IWaterfallDataLabels.setLabelPosition(WaterfallDataLabelPosition.OUTSIDE_END)`.

## Error Bars and Trend Lines
Supported on `AreaSeries`, `BarSeries`, `LineSeries`, `ScatterSeries`, `BubbleSeries`, and `StockSeries` (`getErrorBars()`, `setTrendLine(TrendLine)`). Not on pie, radar, 3D, surface series, or ChartEx.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;
import java.util.List;

public class ErrorBarsAndTrendLine {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();
            Slide slide = new Slide(SlideLayoutType.BLANK);
            presentation.getSlides().add(slide);
            Chart chart = new Chart(200, 150, 3600, 1950);
            slide.getShapes().add(chart);

            ScatterSeries series = new ScatterSeries();
            series.setText("Reaction Time");
            series.setArguments(new ChartNumericData(List.of(20.0, 30.0, 40.0, 50.0, 60.0)));
            series.setValues(new ChartNumericData(List.of(48.0, 39.0, 33.0, 25.0, 21.0)));
            chart.getSeries().add(series);

            ErrorBar horizontal = new ErrorBar();
            horizontal.setAxis(ErrorBarAxis.HORIZONTAL);        // X error
            horizontal.setType(ErrorValueType.FIXED_VALUE);
            horizontal.setValue(2);
            horizontal.setShowCap(true);
            series.getErrorBars().add(horizontal);

            ErrorBar vertical = new ErrorBar();
            vertical.setAxis(ErrorBarAxis.VERTICAL);            // Y error, one amount per point
            vertical.setType(ErrorValueType.CUSTOM);
            vertical.setPlus(new ChartNumericData(List.of(6.0, 5.0, 4.0, 4.0, 3.0)));
            vertical.setMinus(new ChartNumericData(List.of(3.0, 3.0, 2.0, 2.0, 2.0)));
            OutlineStyle red = new OutlineStyle();
            red.setFill(new SolidFill(Color.getDarkRed()));
            vertical.setOutlineStyle(red);
            series.getErrorBars().add(vertical);

            TrendLine trend = new TrendLine();
            trend.setType(TrendLineType.LINEAR);
            trend.setName("Trend");                             // legend text; default "Linear (Reaction Time)"
            trend.setForecastForward(10);                       // in X units (periods for category charts)
            trend.setShowEquationLabel(true);
            trend.setShowRSquaredValue(true);
            TrendLineLabel label = new TrendLineLabel();
            TextProperties labelText = new TextProperties();
            labelText.setFontSize(16f);
            labelText.setBold(true);
            label.setTextProperties(labelText);
            trend.setEquationLabel(label);
            OutlineStyle dash = new OutlineStyle();
            dash.setFill(new SolidFill(Color.getOrange()));
            dash.setDashType(LineDashType.DASH);
            trend.setOutlineStyle(dash);
            series.setTrendLine(trend);                         // setTrendLine(null) removes it

            try (OutputStream output = Files.newOutputStream(Path.of("errorbars-out.pptx"))) {
                presentation.save(output);
            }
        }
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("errorbars-out.pptx")))) {
            Chart chart = presentation.getSlides().get(0).getShapes().find(Chart.class, c -> true);
            ScatterSeries series = (ScatterSeries) chart.getSeries().get(0);
            System.out.println("error bars=" + series.getErrorBars().size() + ", trend=" + series.getTrendLine().getType());
        }
    }
}
```
- `ErrorBar` defaults: `ErrorBarAxis.AUTO`, `ErrorBarDirection.BOTH`, `ErrorValueType.FIXED_VALUE`, value `0`, no cap. Directions: `BOTH`, `PLUS`, `MINUS`.
- `ErrorValueType`: `FIXED_VALUE`, `PERCENTAGE` (`setValue(10)` = 10%), `STANDARD_DEVIATION` (`setValue` = multiplier), `STANDARD_ERROR`, `CUSTOM` (`setPlus`/`setMinus` with `ChartNumericData`, `ChartDataReference`, or `ChartDataExpressionReference`).
- **A series holds at most two error bars with different axes.** A second bar with the same axis (including two `AUTO` bars) throws `InvalidOperationException: An error bar for the Auto axis already exists in the collection.` Set `setAxis` on both before adding.
- `TrendLineType`: `LINEAR` (default), `LOGARITHMIC`, `EXPONENTIAL`, `MOVING_AVERAGE` (`setMovingAveragePeriod(int)`), `POLYNOMIAL` (`setPolynomialOrder(int)`), `POWER`. Also `setForecastBackward(double)`, `setIntercept(double)`.
- `TrendLineLabel`: `setTextProperties`, `setNumberFormat`, `setCustomText(TextArea)`, `setTextReference`, `setLayout`.
