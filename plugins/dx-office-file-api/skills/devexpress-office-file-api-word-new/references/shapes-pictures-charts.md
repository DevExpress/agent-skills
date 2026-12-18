# Shapes, Pictures, and Charts

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Insert a picture inline (in a text line) or floating (positioned on the page, text wraps around it)
- Size, crop, position, or replace a picture; add alternative text
- Add a preset shape (rectangle, arrow, star, callout) or a text box with formatted text
- Group shapes, place shapes on a drawing canvas, draw lines and connectors, control z-order
- Add a text or picture watermark to every page (there is no watermark API: use the recipe below)
- Add a column, bar, line, pie, combo, or 3D chart, or a waterfall, funnel, treemap, or other Office 2016 chart
- Find, copy, modify, or remove shapes and charts in an existing document

## Concept

A drawing object is an inline element: it lives in `Paragraph.InlineElements` of the body, a table cell, a header, a footer, or a text box. All drawing classes derive from `ShapeBase` (namespace `DevExpress.Docs.Word`):

```
ShapeBase                 Name, Title, AlternativeText, Decorative, Hidden, Width, Height, Size,
│                         LockAspectRatio, RotationAngle, FlipType, Effects, Anchor, Clone()
├── StyledShapeBase       Style (theme-based ShapeStyle)
│   ├── Shape             Geometry (ShapeType), Fill, Outline, Content (text box)
│   ├── PictureShape      Image, OriginalSize, CropLeft/Top/Right/Bottom, Fill, Outline
│   └── ConnectorShape    Type (ConnectorShapeType), Outline
├── ContainerShapeBase    Shapes (ShapeCollection)
│   ├── GroupShape        Fill
│   └── CanvasShape       Fill, Outline
├── ChartShape            standard charts (bar, line, pie, area, scatter, 3D, ...)
└── ChartExShape          Office 2016 charts (waterfall, funnel, treemap, sunburst, ...)
```

Units: sizes, offsets, and outline widths are document units (1/300 inch; 300 = 1 inch). Angles are degrees. `ShapeBase.Anchor` sets the layout: `InlineAnchor` (default; the shape moves with text like a character) or `FloatingAnchor` (positioned relative to the page, margin, column, or paragraph; text wraps around it, or it sits behind or in front of text).

Namespaces: `DevExpress.Docs.Word` (shape classes, anchors, positions), `DevExpress.Docs.Office` (`ShapeType`, `SolidFill`, `NoFill`, `LineStyle`, `OutlineStyle`, `FlipType`, and the whole chart model: series, views, axes, titles, legends), `DevExpress.Docs` (`OfficeColor`, `OfficeImage`), `DevExpress.Drawing` (`DXImage`), `System.Drawing` (`Color`, `SizeF`, `RectangleF`). Two type names exist in both `DevExpress.Docs.Office` and `DevExpress.Docs.Word`: `ConnectorShapeType` and `TextFont`. Add an alias (`using ConnectorShapeType = DevExpress.Docs.Word.ConnectorShapeType;`) when you use them, or you get error CS0104.

Legacy RichEditDocumentServer members that do **not** exist here: `Document.Images`, `Document.Shapes`, `Shapes.InsertPicture`, `Shapes.InsertTextBox`, `Shapes.InsertChart`, `DocumentImageSource`, `Shape.TextBox.Document`, `Shape.TextWrapping`, `Shape.ZOrder`, any watermark manager. See [migration.md](migration.md).

## Insert Pictures

`new PictureShape(DXImage)` (or `new PictureShape(OfficeImageBase)`) creates a picture. Add it to `Paragraph.InlineElements`, or call `fragment.Add(inline)` (appends to the last paragraph of the body, header, or text box) or `fragment.Insert(position, inline)`.

