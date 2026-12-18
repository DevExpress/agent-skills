# Size, Layout, and Appearance

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Size a barcode for a screen or a printer: module size, DPI, units, image size
- Add a quiet zone, padding, a border, a header, or a footer
- Rotate a barcode, change colors, fonts, and the human-readable text

## How Size Works

| Setting | Default | Meaning |
|---|---|---|
| `setUnit(DXGraphicsUnit)` | `PIXEL` | Unit of module size, bar height, width, height, padding, and border width. Also `INCH`, `MILLIMETER`, `POINT`, `DOCUMENT` (1/300 inch). |
| `setDpi(float)` | 96 | Converts the unit to pixels and is written to the PNG as its resolution. With `PIXEL`, a higher DPI also makes the image larger (module size is in 96-DPI pixels). |
| `setModuleSize(float)` | 2 | Width of the narrowest bar (1D) or of one cell (2D). |
| `setBarHeight(float)` | 50 | Height of the bars of 1D barcodes, without the text. |
| `setSizeMode(SizeMode)` | `AUTO` | `AUTO`: the image size follows from the module size. `BARCODE_IMAGE`: the barcode is stretched to `setWidth` × `setHeight`. |
| `setWidth`, `setHeight` | 0 | Image size. When set, the barcode is stretched to it in **both** size modes. Set both or neither: `BARCODE_IMAGE` with one of them 0 throws `Msg_CantFitBarcodeToControlBounds`. |

Defaults give screen-size images: a short QR code is 46 × 46 px, a Code 128 with 8 characters is 224 × 71 px.

### Size for a Printer

A barcode prints sharply only when every module is a whole number of printer dots. Pick the printer DPI and a module size in dots, then convert:

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.*;

import java.io.*;
import java.nio.file.*;

