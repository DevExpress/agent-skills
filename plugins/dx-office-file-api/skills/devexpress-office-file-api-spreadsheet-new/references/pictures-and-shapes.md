# Pictures and Shapes

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Insert a logo or image floating over cells, or place an image inside a cell
- Position or size a picture, shape, or chart: fixed position, one-cell anchor, two-cell anchor
- Crop, rotate, outline, or add alternative text to a picture
- Add a preset shape (rectangle, oval, arrow, callout, star, flowchart) with text, or a custom-geometry shape
- Group shapes, change the z-order, or remove pictures and shapes

## Concept

`worksheet.Shapes` (`ShapeCollection`) holds every drawing object on a worksheet: `Shape` (preset or custom geometry, with `TextArea`), `PictureShape`, `GroupShape`, `ConnectorShape`, and charts (`Chart`, `ChartEx`, see [Charts](charts.md)). All derive from `ShapeBase` (`ShapeAnchor`, `Name`, `AlternativeText`, `Decorative`, `Lock`, `LockText`, `PrintObject`). `ShapeWithRotation` adds `RotationAngle`, `ShapeWithEffects` adds `Effects`, `StyledShape` adds `Outline` and `Style`, and `FilledShape` (`Shape`, `PictureShape`) adds `Fill` and `Type`.

Collection order is the z-order: index 0 is at the back. Positions and sizes are in document units (1/300 inch), and row and column indexes are zero-based. An in-cell picture is not a shape: it is cell content set with `Cell.SetImage`.

Namespaces: `DevExpress.Docs.Spreadsheet` (shapes, anchors), `DevExpress.Docs.Office` (`ShapeType`, `SolidFill`, `LineStyle`, `TextParagraph`, `TextRun`, `TextProperties`, `ShapeGeometry`), `DevExpress.Drawing` (`DXImage`), `System.Drawing` (`Color`, `PointF`, `SizeF`). They import together without conflicts for this code.

Legacy members that do **not** exist: `worksheet.Pictures`, `Pictures.AddPicture(path, cell)`, `SpreadsheetImageSource`, `Shapes.AddTextBox`, `Shapes.AddConnector`, `shape.TopLeftCell`/`BottomRightCell`, `shape.Placement`/`Placement.MoveAndSize`, `shape.Move(offsetY, offsetX)`, `shape.ZOrderPosition` (z-order methods are on `ShapeCollection`).

## Insert and Format Floating Pictures

`ShapeCollection.AddImage(DXImage image, ShapeAnchorType anchorType = Absolute)` creates a `PictureShape` and adds it to the worksheet. Supported formats: BMP, JPEG, PNG, GIF, TIFF, EMF, WMF, SVG.

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Drawing;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Quarterly report";

DXImage image;
using (FileStream imageStream = File.OpenRead("Image.png"))
    image = DXImage.FromStream(imageStream);   // the image data is read here; the stream can be closed

// 1) Two-cell anchor: corners in B3 and F12, moves and resizes with cells
PictureShape logo = worksheet.Shapes.AddImage(image, ShapeAnchorType.TwoCells);
logo.ShapeAnchor.AsTwoCellAnchor().SetCorners(2, 1, 11, 5, 0, 0, 0, 0);   // rows/cols + 4 offsets
logo.Name = "Logo";
logo.AlternativeText = "Company logo";
logo.Outline = new LineStyle { Fill = new SolidFill(Color.DarkBlue), Width = 6, DashType = LineDashType.Dash };

// 2) One-cell anchor: top-left corner in H3, natural image size
PictureShape cropped = worksheet.Shapes.AddImage(image, ShapeAnchorType.TopLeftCell);
CellAnchor cellAnchor = cropped.ShapeAnchor.AsCellAnchor();
cellAnchor.TopLeftRowIndex = 2;
cellAnchor.TopLeftColumnIndex = 7;
cropped.CropLeft = 10;     // percent cut from each side
cropped.CropRight = 10;
cropped.RotationAngle = 15; // degrees

