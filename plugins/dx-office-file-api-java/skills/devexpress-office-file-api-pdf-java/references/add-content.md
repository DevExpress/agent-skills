# Add Content to PDF Pages

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add single-line text with a font, size, and color
- Add wrapped text in a box (`ParagraphFragment`)
- Add images (PNG, JPEG, BMP, TIFF, GIF, SVG) and size them
- Draw rectangles, lines, and custom shapes (`PathFragment`)
- Reuse the same content on several pages (`FormTemplate` and `FormFragment`)

Coordinates start at the bottom-left corner of the page, in points. On A4 (595 × 842 pt), Y = 770 is about one inch from the top.

## Text

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;

import java.io.*;
import java.nio.file.*;

public class AddText {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);

            // Short form: text and position; adjust the returned fragment
            TextFragment heading = page.addTextFragment("Invoice INV-1001", 50, 770);
            heading.setFont(new TextFont("Arial", TextFontStyle.BOLD));
            heading.setFontSize(20);

            // Configured fragment
            TextFragment total = new TextFragment();
            total.setText("Total: 1,250.00 EUR");
            total.setLocation(new PointF(50, 730));
            total.setFont(new TextFont("Arial"));
            total.setFontSize(12);
            total.setForegroundFill(Fill.createSolid(PdfColor.getDarkBlue()));
            page.addFragment(total);

            // Semi-transparent rotated text
            TextFragment draft = new TextFragment();
            draft.setText("DRAFT");
            draft.setLocation(new PointF(120, 250));
            draft.setFontSize(96);
            draft.setRotationAngle(45);                                    // degrees, counterclockwise: rises to the right
            draft.setForegroundFill(Fill.createSolid(PdfColor.getRed(), 0.25));
            page.addFragment(draft);

            try (OutputStream output = Files.newOutputStream(Path.of("Text.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| `TextFragment` member | Description |
|---|---|
| `setText(String)` | Text of one line |
| `setLocation(PointF)` | Position in page coordinates |
| `setFont(new TextFont(family[, TextFontStyle]))` | `TextFontStyle.REGULAR`, `BOLD`, `ITALIC` |
| `setFontSize(double)` | Size in points |
| `setForegroundFill(Fill)` | Color: `Fill.createSolid(PdfColor.getRed())`, with opacity `Fill.createSolid(color, 0.3)` |
| `setRotationAngle(double)` | Rotation in degrees around the location; positive values rotate counterclockwise (45 = text rising to the right) |
| `setUnderline(boolean)`, `setStrikeout(boolean)` | Decorations |
| `measure()` | `LayoutMetrics` with the fragment size, for layout calculations |

Colors: `PdfColor.getBlack()`, `getRed()`, `getBlue()`, `getLightGray()`, ... (all named colors), or `new PdfColor(new double[] { r, g, b })` with components from 0 to 1.

## Wrapped Text (ParagraphFragment)

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.DXStringAlignment;
import com.devexpress.drawing.DXStringFormat;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddParagraph {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);

            // Box: x, y (bottom edge), width, height
            ParagraphFragment paragraph = new ParagraphFragment(new RectangleF(50, 500, 495, 200));
            paragraph.setText("The PDF Document API for Java generates, edits, merges, signs, and protects PDF files. "
                    + "Text in a paragraph fragment wraps inside the box.");
            paragraph.setFont(new TextFont("Arial"));
            paragraph.setFontSize(12);

            DXStringFormat format = new DXStringFormat();
            format.setAlignment(DXStringAlignment.CENTER);       // NEAR, CENTER, FAR
            paragraph.setStringFormat(format);
            page.addFragment(paragraph);

            try (OutputStream output = Files.newOutputStream(Path.of("Paragraph.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

You can also create `new ParagraphFragment()` and call `setLocation`, `setWidth`, and `setHeight`. `appendText` and `appendLine` add text to the paragraph.

## Images

`DXImage.fromStream` loads PNG, JPEG, BMP, TIFF, GIF, EMF, and SVG. An image fragment is drawn at its pixel size in points by default. **`setScaleX` and `setScaleY` set the drawn width and height in points**, not a factor.

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;

import java.io.*;
import java.nio.file.*;

public class AddImage {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument();
             InputStream logoStream = Files.newInputStream(Path.of("logo.png"));
             DXImage logo = DXImage.fromStream(logoStream)) {
            Page page = document.getPages().add(DXPaperKind.A4);

            // At pixel size, bottom-left corner at (50, 700)
            page.addImageFragment(logo, 50, 700);

            // 120 pt wide, height kept in proportion
            ImageFragment small = new ImageFragment(logo);
            double width = 120;
            double height = width * logo.getHeight() / logo.getWidth();
            small.setLocation(new PointF(400, 700));
            small.setScaleX(width);
            small.setScaleY(height);
            page.addFragment(small);

            try (OutputStream output = Files.newOutputStream(Path.of("Image.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Shapes (PathFragment)

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddShapes {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);

            // Filled rectangle with an outline
            page.addFragment(PathFragment.rectangle(new RectangleF(50, 600, 200, 100),
                    Fill.createSolid(PdfColor.getLightGray()),
                    Outline.create(Fill.createSolid(PdfColor.getBlue()), 2)));

            // Line
            page.addFragment(PathFragment.line(new PointF(50, 580), new PointF(545, 580),
                    Outline.create(Fill.createSolid(PdfColor.getBlack()), 1)));

            // Triangle
            GraphicsPath triangle = new GraphicsPath(new PointF(300, 600));
            triangle.appendLineSegment(new PointF(400, 600));
            triangle.appendLineSegment(new PointF(350, 690));
            triangle.setClosed(true);
            PathFragment shape = new PathFragment();
            shape.getPaths().add(triangle);
            shape.setFill(Fill.createSolid(PdfColor.getOrange()));
            shape.setOutline(Outline.create(Fill.createSolid(PdfColor.getBlack()), 1));
            shape.setAction(PathShapeAction.FILL_AND_STROKE);
            page.addFragment(shape);

            try (OutputStream output = Files.newOutputStream(Path.of("Shapes.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

- `PathFragment.rectangle(rect)` without a fill is filled with black. Pass a fill, or use `PathShapeAction.STROKE` for an outline only.
- Fragments are drawn in the order they are added: add a background rectangle before the text that goes on top of it.
- `GraphicsPath.appendBezierSegment(p1, p2, p3)` adds a curve.

## Reusable Content (FormTemplate)

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddTemplate {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument()) {
            FormTemplate header = new FormTemplate();
            header.setBounds(new RectangleF(0, 0, 495, 40));     // content outside the bounds is clipped
            header.addTextFragment("ACME Corp. | Confidential", 0, 15);
            header.addFragment(PathFragment.line(new PointF(0, 5), new PointF(495, 5),
                    Outline.create(Fill.createSolid(PdfColor.getGray()), 1)));

            for (int i = 0; i < 3; i++) {
                Page page = document.getPages().add(DXPaperKind.A4);
                FormFragment placed = new FormFragment(header);
                placed.setLocation(new PointF(50, 780));
                page.addFragment(placed);
                page.addTextFragment("Page " + (i + 1), 50, 700);
            }

            try (OutputStream output = Files.newOutputStream(Path.of("Template.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Read Page Content

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ListFragments {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (PageFragment fragment : document.getPages().get(0).getFragments().toFlatIterable()) {
                if (fragment instanceof TextFragment text)
                    System.out.println("Text: " + text.getText() + " at " + text.getLocation());
                else if (fragment instanceof ImageFragment image)
                    System.out.println("Image at " + image.getLocation());
            }
        }
    }
}
```

`toFlatIterable()` also returns fragments inside groups and templates. To read all text of a page, prefer `findText` ([search-replace-redact.md](search-replace-redact.md)): text in a PDF is often split into many fragments.