public class PrinterSize {
    public static void main(String[] args) throws Exception {
        int printerDpi = 300;
        int dotsPerModule = 4;                          // 4 dots at 300 DPI = 0.0133 in = 0.34 mm

        Code128Options options = new Code128Options();
        options.setDpi(printerDpi);
        options.setUnit(DXGraphicsUnit.INCH);
        options.setModuleSize((float) dotsPerModule / printerDpi);
        options.setBarHeight(0.6f);                     // inches
        float quietZone = 10f * dotsPerModule / printerDpi;
        options.setPadding(new com.devexpress.docs.Padding(quietZone, 0, quietZone, 0));   // left, top, right, bottom

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "label-300dpi.png"))) {
            generator.export("SHIP-2026-000481", output, DXImageFormat.getPng());
        }
    }
}
```

- Avoid module sizes that give fractional dots (0.015 in at 300 DPI = 4.5 dots): printers round bars differently and scanners fail.
- Common minimums: EAN/UPC at 100% = 0.33 mm module; QR code module of 0.5 mm or more for phone scanning; Data Matrix on parts 0.25 mm or more.
- SVG, EMF, and PDF are vector: they scale without loss. Raster formats (PNG, JPEG, BMP, GIF) must be generated at the target resolution; do not enlarge a small PNG.

### Exact Image Size

Use `SizeMode.BARCODE_IMAGE` when a layout slot has a fixed size, and check that the module stays large enough: the API does not report a barcode that is too dense to scan.

```java
QRCodeOptions options = new QRCodeOptions();
options.setShowText(false);
options.setSizeMode(SizeMode.BARCODE_IMAGE);
options.setWidth(300);
options.setHeight(300);           // PNG of exactly 300 × 300 px
```

For 1D barcodes in a fixed slot, compute an integer module size instead (`slotWidth / moduleCount`) and use `SizeMode.AUTO`: stretching gives bars of uneven width.

## Quiet Zone, Padding, and Margin

Scanners need an empty area around a barcode: at least 10 modules left and right of 1D barcodes, 4 modules around a QR code, 1 module around Data Matrix.

- QR Code and Micro QR Code add it: `setIncludeQuietZone(true)` (default).
- **1D barcodes have no quiet zone**: the bars start at the first pixel. Add it with `setPadding(new Padding(left, top, right, bottom))` when the image is placed on a colored background, next to other content, or with a border.
- `setPadding` and `setMargin` both add white space around the barcode inside the image. `new Padding(all)` sets all four sides; `new Padding(left, top, right, bottom)` sets each side. Values use the unit of `setUnit`.

## Human-Readable Text

| Setting | Default | Notes |
|---|---|---|
| `setShowText(boolean)` | `true` | Also for 2D codes; set `false` for QR Code, Data Matrix, PDF417, and Aztec unless asked. |
| `setTextFont(DXFont)` | Arial 10 pt | `new DXFont("Consolas", 12, DXFontStyle.BOLD)`. A missing font is replaced without an error. |
| `setCodeTextHorizontalAlignment(DXStringAlignment)` | `CENTER` | `NEAR`, `CENTER`, `FAR` |
| `setCodeTextVerticalAlignment(DXStringAlignment)` | `FAR` | Vertical alignment of the text in its line |
| `setWordWrap(boolean)` | `true` | Wraps long text to the barcode width |

The text shows the data you passed (EAN and UPC: with the check digit). To show other text, turn it off and use a footer.

## Header and Footer

`BarcodeLabel` adds a line of text above (`setHeader`) or below (`setFooter`) the barcode, inside the image.

```java
import com.devexpress.docs.Padding;
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class ShippingLabel {
    public static void main(String[] args) throws Exception {
        BarcodeLabel header = new BarcodeLabel();
        header.setText("SHIP TO: Contoso GmbH, Berlin");
        header.setFont(new DXFont("Arial", 12, DXFontStyle.BOLD));   // default: Times New Roman 8 pt
        header.setAlignment(DXStringAlignment.NEAR);
        header.setPadding(new Padding(4));

        BarcodeLabel footer = new BarcodeLabel();
        footer.setText("Box 1 of 3");
        footer.setForeColor(Color.getDimGray());

        Code128Options options = new Code128Options();
        options.setModuleSize(3);
        options.setBarHeight(80);
        options.setPadding(new Padding(30, 10, 30, 10));
        options.setHeader(header);
        options.setFooter(footer);

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "box-1.png"))) {
            generator.export("PO-4589-BOX-1", output, DXImageFormat.getPng());
        }
    }
}
```

The Fluent API has shortcuts: `Code128OptionsBuilder.create().withHeader("SHIP TO: Berlin").withFooter("Box 1 of 3")`.

## Colors

```java
options.setForeColor(Color.fromArgb(0, 51, 102));   // bars: dark
options.setBackColor(Color.getWhite());             // background: light; Color.getTransparent() for a transparent PNG
```

Keep dark bars on a light background with high contrast. Inverted codes (light on dark) and red bars on white do not scan with many scanners. `Color` is `com.devexpress.system.drawing.Color`, not `java.awt.Color`.

## Border

```java
options.setBorderWidth(2);
options.setBorderColor(Color.getBlack());
options.setSides(BorderSide.ALL);                   // default NONE: no border is drawn
options.setBorderStyle(BorderStyle.OUTSET);         // INSET, OUTSET, CENTER (default)
options.setBorderDashStyle(BorderDashStyle.SOLID);  // DASH, DOT, DASH_DOT, DASH_DOT_DOT, DOUBLE
options.setPadding(new Padding(20));                // keep the border away from the bars
```

A border drawn directly next to the bars of a 1D barcode makes it unreadable: add padding of at least the quiet zone.

## Rotation

`setRotationAngle(degrees)` rotates the barcode; the image grows to fit. Use multiples of 90 for print: other angles are antialiased and scan poorly.

```java
options.setRotationAngle(90);   // vertical Code 128 for the side of a box
```
