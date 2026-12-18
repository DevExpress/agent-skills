# Shapes and Images — Word Processing Document API

## When to Use This Reference

Use this when you need to insert shapes, pictures, or text boxes into a Word document, group shapes, add charts, or control how drawing objects are positioned and sized.

## Access Drawing Objects

All drawing objects (shapes, pictures, text boxes, charts) live in `Document.Shapes` (`ShapeCollection`). Use `Shape.Type` to distinguish between them.

```csharp
using DevExpress.XtraRichEdit.API.Native;

foreach (Shape s in doc.Shapes)
{
    Console.WriteLine($"Type: {s.Type}, Name: {s.Name}");
}
```

## Insert a Shape

Use `ShapeCollection.InsertShape` with a `ShapeGeometryPreset` value. Pass a `RectangleF` to set the initial position and size (units match `Document.Unit`).

```csharp
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;
using System.Drawing;

using (var server = new RichEditDocumentServer())
{
    Document document = server.Document;
    document.Unit = DevExpress.Office.DocumentUnit.Inch;

    // Insert a rectangle at (1.5", 1") with size 2" x 1.5"
    Shape rectangle = document.Shapes.InsertShape(
        document.Range.Start,
        ShapeGeometryPreset.Rectangle,
        new RectangleF(1.5f, 1f, 2f, 1.5f));

    // Fill and border
    rectangle.Fill.SetSolidFill(Color.FromArgb(0xFF, 0xEE, 0xAD));
    rectangle.Line.Color = Color.FromArgb(0x4D, 0x64, 0x8D);
    rectangle.Line.Thickness = 6;

    server.SaveDocument("output.docx", DocumentFormat.Docx);
}
```

## Insert a Picture

```csharp
using DevExpress.XtraRichEdit.API.Native;
using System.Drawing;

// Insert a picture from a file
Shape picture = document.Shapes.InsertPicture(
    document.Range.Start,
    DocumentImageSource.FromFile("Dog.png"));

// Optional: round the corners
picture.PictureFormat.Preset = ShapeGeometryPreset.RoundedRectangle;
picture.Line.Color = Color.Black;
picture.Line.Thickness = 3;

// Align within the page
picture.VerticalAlignment = ShapeVerticalAlignment.Top;
picture.HorizontalAlignment = ShapeHorizontalAlignment.Center;
```

Scale all pictures in a document:

```csharp
foreach (Shape s in document.Shapes)
{
    if (s.Type == ShapeType.Picture)
    {
        s.ScaleX = 0.8f;
        s.ScaleY = 0.8f;
    }
}
```

## Insert a Text Box

```csharp
using DevExpress.XtraRichEdit.API.Native;
using System.Drawing;

document.Unit = DevExpress.Office.DocumentUnit.Inch;

// Create a text box at (1.5", 1") with size 1.5" x 0.5"
Shape myTextBox = document.Shapes.InsertTextBox(
    document.Range.Start,
    new RectangleF(1.5f, 1f, 1.5f, 0.5f));

myTextBox.Fill.Color = Color.WhiteSmoke;
myTextBox.Line.Color = Color.Black;
myTextBox.Line.Thickness = 1;

// Access and populate the text box content
SubDocument textBoxDocument = myTextBox.ShapeFormat.TextBox.Document;
textBoxDocument.AppendText("Text box");
CharacterProperties cp = textBoxDocument.BeginUpdateCharacters(textBoxDocument.Range.Start, 4);
cp.ForeColor = Color.Orange;
cp.FontSize = 24;
textBoxDocument.EndUpdateCharacters(cp);
```

Identify a text box programmatically: `s.Type == ShapeType.Shape && s.ShapeFormat.HasText == true`.

## Group Shapes

Use `ShapeCollection.InsertGroup` to create a new group. Add shapes to the group via `Shape.GroupItems`. Note: you cannot group shapes that already exist in the document — build the group from scratch.

```csharp
// Ungroup an existing group
Shape group = document.Shapes[0]; // assume it's a group
group.GroupItems.Ungroup();
```

## Insert a Chart

Charts require activating cross-platform chart support before creating a `RichEditDocumentServer`. Without `OfficeCharts.Instance.ActivateCrossPlatformCharts()`, `InsertChart` returns null and the next line throws `NullReferenceException`. `ActivateCrossPlatformCharts` is an extension method: it needs `using DevExpress.XtraSpreadsheet.Services;`. No extra package is needed: `DevExpress.Document.Processor` includes the Spreadsheet and chart assemblies.