```csharp
using System;
using System.Drawing;
using System.IO;
using System.Linq;
using DevExpress.Docs;
using DevExpress.Docs.Word;
using DevExpress.Drawing;

using var document = new WordDocument();
DXImage logo;
using (FileStream imageStream = File.OpenRead("Logo.png"))
    logo = DXImage.FromStream(imageStream);   // the image is read here; the stream can be closed

// 1) Inline picture inside a text line; no size: it gets the image size when added
Paragraph line = document.Body.AddParagraph("Company: ");
var inlinePicture = new PictureShape(logo) { Name = "Logo", AlternativeText = "Company logo" };
line.InlineElements.Add(inlinePicture);
line.InlineElements.AddText(" Contoso Ltd.");
SizeF original = inlinePicture.OriginalSize;   // valid after the picture is in the document
inlinePicture.Size = new SizeF(300, 300 * original.Height / original.Width);   // 1 inch wide, keep ratio

// 2) Explicit size and cropping (percent from each edge; the visible size shrinks to 450 x 300)
document.Body.AddParagraph().InlineElements.Add(new PictureShape(logo) { Size = new SizeF(600, 300), CropRight = 25 });

// 3) Floating picture: right margin edge, top of the paragraph, text wraps on the left
Paragraph article = document.Body.AddParagraph(string.Concat(Enumerable.Repeat("Text wraps around the picture. ", 15)));
var floating = new PictureShape(logo) {
    Size = new SizeF(450, 450),
    Anchor = new FloatingAnchor {
        Wrapping = TextWrapType.Square,
        WrappingSide = TextWrapSide.Left,
        HorizontalPosition = new ShapeAlignedHorizontalPosition(ShapeHorizontalAlignment.Right, ShapeRelativeHorizontalPosition.Margin),
        VerticalPosition = new ShapeAbsoluteOffsetVerticalPosition(0, ShapeRelativeVerticalPosition.Paragraph)
    }
};
article.InlineElements.Insert(0, floating);

// Replace the image of an existing picture: the picture keeps its size and position
DXImage newLogo;
using (FileStream imageStream = File.OpenRead("NewLogo.png"))
    newLogo = DXImage.FromStream(imageStream);
foreach (Paragraph paragraph in document.Body.OfType<Paragraph>())
    foreach (PictureShape picture in paragraph.InlineElements.OfType<PictureShape>().Where(p => p.Name == "Logo"))
        picture.Image = new OfficeImage(newLogo);

using FileStream output = File.Create("Pictures.docx");
document.Save(output, DocumentFormat.Docx);
Console.WriteLine($"Image size: {original.Width} x {original.Height} document units");
```

`PictureShape` members: `Image` (`OfficeImageBase`; an embedded image is an `OfficeImage` with a `DXImage` property, a linked image is another type), `OriginalSize` (image size in document units), `CropLeft`, `CropTop`, `CropRight`, `CropBottom` (percent; negative values add space), `Fill`, `Outline`. To save pictures to files, check `picture.Image is OfficeImage image` and call `image.DXImage.Save(path, DXImageFormat.Png)`.

## Floating Position and Text Wrapping

| `FloatingAnchor` member | Values |
|---|---|
| `HorizontalPosition` | `ShapeAbsoluteOffsetHorizontalPosition(offset, relativeTo)`, `ShapeAlignedHorizontalPosition(ShapeHorizontalAlignment.Left/Center/Right/Inside/Outside, relativeTo)`, `ShapeRelativeOffsetHorizontalPosition(percent, relativeTo)` |
| `VerticalPosition` | `ShapeAbsoluteOffsetVerticalPosition`, `ShapeAlignedVerticalPosition(ShapeVerticalAlignment.Top/Center/Bottom/Inside/Outside, relativeTo)`, `ShapeRelativeOffsetVerticalPosition` |
| `relativeTo` (horizontal) | `ShapeRelativeHorizontalPosition.Page`, `Margin`, `Column`, `Character`, `LeftMargin`, `RightMargin`, `InsideMargin`, `OutsideMargin` |
| `relativeTo` (vertical) | `ShapeRelativeVerticalPosition.Page`, `Margin`, `Paragraph`, `Line`, `TopMargin`, `BottomMargin`, `InsideMargin`, `OutsideMargin` |
| `Wrapping` (`TextWrapType`) | `Square`, `Tight`, `Through`, `TopAndBottom`, `BehindText`, `InFrontOfText` |
| `WrappingSide` (`TextWrapSide`) | `Both`, `Left`, `Right`, `Largest` |
| `Margins` (`ShapeMargins`) | `Left`, `Top`, `Right`, `Bottom`: distance from the text, document units |
| `ZOrder` | Overlap order of floating shapes: the higher value is drawn on top |
| `AllowOverlap`, `LayoutInCell`, `LockAnchor` | Overlap with other floating objects, layout inside a table cell, keep the anchor paragraph fixed |

`shape.Anchor.Type` returns `ShapeAnchorType.Inline` or `Floating`. To make a floating shape inline again, assign `new InlineAnchor()`.

## Shapes and Text Boxes

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Paragraph paragraph = document.Body.AddParagraph("Status: ");

