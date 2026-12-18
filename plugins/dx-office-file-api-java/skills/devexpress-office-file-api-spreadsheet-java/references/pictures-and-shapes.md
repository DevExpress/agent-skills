# Pictures and Shapes

## When you need to:
- Insert a PNG or JPEG logo or photo that floats over cells, or place a picture inside a cell
- Position and size a drawing object, and choose how it moves when rows and columns change
- Crop, rotate, or reshape a picture; add alternative text or mark it decorative
- Add rectangles, arrows, callouts, and connectors, with text inside
- Group, reorder (z-order), find, extract, or remove pictures and shapes

## Concept

`worksheet.getShapes()` (`IShapeCollection`, a `java.util.List<ShapeBase>`) holds all drawing objects in z-order (index 0 is at the back):

| Class | Object | Created with |
|---|---|---|
| `PictureShape` | Floating picture | `getShapes().addImage(dxImage, anchorType)`, `new PictureShape(dxImage or OfficeImage, anchorType)` + `add` |
| `Shape` | Preset or custom geometry, can hold text | `getShapes().addShape(ShapeType.getRectangle(), anchorType)` |
| `ConnectorShape` | Line between two shapes | `new ConnectorShape()` + `add` |
| `GroupShape` | Group | `addShapeGroup()`, `addShapeGroup(anchorType, shapes...)` |
| `Chart`, `ChartEx` | Chart | [charts.md](charts.md) |

Hierarchy: `ShapeBase` (anchor, name, alt text, decorative, lock, print) -> `ShapeWithRotation` -> `ShapeWithEffects` (`GroupShape`) -> `StyledShape` (outline, style; `ConnectorShape`) -> `FilledShape` (geometry `setType`, `setFill`; `Shape`, `PictureShape`). Fill, line, geometry, and text types (`SolidFill`, `LineStyle`, `ShapeType`, `TextArea`) are in `com.devexpress.docs.office`; colors there are `com.devexpress.system.drawing.Color` (`Color.getSteelBlue()`), not `CellColor` and not `java.awt.Color`. Images: `com.devexpress.drawing.DXImage`; `OfficeImage` is in `com.devexpress.docs`.

## Anchors, Units, and Default Sizes

Positions, offsets, and sizes are **document units: 1/300 inch** (300 = 1 inch, 1 pt = 300/72 units). Row and column indexes are zero-based.

| `ShapeAnchorType` | Anchor class (`getShapeAnchor().asXxx()`) | Behavior when rows/columns change | Setters |
|---|---|---|---|
| `ABSOLUTE` | `AbsoluteAnchor` (`asAbsoluteAnchor()`) | Neither moves nor resizes | `setX`, `setY`, `setWidth`, `setHeight` (`setLocation(PointF)`, `setSize(SizeF)`) |
| `TOP_LEFT_CELL` | `CellAnchor` (`asCellAnchor()`) | Moves with its top-left cell, keeps its size | `setTopLeftRowIndex`, `setTopLeftColumnIndex`, `setTopLeftXOffset`, `setTopLeftYOffset`, `setWidth`, `setHeight` |
| `TWO_CELLS` | `TwoCellAnchor` (`asTwoCellAnchor()`) | Moves and resizes with both corner cells | `setCorners(topRow, leftCol, bottomRow, rightCol)` (+ offset overloads), constructor `new TwoCellAnchor(topRow, leftCol, bottomRow, rightCol)` |

- `asXxx()` returns `null` when the anchor is another type. To change the type, pass a new anchor object to `setShapeAnchor(...)`.
- A picture with `ABSOLUTE` or `TOP_LEFT_CELL` gets the image size at its DPI: a 240 x 120 px image at 96 DPI becomes 750 x 375 units, placed at A1. With `TWO_CELLS` it spans B2:D4 (`setCorners(1, 1, 3, 3)`) whatever the image size.
- `addShape(type)` creates a 300 x 300 `ABSOLUTE` shape at A1. `addImage(image)` and `addShape(type)` without an anchor type use `ABSOLUTE`.
- `getName()` is `null` for objects you add until you call `setName`; saved files get names such as `Picture 1`.

## Insert Pictures

