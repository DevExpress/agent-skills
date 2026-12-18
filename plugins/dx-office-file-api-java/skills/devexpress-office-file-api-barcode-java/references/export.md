# Export Barcodes

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Write a barcode to a file, a stream, a channel, or a `DXImage`
- Pick an image format: PNG, SVG, JPEG, BMP, GIF, EMF, TIFF, or PDF
- Encode text with a charset, or binary data
- Generate many barcodes, also in parallel
- Place a barcode in a PDF document or a presentation

## Export Methods

| Method | Output |
|---|---|
| `export(text, OutputStream)` | PNG |
| `export(text, OutputStream, DXImageFormat)` | the given format |
| `export(text, Charset, OutputStream, DXImageFormat)` | text encoded with the charset |
| `export(byte[], OutputStream, DXImageFormat)` | binary data (needs a binary compaction mode) |
| `exportToImage(text[, Charset][, DXImageFormat])` | a `DXImage` in memory; without a format, a bitmap |
| `exportToPdf(text[, Charset], OutputStream)` | a one-page PDF |

Every `OutputStream` overload also exists for `WritableByteChannel`. The generator does not close the stream or channel: declare it in try-with-resources. Text must not be `null` or empty (`ArgumentException`).

## Formats

| `DXImageFormat` | Result | Notes |
|---|---|---|
| `getPng()` | PNG with the DPI from `setDpi` | Default of `export`. Best for screens and the web. |
| `getSvg()` | SVG (vector) | Scales without loss; width and height in px. |
| `getEmf()` | EMF (vector) | For Windows printing and Office documents. |
| `getWmf()` | the same EMF data | Use `getEmf()`. |
| `getJpeg()` | JPEG | Lossy: blurs bar edges. Avoid for barcodes. |
| `getBmp()`, `getGif()` | BMP, GIF | |
| `getTiff()` | TIFF | Needs `TiffCodecSettings.setBackend(TiffBackend.MANAGED)`; otherwise `TiffException: libtiff native library is not available`. |
| PDF (`exportToPdf`) | US Letter page (612 × 792 pt), the barcode at its real size inside 1-inch margins at the top left | For other page sizes or several barcodes per page, use the PDF Document API (below). |

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;
import com.devexpress.tiff.*;

import java.io.*;
import java.nio.file.*;

public class AllFormats {
    public static void main(String[] args) throws Exception {
        TiffCodecSettings.setBackend(TiffBackend.MANAGED);   // once, before the first TIFF export

        DataMatrixOptions options = new DataMatrixOptions();
        options.setShowText(false);
        options.setModuleSize(6);

        Path dir = Files.createDirectories(Path.of("output", "formats"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options)) {
            String data = "SN-DX-987654321";
            write(generator, data, dir.resolve("code.png"), DXImageFormat.getPng());
            write(generator, data, dir.resolve("code.svg"), DXImageFormat.getSvg());
            write(generator, data, dir.resolve("code.emf"), DXImageFormat.getEmf());
            write(generator, data, dir.resolve("code.tiff"), DXImageFormat.getTiff());
            try (OutputStream pdf = Files.newOutputStream(dir.resolve("code.pdf"))) {
                generator.exportToPdf(data, pdf);
            }
        }
    }