// Preset geometry, fill, outline (Width in document units), rotation, flip
paragraph.InlineElements.Add(new Shape(ShapeType.RightArrow) {
    Size = new SizeF(600, 300),
    Fill = new SolidFill(Color.Orange),
    Outline = new LineStyle { Fill = new SolidFill(Color.DarkOrange), Width = 6 },
    RotationAngle = 30,               // degrees, clockwise; -45 and 315 give the same result
    FlipType = FlipType.Horizontal
});

// Text box: assign ShapeTextBoxContent, then add paragraphs (also tables, fields, inline pictures)
var box = new Shape(ShapeType.RoundedRectangle) {
    Size = new SizeF(1200, 450),      // a text box does not grow with its text: size it to fit
    Fill = new SolidFill(Color.AliceBlue),
    Outline = new LineStyle { Fill = new SolidFill(Color.SteelBlue), Width = 6 },
    Content = new ShapeTextBoxContent()
};
Paragraph heading = box.Content.AddParagraph();
heading.Properties.Alignment = ParagraphAlignment.Center;
heading.InlineElements.Add(new TextFragment("Q3 Revenue",
    new CharacterProperties { Bold = true, FontSize = 16, ForeColor = new OfficeColor(Color.Navy) }));
box.Content.AddParagraph().InlineElements.Add(new TextFragment("Up 12% year over year",
    new CharacterProperties { ForeColor = new OfficeColor(Color.Black) }));
document.Body.AddParagraph().InlineElements.Add(box);

// Change the geometry of an existing shape
if (box.Geometry == ShapeType.RoundedRectangle)
    box.Geometry = ShapeType.Rectangle;

using FileStream output = File.Create("Shapes.docx");
document.Save(output, DocumentFormat.Docx);
```

`ShapeType` is a struct with static presets (`Rectangle`, `RoundedRectangle`, `Oval`, `Triangle`, `Star5`, `RightArrow`, `Heart`, `Cloud`, `FlowChartProcess`, `RoundedRectangularCallout`, `CloudCallout`, and more): use `ShapeType.Oval`, not a number. Fills: `SolidFill`, `GradientFill`, `PatternFill`, `PictureFill`, `GroupFill`, `NoFill`. Effects: `Effects = new ShapeEffectProperties { OuterShadow = new OuterShadowEffect { ... } }`.

A new `Shape` uses the default theme style: a dark outline and **white** text. Set `Outline` and `CharacterProperties.ForeColor` explicitly when the fill is light, and `Outline = new LineStyle { Fill = new NoFill() }` to remove the border. Text box content is a `DocumentFragment`: `AddParagraph`, `Add`, `InsertText`, `FindText`, `ReplaceText`, and `GetText()` work as in the body (see [formatting-and-styles.md](formatting-and-styles.md) for character formatting).

## Groups, Canvases, Connectors, and Z-Order

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
// ConnectorShapeType exists in DevExpress.Docs.Office and DevExpress.Docs.Word
using ConnectorShapeType = DevExpress.Docs.Word.ConnectorShapeType;

using var document = new WordDocument();

// Group: bounds are relative to the group's top-left corner; resizing the group scales the members
var group = new GroupShape();
group.Shapes.Add(new Shape(ShapeType.Rectangle) { Fill = new SolidFill(Color.Tomato) }, new RectangleF(0, 0, 600, 300));
group.Shapes.Add(new Shape(ShapeType.RightArrow) { Fill = new SolidFill(Color.Gray) }, new RectangleF(650, 75, 300, 150));
group.Shapes.Add(new Shape(ShapeType.Rectangle) { Fill = new SolidFill(Color.SeaGreen) }, new RectangleF(1000, 0, 600, 300));
document.Body.AddParagraph().InlineElements.Add(group);   // group.Size = content extent: 1600 x 300

// Canvas: fixed size and border; resizing the canvas does not scale its shapes
var canvas = new CanvasShape {
    Size = new SizeF(1800, 900),
    Fill = new SolidFill(Color.WhiteSmoke),
    Outline = new OutlineStyle { Fill = new SolidFill(Color.Gray), Width = 3 }
};
canvas.Shapes.Add(new Shape(ShapeType.Rectangle), new RectangleF(150, 300, 450, 300));
canvas.Shapes.Add(new Shape(ShapeType.Rectangle), new RectangleF(1200, 450, 450, 300));
var connector = new ConnectorShape(ConnectorShapeType.ElbowWithHandle) {
    Outline = new LineStyle { Fill = new SolidFill(Color.DimGray), Width = 6, EndArrowType = ArrowType.TriangleArrow }
};
canvas.Shapes.Add(connector, new RectangleF(600, 450, 600, 150));   // the box the line spans
document.Body.AddParagraph().InlineElements.Add(canvas);

// Z-order of overlapping floating shapes: the higher FloatingAnchor.ZOrder is on top
Paragraph host = document.Body.AddParagraph("Overlapping shapes");
host.InlineElements.Add(Floating(ShapeType.Rectangle, Color.CornflowerBlue, 600, 100, zOrder: 1));
host.InlineElements.Add(Floating(ShapeType.Oval, Color.Crimson, 900, 250, zOrder: 2));   // over the rectangle

using FileStream output = File.Create("Groups.docx");
document.Save(output, DocumentFormat.Docx);

static Shape Floating(ShapeType type, Color color, float x, float y, int zOrder) => new Shape(type) {
    Size = new SizeF(600, 400),
    Fill = new SolidFill(color),
    Anchor = new FloatingAnchor {
        Wrapping = TextWrapType.InFrontOfText,
        ZOrder = zOrder,
        HorizontalPosition = new ShapeAbsoluteOffsetHorizontalPosition(x, ShapeRelativeHorizontalPosition.Margin),
        VerticalPosition = new ShapeAbsoluteOffsetVerticalPosition(y, ShapeRelativeVerticalPosition.Paragraph)
    }
};
```