```java
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.drawing.DXImage;

import java.io.*;
import java.nio.file.*;

public class InsertPictures {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "pictures.xlsx");
        Files.createDirectories(output.getParent());

        // Keep each DXImage open until you are done with the workbook (see the note below).
        try (Workbook workbook = new Workbook();
             DXImage logo = loadImage(Path.of("logo.png"));
             DXImage photo = loadImage(Path.of("photo.jpg"))) {
            Worksheet sheet = workbook.getWorksheets().get(0);
            sheet.getCells().get("F2").setValue(CellValue.fromText("Quarterly report"));

            PictureShape logoPicture = sheet.getShapes().addImage(logo, ShapeAnchorType.TWO_CELLS);
            logoPicture.getShapeAnchor().asTwoCellAnchor().setCorners(1, 1, 5, 3);   // B2 to D6
            logoPicture.setName("CompanyLogo");
            logoPicture.setAlternativeText("Company logo");

            PictureShape photoPicture = sheet.getShapes().addImage(photo, ShapeAnchorType.TOP_LEFT_CELL);
            CellAnchor anchor = photoPicture.getShapeAnchor().asCellAnchor();
            anchor.setTopLeftRowIndex(7);          // row 8
            anchor.setTopLeftColumnIndex(1);       // column B
            anchor.setTopLeftXOffset(30);          // 0.1 inch inside the cell
            anchor.setWidth(900);                  // 3 inches
            anchor.setHeight(450);                 // 1.5 inches (keep the 2:1 aspect ratio yourself)
            photoPicture.setName("Photo");
            photoPicture.setDecorative(true);      // screen readers skip it

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);
            }
            try (OutputStream pdf = Files.newOutputStream(Path.of("output", "pictures.pdf"))) {
                workbook.exportToPdf(pdf);             // PNG and JPEG pictures are exported
            }
        }

        try (InputStream input = Files.newInputStream(output);
             Workbook check = new Workbook(input)) {
            for (PictureShape picture : check.getWorksheets().get(0).getShapes().getImageShapes())
                System.out.println(picture.getName() + " " + picture.getShapeAnchor().getType()
                    + " alt=" + picture.getAlternativeText() + " decorative=" + picture.getDecorative());
        }
    }

    // The image is decoded on load: the file stream can be closed right away.
    static DXImage loadImage(Path file) throws IOException {
        try (InputStream stream = Files.newInputStream(file)) {
            return DXImage.fromStream(stream);
        }
    }
}
```

**Image lifetime:** the picture keeps a reference to the `DXImage` you pass (no copy). The input stream can be closed after `DXImage.fromStream`. If you close the `DXImage` before you are done, XLSX save and PDF export still worked in tests, but `((OfficeImage) picture.getImage()).getDXImage()` then throws `ObjectDisposedException` ("Cannot access a disposed object"). Keep the image open until you save, or pass `image.clone()` when the image must be closed early. One `DXImage` can back several pictures.

Load images with `DXImage.fromStream(InputStream)`, `fromChannel(ReadableByteChannel)`, or `fromBase64String(String)`. `DXImage` is `AutoCloseable` (`getWidth()`, `getHeight()`, `getHorizontalResolution()`, `getImageFormat()`). Raster formats (PNG, JPEG, GIF, BMP) and SVG are supported. Images from users are untrusted input: check size and type before you load them, and see [security.md](security.md) for untrusted workbooks.

## Crop, Rotate, Reshape, Replace

```java
import com.devexpress.docs.OfficeImage;
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

try (InputStream stream = Files.newInputStream(Path.of("image.png"));
     DXImage image = DXImage.fromStream(stream);
     InputStream photoStream = Files.newInputStream(Path.of("photo.jpg"));
     DXImage photo = DXImage.fromStream(photoStream)) {
    PictureShape picture = worksheet.getShapes().addImage(image);

    // Percent of the image cut from each side (0-100). The anchor keeps the uncropped size.
    picture.setCropLeft(10);
    picture.setCropRight(10);
    picture.setCropTop(5);
    picture.setCropBottom(5);
    picture.setRotationAngle(15);               // degrees, clockwise

    picture.setType(ShapeType.getOval());       // show the picture inside an oval
    LineStyle outline = new LineStyle();
    outline.setFill(new SolidFill(Color.getDarkBlue()));
    outline.setWidth(3);
    outline.setDashType(LineDashType.DASH);
    picture.setOutline(outline);

    // Swap the image, keep position, size, and crop.
    picture.setImage(new OfficeImage(photo));

    // In-cell picture: cell content, not a drawing object.
    cells.get("H2").setImage(new CellImage(new OfficeImage(image), "Product photo"));
}
System.out.println("H2 has image: " + cells.get("H2").getHasImage()
    + ", alt=" + cells.get("H2").getImage().getAltText() + ", value=" + cells.get("H2").getValue());
```