// 3) Absolute position and explicit size (default anchor type)
PictureShape watermark = worksheet.Shapes.AddImage(image);
AbsoluteAnchor absolute = watermark.ShapeAnchor.AsAbsoluteAnchor();
absolute.Location = new PointF(300, 1200);
absolute.Size = new SizeF(900, 450);
watermark.Decorative = true;                 // screen readers skip it
watermark.Fill = new SolidFill(Color.LightYellow);
worksheet.Shapes.SendToBack(watermark);

using (FileStream output = File.Create("Pictures.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
using (FileStream pdf = File.Create("Pictures.pdf"))
    workbook.ExportToPdf(pdf);               // floating pictures are rendered in PDF
```

`PictureShape` members: `Image` (`OfficeImageBase`, get/set), `CropLeft`, `CropTop`, `CropRight`, `CropBottom` (percent), `RotationAngle`, `Fill`, `Outline`, `Effects`. You can also create `new PictureShape(image, ShapeAnchorType.Absolute)` and add it with `worksheet.Shapes.Add(picture)`.

Default size: with `Absolute` or `TopLeftCell`, the picture keeps the image size at the image DPI (a 200 x 100 px image at 96 DPI becomes 625 x 312.5 units). With `TwoCells`, the picture gets a default cell range (B2:D4) regardless of the image size: always call `SetCorners`.

## Anchors

| Anchor type (`ShapeAnchorType`) | Class | Settable members | Behavior in Excel |
|---|---|---|---|
| `Absolute` (default) | `AbsoluteAnchor` | `X`, `Y`, `Location`, `Width`, `Height`, `Size` | Does not move with cells |
| `TopLeftCell` | `CellAnchor` | `TopLeftRowIndex`, `TopLeftColumnIndex`, `TopLeftXOffset`, `TopLeftYOffset`, `Width`, `Height`, `Size` | Moves with the top-left cell, fixed size |
| `TwoCells` | `TwoCellAnchor` | constructors and `SetCorners(...)` only; `TopLeftRowIndex`, `BottomRightColumnIndex`, offsets are read-only | Moves and resizes with cells |

- `shape.ShapeAnchor.AsAbsoluteAnchor()` / `AsCellAnchor()` / `AsTwoCellAnchor()` return `null` if the anchor is another type; check `shape.ShapeAnchor.Type` first when you read files.
- To change the anchor type, assign a new anchor: `shape.ShapeAnchor = new TwoCellAnchor(topRow, leftCol, bottomRow, rightCol)` or `new CellAnchor { TopLeftRowIndex = 1, TopLeftColumnIndex = 3, Size = new SizeF(600, 300) }`.
- `TwoCellAnchor.SetCorners(topLeftRow, topLeftColumn, bottomRightRow, bottomRightColumn, topLeftXOffset = 0, topLeftYOffset = 0, bottomRightXOffset = 0, bottomRightYOffset = 0)`: the offsets are optional. The eight-argument `TwoCellAnchor` constructor uses a different order: `(topLeftRow, topLeftColumn, topLeftXOffset, topLeftYOffset, bottomRightRow, bottomRightColumn, bottomRightXOffset, bottomRightYOffset)`.
- `LineStyle.Width` is in document units (1/300 inch), not points: `Width = 6` is about 1.45 pt.

## In-Cell Pictures

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Drawing;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

DXImage image;
using (FileStream imageStream = File.OpenRead("logo.png"))
    image = DXImage.FromStream(imageStream);

worksheet.Cells["A1"].Value = "Product";
worksheet.Cells["B1"].Value = "Photo";
worksheet.Cells["A2"].Value = "Widget";
worksheet.Cells["B2"].SetImage(image);                                        // picture only
worksheet.Cells["B3"].SetImage(new CellImage(image, "Widget photo", false));  // alt text, not decorative

Cell cell = worksheet.Cells["B3"];
if (cell.HasImage) {
    CellImage cellImage = cell.GetImage();
    Console.WriteLine($"{cellImage.AltText}, decorative: {cellImage.IsDecorative}");
}
Console.WriteLine(worksheet.Cells["B2"].Value);   // #VALUE! - a cell with a picture has an error value

worksheet.Cells["B3"].Clear(ClearContentType.Values);   // removes the picture

using (FileStream output = File.Create("InCell.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

The picture scales to the cell. `Cell.Value` of a cell with a picture is `#VALUE!` (error), and formulas that reference it return `#VALUE!`. Assigning `Value` or `Formula` to the cell removes the picture. Only XLSX, XLSM, XLTX, XLTM, and XLSB keep in-cell pictures; XLS, CSV, and other formats drop them on save. In-cell pictures are rendered in PDF export.

## Preset Shapes with Text

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

// AddShape(ShapeType, ShapeAnchorType = Absolute); the default size is 300 x 300 units (1 x 1 inch)
Shape callout = worksheet.Shapes.AddShape(ShapeType.RoundedRectangularCallout, ShapeAnchorType.TwoCells);
callout.ShapeAnchor = new TwoCellAnchor(1, 1, 6, 4);   // B2:E7
callout.Name = "Q3 note";
callout.Fill = new SolidFill(Color.LightSkyBlue);
callout.Outline = new LineStyle { Fill = new SolidFill(Color.SteelBlue), Width = 2 };
callout.TextArea.Text = "Plain text";    // simplest way to set text

// Formatted text: replace paragraphs with runs
TextParagraph title = new TextParagraph();
title.Runs.Add(new TextRun("Q3 Revenue", new TextProperties { Bold = true, FontSize = 14 }));
TextParagraph value = new TextParagraph();
value.Runs.Add(new TextRun("$1.2M", new TextProperties { FontSize = 18, Fill = new SolidFill(Color.DarkGreen) }));
callout.TextArea.Paragraphs.Clear();
callout.TextArea.Paragraphs.Add(title);
callout.TextArea.Paragraphs.Add(value);

// A text box is a rectangle with text (there is no AddTextBox)
Shape textBox = worksheet.Shapes.AddShape(ShapeType.Rectangle);
AbsoluteAnchor box = textBox.ShapeAnchor.AsAbsoluteAnchor();
box.X = 1800; box.Y = 150; box.Width = 900; box.Height = 300;
textBox.TextArea.Text = "Draft";
textBox.RotationAngle = -15;
textBox.Lock = true;        // takes effect when the worksheet is protected
textBox.PrintObject = false; // not printed or exported

// Custom geometry: a triangle path in a 200 x 200 coordinate space
ShapeGeometry geometry = new ShapeGeometry();
ShapePath path = new ShapePath(200, 200, true);
path.Segments.Add(new PathMove(0, 200));
path.Segments.Add(new PathLine(100, 0));
path.Segments.Add(new PathLine(200, 200));
path.Segments.Add(new PathClose());
geometry.Paths.Add(path);
Shape custom = worksheet.Shapes.AddShape(new ShapeType(geometry));
custom.ShapeAnchor.AsAbsoluteAnchor().Location = new PointF(1800, 600);
custom.Fill = new SolidFill(Color.Gold);

using (FileStream output = File.Create("Shapes.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`ShapeType` is a struct with static presets (`Rectangle`, `RoundedRectangle`, `Oval`, `Triangle`, `Star5`, `RightArrow`, `Heart`, `Cloud`, `FlowChartProcess`, `FlowChartDecision`, `Plus`, `LineCallout1`, and more). It is not an enum: use `ShapeType.Oval`, not a numeric value, and `new ShapeType(geometry)` for custom shapes. Other appearance members: `StyledShape.Style` (`ShapeStyle`, theme-based quick style) and `ShapeWithEffects.Effects` (glow, soft edges, blur).

## Group Shapes and Z-Order

```csharp
using System.Drawing;
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

// Empty group, then add members through group.Shapes (members must use an absolute anchor)
GroupShape group = worksheet.Shapes.AddShapeGroup(ShapeAnchorType.TwoCells);
Shape star = group.Shapes.AddShape(ShapeType.Star12);
star.Fill = new SolidFill(Color.Gold);
Shape oval = group.Shapes.AddShape(ShapeType.Oval);
oval.Fill = new SolidFill(Color.OrangeRed);
oval.ShapeAnchor.AsAbsoluteAnchor().X = 400;
group.RotationAngle = 10;   // the group moves, scales, and rotates its members

// Group new shapes in one call: create them with new Shape(ShapeAnchorType.Absolute)
Shape left = new Shape(ShapeAnchorType.Absolute) { Type = ShapeType.Rectangle };
Shape right = new Shape(ShapeAnchorType.Absolute) { Type = ShapeType.Triangle };
right.ShapeAnchor.AsAbsoluteAnchor().X = 400;
GroupShape pair = worksheet.Shapes.AddShapeGroup(ShapeAnchorType.Absolute, left, right);
pair.ShapeAnchor.AsAbsoluteAnchor().Y = 1500;

// Z-order: index 0 is at the back
Shape banner = worksheet.Shapes.AddShape(ShapeType.Wave);
worksheet.Shapes.SendToBack(banner);       // also BringToFront, BringForward, SendBackward
worksheet.Shapes.Move(banner, 1);          // or Move(oldIndex, newIndex); every method has an index overload

// Read: Get* methods return top-level items only (not group members, not charts)
foreach (GroupShape g in worksheet.Shapes.GetShapeGroups())
    foreach (Shape member in g.Shapes.GetShapes())
        member.Outline = new LineStyle { Fill = new SolidFill(Color.Black), Width = 1 };

// Remove: copy the sequence with ToList() before you modify the collection
foreach (PictureShape picture in worksheet.Shapes.GetImageShapes().ToList())
    worksheet.Shapes.Remove(picture);
worksheet.Shapes.Remove(pair);             // removes the group and its members

using (FileStream output = File.Create("Groups.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

| `ShapeCollection` member | Purpose |
|---|---|
| `AddShape(type, anchorType)`, `AddImage(image, anchorType)`, `AddShapeGroup(anchorType)`, `AddShapeGroup(anchorType, params ShapeBase[])` | Create and add |
| `Add`, `Insert`, `Remove`, `RemoveAt`, `Clear`, indexer, `Count`, `Contains` | Collection operations (any `ShapeBase`, including charts) |
| `GetShapes()`, `GetImageShapes()`, `GetShapeGroups()` | Lazy, typed, top-level only; use `OfType<Chart>()` / `OfType<ConnectorShape>()` for others |
| `BringToFront`, `SendToBack`, `BringForward`, `SendBackward`, `Move` | Z-order (shape or index overloads) |

## Connectors

The `ConnectorShape` class exists (`StartShape`, `EndShape`, `StartShapeSiteIndex`, `EndShapeSiteIndex`, `Type` = `ConnectorShapeType.Line`/`Elbow`/`Curved`/...) and connectors in loaded files appear as `ConnectorShape` items, but the product documentation states that connectors are not currently supported. There is no `AddConnector` method, and a connector you create is not positioned or routed between the connected shapes automatically. Do not generate connectors; draw lines or arrows with preset shapes (for example, `ShapeType.RightArrow`) instead.

## Gotchas

- `AddShapeGroup(anchorType, shapes)` does not remove the shapes from `worksheet.Shapes`: shapes that are already on the worksheet stay there and the group gets the same objects too. Pass new shapes (`new Shape(ShapeAnchorType.Absolute)`), or remove existing ones from `worksheet.Shapes` first. Never add one shape to both the worksheet and a group.
- Group members must have an absolute anchor; adding a `TopLeftCell` or `TwoCells` shape to `group.Shapes` throws `ArgumentException`. The group itself can use any anchor.
- `TwoCellAnchor` row/column properties are read-only; use the constructor or `SetCorners`. `AsTwoCellAnchor()` on an absolute anchor returns `null` (then `.SetCorners` throws `NullReferenceException`): pass `ShapeAnchorType.TwoCells` when you create the shape or assign a new `TwoCellAnchor`.
- `AddImage(image, ShapeAnchorType.TwoCells)` ignores the image size; set the corners yourself.
- `GetShapes()` returns `Shape` objects only (not pictures, groups, connectors, or charts) and only top-level items.
- `Lock` and `LockText` have an effect only when the worksheet is protected.
- There is no API to read pixel data of a picture or to export a shape or chart to an image file; `PictureShape.Image` returns the stored image object.
- `DXImage` is in `DevExpress.Drawing`, not `System.Drawing`. `System.Drawing.Image`/`Bitmap` are not accepted.