| `ShapeCollection` member (`GroupShape.Shapes`, `CanvasShape.Shapes`) | Purpose |
|---|---|
| `Add(shape, RectangleF bounds)`, `Add(shape, PointF offset)`, `Insert(index, shape, bounds/offset)` | Add a member at a position (offset keeps the shape size) |
| `GetOffset(shape)`, `SetOffset(shape, offset)`, `GetBounds(shape)`, `GetContentExtent()` | Read or move members; extent = area the members occupy |
| `Remove`, `RemoveAt`, indexer, `Count` | Collection operations |

`ConnectorShapeType`: `Line`, `Straight`, `Elbow`, `ElbowWithHandle`, `ElbowWith2Handles`, `ElbowWith3Handles`, `Curved`, `CurvedWithHandle`, ... A standalone line is `new ConnectorShape { Size = new SizeF(1200, 0), Outline = ... }` added to a paragraph.

## Find, Copy, and Remove Shapes

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using FileStream input = File.OpenRead("Groups.docx");
using var document = new WordDocument(input);

foreach (Paragraph paragraph in GetParagraphs(document.Body).ToList()) {
    foreach (ShapeBase shape in paragraph.InlineElements.OfType<ShapeBase>().ToList()) {
        Console.WriteLine($"{shape.Name}: {shape.GetType().Name}, {shape.Anchor.Type}, {shape.Size}");
        if (shape is CanvasShape)
            paragraph.InlineElements.Remove(shape);                          // remove
        else if (shape is GroupShape)
            document.Body.AddParagraph().InlineElements.Add(shape.Clone());  // copy, members included
    }
}

using FileStream output = File.Create("GroupsEdited.docx");
document.Save(output, DocumentFormat.Docx);

// Body, table cells, and nested tables only. For every shape in the document (headers, footers, comments,
// text boxes), use GetAllParagraphs from text-and-paragraphs.md ("Every Paragraph of the Document").
static IEnumerable<Paragraph> GetParagraphs(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph)
            yield return paragraph;
        else if (block is Table table)
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Paragraph cellParagraph in GetParagraphs(cell.Content))
                        yield return cellParagraph;
    }
}
```

Group and canvas members are in `container.Shapes`, not in `Paragraph.InlineElements`: recurse into `ContainerShapeBase.Shapes` to find nested pictures, and remove a member with `container.Shapes.Remove(shape)`. If a shape has no name, the API generates one (`Rectangle 1`, `Picture 2`, `Object 3`, ...) when you add it to the document.

## Watermark Recipe

The API has no watermark property. Build one from a floating shape behind text in the page header: header content repeats on every page of a section. Put a copy in **every section** and **every header type in use**: `Odd` always, `First` when `section.DifferentFirstPage`, `Even` when `document.DifferentOddEvenPages`. A section without its own header shows no header in the PDF output, so do not rely on inheritance from the previous section.

```csharp
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using DevExpress.Drawing;

using FileStream input = File.OpenRead("Report.docx");
using var document = new WordDocument(input);

AddWatermark(document, CreateTextWatermark("CONFIDENTIAL"));
// Picture variant: AddWatermark(document, CreatePictureWatermark("Stamp.png"));

using FileStream output = File.Create("Report_Watermarked.pdf");
document.ExportToPdf(output);