- Crop values are not validated: `setCropLeft(150)` is accepted and saved as about 99.6. Keep each value within 0-100 and opposite sides below 100 in total.
- In-cell pictures: `cell.setImage(OfficeImageBase)` or `setImage(new CellImage(image, altText[, isDecorative]))`; `getHasImage()`, `getImage()` (`CellImage`: `getImage()`, `getAltText()`, `getIsDecorative()`). The cell value reads as `#VALUE!`. Assigning a value or formula, or `cell.clear()`, removes the picture. Not allowed in table header or total rows; not saved to XLS.
- `workbook.setCompressImages(false)` only sets Excel's "Do not compress images" option; the API itself saves images unchanged.

## Read and Extract Existing Pictures

```java
import com.devexpress.docs.OfficeImage;
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.drawing.DXImage;

import java.io.*;
import java.nio.file.*;

public class ExtractPictures {
    public static void main(String[] args) throws Exception {
        Path folder = Path.of("output", "images");
        Files.createDirectories(folder);

        try (InputStream input = Files.newInputStream(Path.of("pictures-sample.xlsx"));
             Workbook workbook = new Workbook(input)) {
            for (Worksheet sheet : workbook.getWorksheets()) {
                int index = 0;
                for (ShapeBase item : sheet.getShapes()) {           // top level, z-order
                    if (item instanceof PictureShape picture && picture.getImage() instanceof OfficeImage image) {
                        DXImage dx = image.getDXImage();
                        String extension = dx.getImageFormat().toString().toLowerCase();   // png, jpeg, ...
                        Path file = folder.resolve(sheet.getName() + "-" + index++ + "." + extension);
                        try (OutputStream out = Files.newOutputStream(file)) {
                            dx.save(out);                                // keeps the original format
                        }
                        System.out.println(picture.getName() + " " + picture.getShapeAnchor().getType() + " "
                            + dx.getWidth() + "x" + dx.getHeight() + " alt=" + picture.getAlternativeText()
                            + " -> " + file.getFileName() + " (" + Files.size(file) + " bytes)");
                    } else if (item instanceof Shape shape) {
                        System.out.println("Shape " + shape.getName() + ": " + shape.getTextArea().getText());
                    }
                }
            }
        }
    }
}
```

`getImageShapes()`, `getShapes()` (preset and custom `Shape` objects), and `getShapeGroups()` return a snapshot of **top-level** items: you can remove items while you iterate the result. Objects inside a group are in `group.getShapes()`.

## Shapes, Text, Connectors, Groups, Z-Order

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.system.drawing.Color;

IShapeCollection shapes = worksheet.getShapes();

// Preset shape with a fill, an outline, and text.
Shape start = shapes.addShape(ShapeType.getRoundedRectangle());
AbsoluteAnchor startAnchor = start.getShapeAnchor().asAbsoluteAnchor();
startAnchor.setX(300);
startAnchor.setY(150);
startAnchor.setWidth(900);
startAnchor.setHeight(450);
start.setName("Start");
start.setFill(new SolidFill(Color.getLightSkyBlue()));
LineStyle border = new LineStyle();
border.setFill(new SolidFill(Color.getSteelBlue()));
border.setWidth(2);
start.setOutline(border);
start.getTextArea().setText("Order received");

// Formatted text: paragraphs and runs.
Shape end = shapes.addShape(ShapeType.getOval());
end.setName("End");
end.getShapeAnchor().asAbsoluteAnchor().setX(1800);
end.getShapeAnchor().asAbsoluteAnchor().setY(750);
end.getShapeAnchor().asAbsoluteAnchor().setWidth(900);
end.getShapeAnchor().asAbsoluteAnchor().setHeight(450);
TextProperties bold = new TextProperties();
bold.setBold(true);
bold.setFontSize(14f);
bold.setFill(new SolidFill(Color.getDarkGreen()));
TextParagraph paragraph = new TextParagraph();
paragraph.getRuns().add(new TextRun("Shipped", bold));
end.getTextArea().getParagraphs().clear();
end.getTextArea().getParagraphs().add(paragraph);