    static void write(BarcodeGenerator generator, String data, Path file, DXImageFormat format) throws IOException {
        try (OutputStream output = Files.newOutputStream(file)) {
            generator.export(data, output, format);
        }
    }
}
```

## DXImage in Memory

`exportToImage` returns a `DXImage` that you must close. Save it **with a format**: a vector image (`exportToImage(text, DXImageFormat.getSvg())` or EMF) saved with `image.save(path)` keeps its own format, whatever the file extension.

```java
try (BarcodeGenerator generator = new BarcodeGenerator(options);
     DXImage image = generator.exportToImage("SN-DX-987654321", DXImageFormat.getPng())) {
    System.out.println(image.getWidth() + " x " + image.getHeight() + " px");
    image.save("output/preview.png", DXImageFormat.getPng());
}
```

## Text Encoding and Binary Data

- `export(String, ...)` without a charset: QR Code encodes UTF-8; 1D symbologies take the characters of their character set ([symbologies.md](symbologies.md#input-rules)).
- `export(String, Charset, ...)`: the text is converted to bytes with the charset. Use it for non-ASCII text in 2D codes (`StandardCharsets.UTF_8`), or `ISO_8859_1` for readers that expect Latin-1.
- `export(byte[], ...)`: raw bytes. Only these modes encode them: `QRCodeCompactionMode.BYTE`, `DataMatrixCompactionMode.BINARY`, `PDF417CompactionMode.BINARY`, `AztecCodeCompactionMode.BINARY`. Default modes give an empty or unreadable symbol (Aztec throws `Msg_InvalidBarcodeEmptyText`), and 1D symbologies ignore the bytes.

```java
DataMatrixOptions options = new DataMatrixOptions();
options.setCompactionMode(DataMatrixCompactionMode.BINARY);
options.setShowText(false);
byte[] payload = java.util.HexFormat.of().parseHex("0201FF41421080");
try (BarcodeGenerator generator = new BarcodeGenerator(options);
     OutputStream output = Files.newOutputStream(Path.of("output", "binary.png"))) {
    generator.export(payload, output, DXImageFormat.getPng());
}
```

## Many Barcodes

- Reuse one `BarcodeGenerator` for a batch of the same type: each export reads the current options, so you can change options between exports (for example, the footer text).
- **One generator per thread.** Concurrent exports from one generator throw `NullPointerException` or draw another thread's data.
- Run exports on threads of an `ExecutorService` created by your code, or export once on the main thread first. When the first export of the process runs on a `ForkJoinPool.commonPool()` thread (`parallelStream()`) in an environment with its own class loader (`mvn exec:java`, application servers), it throws `IllegalStateException: Cannot find class 'com.devexpress.drawing.skia.internal.SkiaGraphicsBackend'`.
- Catch `RuntimeException` per item, log the item and the `Msg_...` key, and continue, so one bad value does not stop the batch. Export each item into memory (`ByteArrayOutputStream`) and write the file only after `export()` succeeds: a stream opened on the file first leaves an empty file when the export fails.
- Split the batch into one part per worker. Each worker creates its generator in `try`-with-resources, so the generator is closed when the worker ends. Shut down the executor in `finally`.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;

public class ParallelBatch {
    public static void main(String[] args) throws Exception {
        List<String> serials = new ArrayList<>();
        for (int i = 1; i <= 100; i++) serials.add(String.format("SN-%05d", i));
        Path dir = Files.createDirectories(Path.of("output", "serials"));

        int threads = 4;
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        try {
            List<Future<Integer>> workers = new ArrayList<>();
            for (int w = 0; w < threads; w++) {
                List<String> part = serials.subList(w * serials.size() / threads, (w + 1) * serials.size() / threads);
                workers.add(pool.submit(() -> exportAll(part, dir)));
            }
            int failed = 0;
            for (Future<Integer> worker : workers) failed += worker.get();
            System.out.println("Failed: " + failed);
        } finally {
            pool.shutdown();
        }
    }

    // Runs on one worker thread: one generator, closed when the part is done
    static int exportAll(List<String> serials, Path dir) {
        DataMatrixOptions options = new DataMatrixOptions();
        options.setShowText(false);
        options.setModuleSize(5);
        int failed = 0;
        try (BarcodeGenerator generator = new BarcodeGenerator(options)) {
            for (String serial : serials) {
                try {
                    ByteArrayOutputStream png = new ByteArrayOutputStream();
                    generator.export(serial, png, DXImageFormat.getPng());
                    Files.write(dir.resolve(serial + ".png"), png.toByteArray());
                } catch (RuntimeException | IOException e) {
                    failed++;
                    System.err.println(serial + ": " + e.getMessage());
                }
            }
        }
        return failed;
    }
}
```

## Place a Barcode in a PDF Document

Use `devexpress-docs-pdf` (same DevExpress version, see the `devexpress-office-file-api-pdf-java` skill). Export a PNG with large modules and draw it at the physical size you need: `setScaleX` and `setScaleY` set the drawn width and height in points (72 pt = 1 inch) **for an image with the default 96 DPI**. `ImageFragment` multiplies them by 96 / image DPI, so a barcode exported with `setDpi(300)` comes out at 32% of the size. Keep the default DPI for images you place in a PDF, or multiply the scale by `dpi / 96`.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class TicketPdf {
    public static void main(String[] args) throws Exception {
        QRCodeOptions options = new QRCodeOptions();
        options.setShowText(false);
        options.setModuleSize(10);            // large modules: sharp when scaled down; keep the default 96 DPI

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             DXImage qr = generator.exportToImage("https://example.com/ticket/42", StandardCharsets.UTF_8, DXImageFormat.getPng());
             PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A6);
            ImageFragment fragment = new ImageFragment(qr);
            fragment.setLocation(new PointF(77, 200));    // bottom-left corner, in points from the bottom-left of the page
            fragment.setScaleX(144);                      // 2 inches wide
            fragment.setScaleY(144);
            page.addFragment(fragment);
            try (OutputStream output = Files.newOutputStream(Path.of("output", "ticket.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Place a Barcode in a Presentation

Use `devexpress-docs-presentation` (see the `devexpress-office-file-api-presentation-java` skill). Slide units are 1/300 inch; keep the `DXImage` open until the presentation is saved.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.*;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class FeedbackSlide {
    public static void main(String[] args) throws Exception {
        QRCodeOptions options = new QRCodeOptions();
        options.setShowText(false);
        options.setModuleSize(10);

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             DXImage qr = generator.exportToImage("https://example.com/feedback", DXImageFormat.getPng());
             Presentation presentation = new Presentation()) {
            Slide slide = presentation.getSlides().get(0);
            slide.getShapes().add(new PictureShape(qr, new RectangleF(3000, 1250, 750, 750)));   // 2.5 × 2.5 in
            try (OutputStream output = Files.newOutputStream(Path.of("output", "feedback.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }
    }
}
```

## Printing

`BarcodeGenerator.print(...)` does nothing in this version: it returns without printing and without an error. Export to PDF and print the file with the system tools or `java.awt.print`.