// Transparent rectangle with large light-gray text, rotated, behind text, centered on the page
static Shape CreateTextWatermark(string text) {
    var shape = new Shape(ShapeType.Rectangle) {
        Name = "Watermark",
        Size = new SizeF(2400, 600),              // 8 x 2 inches: wide enough for the text
        RotationAngle = -45,                       // counterclockwise diagonal (same as 315)
        Fill = new NoFill(),
        Outline = new LineStyle { Fill = new NoFill() },
        Content = new ShapeTextBoxContent(),
        Anchor = CenteredBehindText()
    };
    Paragraph line = shape.Content.AddParagraph();
    line.Properties.Alignment = ParagraphAlignment.Center;
    line.InlineElements.Add(new TextFragment(text,
        new CharacterProperties { FontSize = 66, Bold = true, ForeColor = new OfficeColor(Color.LightGray) }));
    return shape;
}

// Use a pale image: there is no washout or transparency setting for pictures
static PictureShape CreatePictureWatermark(string imagePath) {
    using FileStream imageStream = File.OpenRead(imagePath);
    return new PictureShape(DXImage.FromStream(imageStream)) {
        Name = "Watermark",
        Size = new SizeF(1500, 1500),              // set it: OriginalSize is 0 until the picture is added
        Anchor = CenteredBehindText()
    };
}

static FloatingAnchor CenteredBehindText() => new FloatingAnchor {
    Wrapping = TextWrapType.BehindText,
    HorizontalPosition = new ShapeAlignedHorizontalPosition(ShapeHorizontalAlignment.Center, ShapeRelativeHorizontalPosition.Page),
    VerticalPosition = new ShapeAlignedVerticalPosition(ShapeVerticalAlignment.Center, ShapeRelativeVerticalPosition.Page)
};

static void AddWatermark(WordDocument document, ShapeBase template) {
    var processed = new HashSet<Header>();    // a loaded section that links to the previous header returns the same object
    foreach (Section section in document.Sections) {
        var types = new List<HeaderFooterType> { HeaderFooterType.Odd };
        if (section.DifferentFirstPage) types.Add(HeaderFooterType.First);
        if (document.DifferentOddEvenPages) types.Add(HeaderFooterType.Even);
        foreach (HeaderFooterType type in types) {
            Header header = section.Headers[type];           // null if the section has no such header
            if (header == null) {
                header = new Header();
                section.Headers[type] = header;
            }
            if (!processed.Add(header))
                continue;                                    // already has the watermark
            Paragraph target = header.OfType<Paragraph>().FirstOrDefault() ?? header.AddParagraph();
            target.InlineElements.Add(template.Clone());     // one instance per header
        }
    }
}
```

To remove the watermark, find shapes named `Watermark` in the header paragraphs and remove them. See [sections-headers-footers.md](sections-headers-footers.md) and [export-pdf.md](export-pdf.md).

## Charts

`ChartShape` (standard types) and `ChartExShape` (Office 2016 types) are shapes: add them to `Paragraph.InlineElements`; inline and floating anchors work as for pictures. The **series class** sets the chart type (`BarSeries` = column/bar, `LineSeries`, `PieSeries`, `Bar3DSeries`, `WaterfallSeries`, ...). Adding a series to a `ChartShape` creates the matching view in `chart.Views` (for example, `BarChartView`) and the axes. The chart model types are in `DevExpress.Docs.Office`, shared with the Spreadsheet and Presentation APIs.

If the chart `Width` or `Height` is `0` when you add the chart to a document, the chart becomes 6 x 3.5 inches (1800 x 1050 document units). Set `Size` to change it.

Chart data lives inside the chart, in an embedded workbook saved with the document:

| Data source | Example | Notes |
|---|---|---|
| Literal arrays | `Arguments = new ChartStringData(new[] { "Q1", "Q2" })`, `Values = new ChartNumericData(new double[] { 12, 15.5 })` | Short. Fine for `ChartShape`. A `ChartExShape` with literal data renders an **empty** plot in PDF export. |
| Embedded data cells | `chart.Data["B2"].NumericValue = 42000;` and `Values = new ChartDataExpressionReference("Sheet1!$B$2:$B$5")` | Required for `ChartExShape` PDF output; Word users can edit the data. |

`chart.Data[cellReference]` (first worksheet, named `Sheet1`) and `chart.Data[sheetIndex, cellReference]` return a `ChartCellValue`: set `TextValue`, `NumericValue`, `DateTimeValue`, or `BooleanValue` (also `NumberFormat`, `IsText`, `IsNumeric`). `chart.Data[new ChartDataReference("B2", "B5")]` returns the cells of a range.

### Column Chart Bound to Data Cells

```csharp
using System.Drawing;
using System.IO;
using System.Linq;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph("Revenue by month");