// Connector from the right side (site 3) of Start to the left side (site 1) of End.
ConnectorShape arrow = new ConnectorShape();
arrow.setStartShape(start);
arrow.setStartShapeSiteIndex(3);
arrow.setEndShape(end);
arrow.setEndShapeSiteIndex(1);
arrow.setType(ConnectorShapeType.ELBOW_WITH_HANDLE);
LineStyle arrowLine = new LineStyle();
arrowLine.setFill(new SolidFill(Color.getSteelBlue()));
arrowLine.setWidth(2);
arrowLine.setEndArrowType(ArrowType.TRIANGLE_ARROW);
arrow.setOutline(arrowLine);
shapes.add(arrow);                              // same collection as the linked shapes

// Group: members must have ABSOLUTE anchors; their anchors stay relative to the sheet.
Shape star = new Shape(ShapeAnchorType.ABSOLUTE);
star.setType(ShapeType.getStar5());
star.setFill(new SolidFill(Color.getGold()));
star.getShapeAnchor().asAbsoluteAnchor().setY(900);
Shape badge = new Shape(ShapeAnchorType.ABSOLUTE);
badge.setType(ShapeType.getDiamond());
badge.getShapeAnchor().asAbsoluteAnchor().setX(400);
badge.getShapeAnchor().asAbsoluteAnchor().setY(900);
GroupShape group = shapes.addShapeGroup(ShapeAnchorType.TWO_CELLS, star, badge);
group.setName("Badges");
group.setRotationAngle(10);

// Z-order: index 0 is the back.
shapes.bringToFront(start);
shapes.sendToBack(group);
shapes.move(end, 1);
for (ShapeBase item : shapes)
    System.out.println(item.getClass().getSimpleName() + " " + item.getName());   // Badges, End, connector, Start

// Remove every preset shape at the top level; the connector and the group stay.
for (Shape shape : shapes.getShapes())
    shapes.remove(shape);
System.out.println("left: " + shapes.size() + ", in group: " + group.getShapes().size());
```

- `ShapeType` has a static getter per preset geometry (`getRectangle()`, `getRoundedRectangle()`, `getOval()`, `getStar5()`, `getDiamond()`, `getRightArrow()`, ...). Custom geometry: `new ShapeType(geometry)` with `ShapeGeometry` / `ShapePath` (`PathMove`, `PathLine`, `PathClose`, arcs, Bezier curves).
- Connection sites depend on the geometry: on a rectangle 0 = top, 1 = left, 2 = bottom, 3 = right. The API calculates the connector position from the sites.
- Other `ShapeBase` members: `setLock(boolean)` and `setLockText(boolean)` (take effect when the worksheet is protected), `setPrintObject(boolean)`. `ShapeWithEffects.setEffects(ShapeEffectProperties)`, `StyledShape.setStyle(ShapeStyle)`.
- Z-order methods: `bringToFront`, `bringForward`, `sendToBack`, `sendBackward`, `move(shape, newIndex)`; each also takes an index. On `group.getShapes()` they reorder inside the group.

## Gotchas

- Units are 1/300 inch everywhere (anchors, offsets, sizes); they are not pixels, points, or EMUs.
- A shape with a `TOP_LEFT_CELL` or `TWO_CELLS` anchor cannot join a group: `addShapeGroup(...)` and `group.getShapes().add...` throw `ArgumentException` ("A shape added to a group must have an absolute anchor."). The group itself may use any anchor type.
- Do not add a shape to both `worksheet.getShapes()` and `group.getShapes()`: the file gets two independent copies. Removing a group removes its members.
- `TWO_CELLS` pictures stretch to the corner cells: set both corners to keep the aspect ratio, or use `TOP_LEFT_CELL` with an explicit width and height.
- Shapes have no `getId()`-based lookup: find objects by `getName()` (set names when you create them) or by type with `getImageShapes()`, `getShapes()`, `getShapeGroups()`, or `instanceof`.