```csharp
using DevExpress.Office.Services;
using DevExpress.XtraSpreadsheet.Services;
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;
using DevExpress.Spreadsheet.Charts;
using DevExpress.Spreadsheet;
// Spreadsheet and RichEdit both define Shape, DocumentFormat, Table and ChartType: use aliases
using Shape = DevExpress.XtraRichEdit.API.Native.Shape;
using DocumentFormat = DevExpress.XtraRichEdit.DocumentFormat;
using Table = DevExpress.XtraRichEdit.API.Native.Table;
using ChartType = DevExpress.XtraRichEdit.API.Native.ChartType;

// Call ONCE before creating RichEditDocumentServer
OfficeCharts.Instance.ActivateCrossPlatformCharts();

using (var server = new RichEditDocumentServer())
{
    Document document = server.Document;
    document.Unit = DevExpress.Office.DocumentUnit.Inch;

    Shape chartShape = document.Shapes.InsertChart(
        document.Range.Start,
        DevExpress.XtraRichEdit.API.Native.ChartType.ColumnClustered);

    chartShape.Size = new System.Drawing.SizeF(6, 4);

    // Populate the embedded worksheet with data
    Worksheet worksheet = (Worksheet)chartShape.ChartFormat.Worksheet;
    worksheet["B2"].Value = "Category";
    worksheet["C2"].Value = "Value";
    worksheet["B3"].Value = "Alpha"; worksheet["C3"].Value = 10;
    worksheet["B4"].Value = "Beta";  worksheet["C4"].Value = 20;

    ChartObject chart = (ChartObject)chartShape.ChartFormat.Chart;
    chart.SelectData(worksheet["B2:C4"]);
    chart.Title.Visible = true;
    chart.Title.SetValue("Sample Chart");

    server.SaveDocument("output.docx", DocumentFormat.Docx);
}
```

`InsertChart` adds a floating chart (in front of the text). To keep it in the paragraph at the insert position, set `chartShape.TextWrapping = TextWrappingType.InLineWithText`. Without the aliases above, `using DevExpress.Spreadsheet;` makes `Shape`, `DocumentFormat`, `Table` and `ChartType` ambiguous (CS0104).

### Insert a Chart After a Heading

To put a chart (or a picture) in its own paragraph after a heading, insert an empty paragraph and get it by index. Do not use the `Paragraph` that `Paragraphs.Insert` returns: it can be the new paragraph or the next one, and taking `Index - 1` of it puts the chart inside the heading.

```csharp
// Put the chart in a new paragraph right after the "Revenue" heading
Paragraph heading = document.Paragraphs.First(p => document.GetText(p.Range).Trim() == "Revenue");
int chartIndex = heading.Index + 1;
document.Paragraphs.Insert(heading.Range.End); // do not use the Paragraph that Insert returns
Paragraph chartParagraph = document.Paragraphs[chartIndex];
// The new paragraph copies the style and properties of the paragraph that followed the heading
chartParagraph.Style = document.ParagraphStyles["Normal"];
chartParagraph.PageBreakBefore = false;

Shape chartShape = document.Shapes.InsertChart(chartParagraph.Range.Start, ChartType.ColumnClustered);
chartShape.TextWrapping = TextWrappingType.InLineWithText; // in the paragraph, not floating

// Size is in Document.Unit (1/300 inch by default): set it in inches, then restore the unit
DevExpress.Office.DocumentUnit previousUnit = document.Unit;
document.Unit = DevExpress.Office.DocumentUnit.Inch;
chartShape.Size = new System.Drawing.SizeF(6, 4); // 6 × 4 inches
document.Unit = previousUnit;
```

This works when the heading is the last paragraph too. See [text-and-paragraphs.md](text-and-paragraphs.md) for how `Paragraphs.Insert` splits paragraphs.

## Position and Size Shapes

| Property | Description |
|---------|-------------|
| `Shape.HorizontalAlignment` | Align horizontally relative to `RelativeHorizontalPosition` |
| `Shape.VerticalAlignment` | Align vertically relative to `RelativeVerticalPosition` |
| `Shape.OffsetX` / `Shape.OffsetY` | Absolute offset (active when alignment is `None`) |
| `Shape.Width` / `Shape.Height` | Absolute size in current `Document.Unit` |
| `Shape.ScaleX` / `Shape.ScaleY` | Scale relative to original size |
| `Shape.RotationAngle` | Rotation in degrees |
| `Shape.LockAspectRatio` | Preserve proportions on resize |
| `Shape.TextWrapping` | `TextWrappingType.InLineWithText`, `Square`, `BehindText`, `InFrontOfText`, etc. |
| `Shape.AltText` | Accessibility alternative text |
| `Shape.Decorative` | Mark shape as decorative (excluded from accessible PDF export) |

## Remove Shapes

```csharp
// Remove by reference
document.Shapes.Remove(document.Shapes[0]);

// Remove all charts
for (int i = document.Shapes.Count - 1; i >= 0; i--)
{
    if (document.Shapes[i].Type == ShapeType.Chart)
        document.Shapes.Remove(document.Shapes[i]);
}
```

## Key Classes and Types

| Class/Enum | Purpose |
|-----------|---------|
| `ShapeCollection` | `Document.Shapes` — collection of all drawing objects |
| `Shape` | Single drawing object (shape, picture, text box, chart, group) |
| `ShapeType` | Enum: `Shape`, `Picture`, `Chart`, `OleObject`, `ActiveX` |
| `ShapeGeometryPreset` | Enum of preset geometries (Rectangle, Ellipse, Arrow, etc.) |
| `DocumentImageSource` | Factory for creating image sources (`FromFile`, `FromStream`, `FromUri`) |
| `ShapeFormat` | Accessed via `Shape.ShapeFormat`; exposes `TextBox`, `HasText` |
| `TextBox` | Exposes `Document` (a `SubDocument`) for text box content |
| `ChartFormat` | Accessed via `Shape.ChartFormat`; exposes `Chart` and `Worksheet` |
| `ChartType` (RichEdit) | `DevExpress.XtraRichEdit.API.Native.ChartType` — chart types for `InsertChart` |
| `GroupShapeCollection` | `Shape.GroupItems` — items in a shape group |