var chart = new ChartShape { Name = "Sales chart", Size = new SizeF(1800, 900) };   // 6 x 3 inches

// Embedded workbook: A1:C5
string[] months = { "Jan", "Feb", "Mar", "Apr" };
double[] revenue = { 42000, 48500, 51200, 57800 };
double[] target = { 45000, 47000, 50000, 55000 };
chart.Data["A1"].TextValue = "Month";
chart.Data["B1"].TextValue = "Revenue";
chart.Data["C1"].TextValue = "Target";
for (int i = 0; i < months.Length; i++) {
    chart.Data[$"A{i + 2}"].TextValue = months[i];
    chart.Data[$"B{i + 2}"].NumericValue = revenue[i];
    chart.Data[$"C{i + 2}"].NumericValue = target[i];
}

// One series per data column; TextReference = series name from a cell (or Text = "literal")
foreach (string column in new[] { "B", "C" })
    chart.Series.Add(new BarSeries {
        TextReference = new ChartDataExpressionReference($"Sheet1!${column}$1"),
        Arguments = new ChartDataExpressionReference("Sheet1!$A$2:$A$5"),
        Values = new ChartDataExpressionReference($"Sheet1!${column}$2:${column}$5")
    });

// View settings (the view exists after the first series is added)
BarChartView columns = chart.Views.OfType<BarChartView>().First();
columns.BarDirection = BarChartDirection.Column;     // Bar = horizontal bars
columns.BarGrouping = BarChartGrouping.Clustered;    // default is Standard; also Stacked, PercentStacked
columns.DataLabels.ShowValue = true;                 // view level: all bar series
columns.DataLabels.LabelPosition = BarDataLabelPosition.OutsideEnd;
columns.DataLabels.NumberFormat = new NumberFormatOptions { FormatCode = "#,##0", IsSourceLinked = false };

// Title, legend, axes, style
chart.ChartTitle = new ChartTitle(new TextArea("Revenue vs. Target"));
chart.Legend = new Legend { Position = LegendPositionType.Bottom };   // null hides the legend
chart.ArgumentAxis.Title = new ChartTitleOptions("Month");
chart.ValueAxis.Title = new ChartTitleOptions("USD");
chart.ValueAxis.Scaling.Min = 0;
chart.ValueAxis.NumberFormat = new NumberFormatOptions { FormatCode = "#,##0", IsSourceLinked = false };
chart.ValueAxis.MajorGridlines = new ChartLineOptions {
    OutlineStyle = new OutlineStyle { Fill = new SolidFill(Color.LightGray) }
};
chart.Style = ChartStyle.Accent1;

// Highlight one data point (zero-based index 3 = Apr)
((BarSeries)chart.Series[0]).CustomDataPoints.Add(3, new DataPoint { Fill = new SolidFill(Color.Orange) });

document.Body.AddParagraph().InlineElements.Add(chart);

using (FileStream output = File.Create("Sales.docx"))
    document.Save(output, DocumentFormat.Docx);
using (FileStream pdf = File.Create("Sales.pdf"))
    document.ExportToPdf(pdf);                        // the chart is rendered in the PDF
```

Chart-level appearance: `chart.Fill`, `chart.OutlineStyle` (chart area border), `chart.PlotArea.Fill`, `chart.TextProperties` (font for all chart text), `chart.DataTable`, `chart.Options`. Series-level labels (`series.DataLabels`) override view labels; a label for one point: `series.DataLabels.Add(3, new BarDataLabel { ShowValue = true })`.

### Combo and 3D Charts (Literal Data)

```csharp
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();

// Combo: columns on the primary axes, a line on the secondary axes
var months = new ChartStringData(new[] { "Jan", "Feb", "Mar", "Apr" });
var combo = new ChartShape();
combo.Series.Add(new BarSeries { Text = "Revenue", Arguments = months, Values = new ChartNumericData(new double[] { 42000, 48500, 51200, 57800 }) });
combo.Series.Add(new LineSeries {
    Text = "Margin",
    Arguments = months,
    Values = new ChartNumericData(new double[] { 0.18, 0.21, 0.19, 0.24 }),
    AxisGroup = ChartAxisGroupType.Secondary          // creates SecondaryArgumentAxis / SecondaryValueAxis
});
combo.SecondaryArgumentAxis.Visible = false;
combo.SecondaryValueAxis.CrossType = AxisCrossType.Max;   // value axis on the right (in Word)
combo.SecondaryValueAxis.MajorGridlines = null;
combo.SecondaryValueAxis.NumberFormat = new NumberFormatOptions { FormatCode = "0%", IsSourceLinked = false };
combo.ChartTitle = new ChartTitle(new TextArea("Revenue and Margin"));
document.Body.AddParagraph().InlineElements.Add(combo);

// 3D columns: View3D rotation and the series (depth) axis
var quarters = new ChartStringData(new[] { "Q1", "Q2", "Q3", "Q4" });
var columns3D = new ChartShape();
columns3D.Series.Add(new Bar3DSeries { Text = "2025", Arguments = quarters, Values = new ChartNumericData(new double[] { 12, 15.5, 14, 18 }) });
columns3D.Series.Add(new Bar3DSeries { Text = "2026", Arguments = quarters, Values = new ChartNumericData(new double[] { 14, 16, 17.5, 21 }) });
columns3D.View3D.XRotation = 20;
columns3D.View3D.YRotation = 30;
columns3D.SeriesAxis.Title = new ChartTitleOptions("Year");
document.Body.AddParagraph().InlineElements.Add(columns3D);

using FileStream output = File.Create("Charts.pdf");
document.ExportToPdf(output);
```

The PDF renderer draws the secondary value axis on the left next to the primary axis, even with `CrossType = Max`; Word shows it on the right. A pie chart: add a `PieSeries`, then set `chart.Views.OfType<PieChartView>().First().DataLabels.ShowPercent = true`; it has no axes (`ArgumentAxis` is `null`).

Series in one axis group must use compatible axes: adding a `ScatterSeries` next to a `BarSeries` in the primary group throws `InvalidOperationException` ("Views with incompatible axis types cannot share an axis group"). `series.ConvertTo(ChartType.Line)` returns a new series: remove the old one and add the new one.

| Series class | View class | Notes |
|---|---|---|
| `BarSeries` / `Bar3DSeries` | `BarChartView` / `Bar3DChartView` | Column vs. bar and clustered vs. stacked are view settings |
| `LineSeries` / `Line3DSeries`, `AreaSeries` / `Area3DSeries` | `LineChartView`, `AreaChartView`, ... | |
| `PieSeries` / `Pie3DSeries` / `DoughnutSeries`, `ChartOfPieSeries` | `PieChartView`, ... | No axes |
| `ScatterSeries`, `BubbleSeries`, `StockSeries`, `RadarSeries`, `SurfaceSeries` | matching `...ChartView` | Not combinable with category-axis series in one group |

### Office 2016 Charts (ChartExShape)

Series classes: `WaterfallSeries`, `FunnelSeries`, `HistogramSeries`, `ParetoSeries`, `BoxAndWhiskerSeries`, `TreemapSeries`, `SunburstSeries`, `MapSeries`. Bind them to data cells.

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();

// Waterfall: data in A1:B4 of the embedded workbook; the last point is a total
var waterfall = new ChartExShape { Size = new SizeF(1800, 900) };
string[] items = { "Revenue", "Costs", "Taxes", "Net Profit" };
double[] amounts = { 500, -320, -60, 120 };
for (int i = 0; i < items.Length; i++) {
    waterfall.Data[$"A{i + 1}"].TextValue = items[i];
    waterfall.Data[$"B{i + 1}"].NumericValue = amounts[i];
}
var steps = new WaterfallSeries {
    Text = "Profit",                                    // ChartEx series take a literal name
    Arguments = new ChartDataExpressionReference("Sheet1!$A$1:$A$4"),
    Values = new ChartDataExpressionReference("Sheet1!$B$1:$B$4")
};
steps.SubtotalDataPoints.Add(3);
waterfall.Series.Add(steps);
waterfall.ChartTitle = new ChartTitleEx(new TextArea("Profit Breakdown"));   // ChartTitleEx, not ChartTitle
waterfall.Legend = null;                                                      // LegendEx when shown
waterfall.Style = ChartExStyle.Style5;
waterfall.ColorPalette = ChartColorPalette.Colorful3;
document.Body.AddParagraph().InlineElements.Add(waterfall);

// Treemap: parent categories in column A, child categories in column B, values in column C
var treemap = new ChartExShape { Size = new SizeF(1800, 900) };
string[] parents = { "Hardware", "Hardware", "Software", "Software" };
string[] children = { "Laptops", "Monitors", "Licenses", "Support" };
double[] sales = { 120, 45, 80, 30 };
for (int i = 0; i < parents.Length; i++) {
    treemap.Data[$"A{i + 1}"].TextValue = parents[i];
    treemap.Data[$"B{i + 1}"].TextValue = children[i];
    treemap.Data[$"C{i + 1}"].NumericValue = sales[i];
}
treemap.Series.Add(new TreemapSeries {
    Text = "Sales",
    Arguments = new ChartDataExpressionReference("Sheet1!$A$1:$B$4"),   // multi-column range = hierarchy
    Values = new ChartDataExpressionReference("Sheet1!$C$1:$C$4")
});
document.Body.AddParagraph().InlineElements.Add(treemap);

using FileStream output = File.Create("ChartEx.pdf");
document.ExportToPdf(output);
```

`ChartExShape` has `ArgumentAxis` (`CategoryAxisEx`), `ValueAxis`, `SecondaryValueAxis` (`ValueAxisEx`), `ChartTitle` (`ChartTitleEx`), `Legend` (`LegendEx`), `Style` (`ChartExStyle`), `ColorPalette`, `PlotArea`, `Fill`, `OutlineStyle`, `Data`; no `Views`, `View3D`, `DataTable`, or `TextProperties`. Per-point settings: `series.CustomDataPoints` with `DataPointEx`; labels: `series.DataLabels`.

### Modify Charts in an Existing Document

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using FileStream input = File.OpenRead("Sales.docx");
using var document = new WordDocument(input);

foreach (Paragraph paragraph in document.Body.OfType<Paragraph>()) {
    foreach (ChartShape chart in paragraph.InlineElements.OfType<ChartShape>()) {   // OfType<ChartExShape>() for ChartEx
        chart.Legend = new Legend { Position = LegendPositionType.Top };
        chart.Style = ChartStyle.GrayOutline;
        if (chart.Name == "Sales chart")
            chart.Data["B5"].NumericValue = 61000;      // series bound to B2:B5 show the new value
    }
}

using FileStream output = File.Create("Sales_Updated.pdf");
document.ExportToPdf(output);
```

To delete a chart, call `paragraph.InlineElements.Remove(chart)`. To copy it, add `chart.Clone()`: the copy has its own data cells.

## Gotchas

- An element can be in a document only once: adding the same shape, picture, or chart a second time throws `InvalidOperationException` ("A document element can occur only once in a document fragment"). Add `shape.Clone()` for each copy (watermarks in several headers, repeated logos).
- One `FloatingAnchor` instance assigned to two shapes is shared: changing it moves both. Assign `anchor.Clone()` to the second shape.
- `PictureShape.Size` and `OriginalSize` are `0 x 0` until the picture is added to a paragraph. Without an explicit size, the picture gets the image size at that moment.
- `LockAspectRatio = true` does not rescale the other dimension when you set `Width` or `Height` in code. Compute both from `OriginalSize` and set `Size`.
- Cropping reduces the displayed size (25% from the right of a 600-unit-wide picture leaves 450 units); the image scale stays the same.
- `RotationAngle` is in degrees, clockwise; the value is stored as given (`-45` stays `-45`, `400` is not normalized). `-45` and `315` render the same.
- A new `Shape` has a dark outline and white text from the default theme style. Set `Outline` (or `LineStyle` with `NoFill`) and `CharacterProperties.ForeColor`. A text box does not grow to fit its text: size it yourself.
- The higher `FloatingAnchor.ZOrder` is drawn on top, regardless of the order in which shapes were added. There are no `BringToFront`/`SendToBack` methods.
- A new section has no headers: `section.Headers[type]` returns `null` until you assign `new Header()`, and its pages show no header in the PDF output even if the previous section has one.
- `ChartExShape` with literal data (`ChartStringData`/`ChartNumericData`) saves to DOCX but renders an empty plot in PDF export. Put the data in `chart.Data` cells and bind with `ChartDataExpressionReference`.
- `chart.Views` is empty and the axes are `null` until you add the first series; configure views and axes after that. Find views by type (`Views.OfType<BarChartView>()`), not by index.
- A new `BarSeries` produces columns with `BarGrouping = Standard`: set `Clustered` (or `Stacked`) explicitly. Series without `Text`/`TextReference` appear as "Series 1", "Series 2" in the legend.
- `ConnectorShapeType` and `TextFont` exist in both `DevExpress.Docs.Office` and `DevExpress.Docs.Word`: alias the one you need.
- No API renders a shape or chart to an image, and there is no built-in watermark, SmartArt, or WordArt object. PDF output options: [export-pdf.md](export-pdf.md); copying content with shapes between documents: [extract-and-copy.md](extract-and-copy.md).
