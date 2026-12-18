# Text Recognition (OCR)

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) and its OCR library (`devexpress-docs-ocr`) are a Community Technology Preview. Do not use them in mission-critical production applications.

## When you need to:
- Make a scanned PDF searchable (invisible text over the page images)
- Extract text from scanned PDF pages or images (per page, per region, with confidence)
- Recognize only some pages or page areas
- Convert scanned images (PNG, JPEG, multi-page TIFF) to a searchable PDF
- Recognize many documents in parallel
- Check which languages and characters the built-in model reads

## Setup

OCR is a separate artifact, `com.devexpress:devexpress-docs-ocr`, in package `com.devexpress.docs.ocr`. It brings `devexpress-docs-pdf` and ONNX Runtime (`com.microsoft.onnxruntime:onnxruntime`, with native libraries for Windows x64, Linux x64/arm64, and macOS arm64) transitively. The recognition models are inside the jar: no Tesseract, no language data files, no cloud service, no extra download.

```xml
<dependency>
    <groupId>com.devexpress</groupId>
    <artifactId>devexpress-docs-ocr</artifactId>
    <version>${devexpress.version}</version>   <!-- the same version as devexpress-docs-pdf -->
</dependency>
```

Keep the Skija and LWJGL runtime dependencies from [getting-started.md](getting-started.md): the OCR engine renders pages with them. Gradle: `implementation("com.devexpress:devexpress-docs-ocr:26.2.3")`.

The main types:

| Type | Role |
|---|---|
| `DocTrOcrProvider` | Built-in recognizer. The constructor loads the models (about 0.5 s). Thread-safe, `AutoCloseable`: create one, reuse it, close it at the end |
| `OcrEngine(IOcrProvider)` | Renders pages or extracts images, calls the provider, builds results. Stateless; it does not close the provider |
| `PdfDocumentRecognitionResult` | `getPageResults()`, `getText()`, `applyToDocument()`, `toPdf()` |
| `PdfPageRecognitionResult` | `getPageIndex()`, `getText()`, `getTextFragments()`, `getRegionGroups()`, `applyToPage()`, `toPdfPage()` |
| `PdfTextFragment` / `PdfTextLine` / `PdfTextWord` | `getText()`, `getBounds()` (page points, bottom-left origin), `getConfidence()` (0-1 or `null`) |
| `ImageRecognitionResult(s)` | Results for `recognizeImage` / `recognizeImages`; bounds in pixels, top-left origin; `toPdf(...)` |

**JPEG scans**: call `PdfRenderingSettings.setUseExternalDctDecoder(false)` before you recognize PDF files. Most scanners store pages as JPEG (DCT) images. Without the call, `RENDERED_PAGE` recognition returns **empty text without an error**, and `EMBEDDED_IMAGES` recognition throws `NullPointerException` (`PdfImagePlacement.getImage() is null`) ([getting-started.md](getting-started.md#jpeg-images-inside-pdf-files)).

## Make a Scanned PDF Searchable

`recognizePdfDocument` does not change the document. `applyToDocument()` adds the recognized words to the pages as invisible text (text render mode 3): viewers show the scan and can search and select the text. Save to a new file. This example recognizes every page: for files with born-digital pages, see [Do Not Recognize Text Twice](#do-not-recognize-text-twice).

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;

public class MakeSearchable {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);   // scans are usually JPEG
        try (DocTrOcrProvider provider = new DocTrOcrProvider();
             InputStream input = Files.newInputStream(Path.of("scan.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            OcrEngine engine = new OcrEngine(provider);
            PdfDocumentRecognitionResult result = engine.recognizePdfDocument(document);
            result.applyToDocument();

            SaveOptions saveOptions = new SaveOptions();
            saveOptions.setSaveMode(SaveMode.REWRITE);   // see "Signed input files" below
            try (OutputStream output = Files.newOutputStream(Path.of("scan-searchable.pdf"))) {
                document.save(output, saveOptions);
            }
        }
    }
}
```

`result.toPdf()` creates a new searchable `PdfDocument` and keeps the source unchanged; close the new document too. `getPageResults().get(i).applyToPage()` changes one page.

**Signed input files**: the recognized text is new page content, and the default `SaveMode.AUTO` silently drops page content changes on a signed file: the output has the signature but no text, and is not searchable. Save with `SaveMode.REWRITE`, as above. It keeps the text and removes the existing signatures, which no longer match the content anyway. For unsigned files, both modes give the same result. Sign the searchable file again if it must stay signed ([digital-signatures.md](digital-signatures.md#save-signed-documents)).

## Do Not Recognize Text Twice

`RENDERED_PAGE` recognition reads what the page shows, so it reads real text too, and invisible OCR text is not drawn. Recognizing a page that already has text and applying the result again **duplicates the text**: after two runs, `findText("Payment")` finds two matches. For mixed documents (some pages born digital, some scanned) or files that may already be searchable, recognize only pages without text fragments, including fragments inside groups and templates:

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class SearchableMixed {
    static boolean hasText(Page page) {
        for (PageFragment fragment : page.getFragments().toFlatIterable())   // includes text in groups and templates
            if (fragment instanceof TextFragment) return true;
        return false;
    }

    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (DocTrOcrProvider provider = new DocTrOcrProvider();
             InputStream input = Files.newInputStream(Path.of("scan.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            List<Integer> scanned = new ArrayList<>();
            for (int i = 0; i < document.getPages().size(); i++)
                if (!hasText(document.getPages().get(i))) scanned.add(i);
            if (!scanned.isEmpty()) {
                int[] pageIndices = scanned.stream().mapToInt(Integer::intValue).toArray();
                new OcrEngine(provider).recognizePdfDocument(document, null, pageIndices).applyToDocument();
            }
            SaveOptions saveOptions = new SaveOptions();
            saveOptions.setSaveMode(SaveMode.REWRITE);   // keeps the text in signed files too
            try (OutputStream output = Files.newOutputStream(Path.of("scan-searchable.pdf"))) {
                document.save(output, saveOptions);
            }
        }
    }
}
```

`PdfDocumentRecognitionMode.EMBEDDED_IMAGES` recognizes only the images on a page and ignores its text, so it does not read born-digital text again (see [Recognition Mode and Resolution](#recognition-mode-and-resolution)). It does not detect an earlier OCR layer: the scan image is unchanged, so a searchable scan gets a second layer of the same words. Use it without the `hasText` check only for scans that have never been through OCR.

If a file already has duplicated OCR text, do not try to fix it with another OCR run: recognize again from the original scan.

## Extract Text

`PdfDocumentRecognitionResult.getText()` joins all pages with a single line break and no page marker. For per-page output, use `getPageResults()`; each item has the zero-based `getPageIndex()` of the source page. `getText()` of a page joins fragments with line breaks; a fragment joins lines with line breaks, a line joins words with spaces.

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class ExtractScanText {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (DocTrOcrProvider provider = new DocTrOcrProvider();
             InputStream input = Files.newInputStream(Path.of("scan.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            OcrEngine engine = new OcrEngine(provider);

            // Pages 2 and 3 only (zero-based); null options = defaults
            PdfDocumentRecognitionResult result = engine.recognizePdfDocument(document, null, new int[] { 1, 2 });

            StringBuilder text = new StringBuilder();
            for (PdfPageRecognitionResult page : result.getPageResults()) {
                text.append("=== Page ").append(page.getPageIndex() + 1).append(" ===\n");
                text.append(page.getText()).append("\n");
            }
            Files.writeString(Path.of("scan.txt"), text, StandardCharsets.UTF_8);

            // Lines, words, bounds (points, bottom-left origin), and confidence
            for (PdfPageRecognitionResult page : result.getPageResults())
                for (PdfTextFragment fragment : page.getTextFragments())
                    for (PdfTextLine line : fragment.getLines())
                        for (PdfTextWord word : line.getWords()) {
                            Float confidence = word.getConfidence();
                            if (confidence != null && confidence < 0.8f)
                                System.out.printf("Page %d: check '%s' at %s (%.0f%%)%n",
                                        page.getPageIndex() + 1, word.getText(), word.getBounds(), confidence * 100);
                        }
        }
    }
}
```

- An index outside the document throws `ArgumentException: '5' is not a valid value for 'pageIndices'`. Validate indexes against `document.getPages().size()`.
- Line and fragment confidence is the lowest word confidence. OCR text is not exact: compare values with some tolerance and report low-confidence words instead of trusting them.
- `getTextRotationAngle()` of a fragment returns the clockwise text angle (0, 90, 180, 270), or `null` when orientation detection is off.

## Recognition Mode and Resolution

| Option | Default | Notes |
|---|---|---|
| `setRecognitionMode(PdfDocumentRecognitionMode.RENDERED_PAGE)` | yes | Renders the whole page and reads everything it shows |
| `setRecognitionMode(PdfDocumentRecognitionMode.EMBEDDED_IMAGES)` | | Reads each page image at its own resolution; ignores page text and vector content |
| `setResolution(float dpi)` | 300 (`DEFAULT_RESOLUTION`) | `RENDERED_PAGE` only. Lower values (150) are faster and often enough for 10 pt and larger text |
| `setRegions(List<RectangleF>)` | `null` | Page areas to read, see below |

## Recognize Page Regions

Regions are in page points with the origin at the **bottom-left** corner, like all PDF coordinates. "The top 100 points" is `y = cropBox.getY() + cropBox.getHeight() - 100`; `new RectangleF(0, 0, width, 100)` is the bottom of the page. The regions apply to every recognized page; if page sizes differ, recognize each page separately with regions from its own crop box (`recognizePdfDocument(document, options, new int[] { i })`). `getRegionGroups()` has one `PdfRegionGroup` per region in the same order (`null` without regions).

**Turn off orientation detection for regions** on upright pages: on a narrow strip the orientation model can decide the text is upside down and return garbage such as `ueos eur ,o OM abed` for "Page two of the scan".

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class ReadHeaders {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        DocTrOcrProviderOptions providerOptions = new DocTrOcrProviderOptions();
        providerOptions.setDetectPageOrientation(false);   // pages are upright; required for reliable regions

        try (DocTrOcrProvider provider = new DocTrOcrProvider(providerOptions);
             InputStream input = Files.newInputStream(Path.of("scan.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            RectangleF page = document.getPages().get(0).getCropBox();
            PdfDocumentRecognitionOptions options = new PdfDocumentRecognitionOptions();
            options.setRegions(List.of(new RectangleF(page.getX(), page.getY() + page.getHeight() - 140,
                    page.getWidth(), 140)));   // the top 140 pt

            PdfDocumentRecognitionResult result = new OcrEngine(provider).recognizePdfDocument(document, options);
            for (PdfPageRecognitionResult pageResult : result.getPageResults())
                System.out.println("Page " + (pageResult.getPageIndex() + 1) + ": "
                        + pageResult.getRegionGroups().get(0).getText().replace('\n', ' '));
        }
    }
}
```

## Images to a Searchable PDF

`DXImage.fromStream` reads PNG and JPEG. For TIFF it **returns `null` without an error**, and multi-page TIFF is the usual scanner and fax format: read TIFF frames with `javax.imageio` (JDK 9+ reads TIFF) and pass each frame as PNG bytes. `recognizeImages` returns one result per image; `toPdf(new PdfGenerationOptions(DXPaperKind.A4))` makes one A4 page per image (the image is scaled down to fit). Without a paper kind, each page has the image size in points (1 px = 0.75 pt). `setAdjustContentRotation(true)` rotates pages whose recognized text is sideways so that the text reads upright. Keep the images open until the PDF is saved.

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.drawing.printing.DXPaperKind;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.io.*;
import java.nio.file.*;
import java.util.*;
import java.util.stream.*;

public class ImagesToSearchablePdf {
    // DXImage.fromStream returns null for TIFF: convert every TIFF frame to PNG first
    static void addImages(Path file, List<DXImage> images) throws IOException {
        String name = file.getFileName().toString().toLowerCase();
        if (!name.endsWith(".tif") && !name.endsWith(".tiff")) {
            try (InputStream input = Files.newInputStream(file)) {
                DXImage image = DXImage.fromStream(input);
                if (image == null) throw new IOException("Unsupported image: " + file);
                images.add(image);
            }
            return;
        }
        try (ImageInputStream input = ImageIO.createImageInputStream(file.toFile())) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) throw new IOException("No TIFF reader for " + file);
            ImageReader reader = readers.next();
            try {
                reader.setInput(input);
                for (int i = 0; i < reader.getNumImages(true); i++) {
                    ByteArrayOutputStream png = new ByteArrayOutputStream();
                    ImageIO.write(reader.read(i), "png", png);
                    images.add(DXImage.fromStream(new ByteArrayInputStream(png.toByteArray())));
                }
            } finally {
                reader.dispose();
            }
        }
    }

    public static void main(String[] args) throws Exception {
        List<Path> files;
        try (Stream<Path> paths = Files.list(Path.of("Images"))) {
            files = paths.filter(p -> p.toString().toLowerCase().matches(".*\\.(png|jpe?g|tiff?)$")).sorted().toList();
        }
        List<DXImage> images = new ArrayList<>();
        try (DocTrOcrProvider provider = new DocTrOcrProvider()) {
            for (Path file : files) addImages(file, images);
            ImageRecognitionResults results = new OcrEngine(provider).recognizeImages(images);

            PdfGenerationOptions options = new PdfGenerationOptions(DXPaperKind.A4);
            options.setAdjustContentRotation(true);
            try (PdfDocument document = results.toPdf(options);
                 OutputStream output = Files.newOutputStream(Path.of("scans.pdf"))) {
                document.save(output);
            }
        } finally {
            for (DXImage image : images) image.close();
        }
    }
}
```

`ImageRecognitionOptions.setRegions(...)` takes rectangles in **pixels, top-left origin** (unlike PDF regions). `ImageRecognitionResult.toPdfPage(options)` returns a `Page` that you can add to an existing document.

## Parallel Recognition

One `DocTrOcrProvider` and one `OcrEngine` can serve all threads; give each task its own `PdfDocument`. Use an `ExecutorService`. **Do not use `parallelStream()`**: under `mvn exec:java` and other hosts that load the application with their own class loader, common fork-join pool threads do not see that class loader, and recognition fails with `IllegalStateException: Cannot find class 'com.devexpress.pdf.drawing.skia.PdfSkiaDocumentRenderer'`.

```java
import com.devexpress.docs.ocr.*;
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import java.util.stream.*;

public class OcrFolder {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        List<Path> files;
        try (Stream<Path> paths = Files.list(Path.of("Documents"))) {
            files = paths.filter(p -> p.toString().toLowerCase().endsWith(".pdf")).sorted().toList();
        }
        Files.createDirectories(Path.of("output"));

        int threads = Math.max(1, Runtime.getRuntime().availableProcessors() / 2);
        try (DocTrOcrProvider provider = new DocTrOcrProvider()) {
            OcrEngine engine = new OcrEngine(provider);
            ExecutorService pool = Executors.newFixedThreadPool(threads);
            try {
                List<Future<?>> tasks = new ArrayList<>();
                for (Path file : files)
                    tasks.add(pool.submit(() -> {
                        try (InputStream input = Files.newInputStream(file);
                             PdfDocument document = new PdfDocument(input)) {
                            String text = engine.recognizePdfDocument(document).getText();
                            String name = file.getFileName().toString().replaceFirst("(?i)\\.pdf$", ".txt");
                            Files.writeString(Path.of("output", name), text, StandardCharsets.UTF_8);
                        }
                        return null;
                    }));
                for (Future<?> task : tasks) task.get();   // rethrows failures
            } finally {
                pool.shutdownNow();   // after a failure, cancel the queued tasks
                boolean interrupted = false;
                while (true) {        // wait for running tasks: the provider closes after this block
                    try { if (pool.awaitTermination(1, TimeUnit.MINUTES)) break; }
                    catch (InterruptedException e) { interrupted = true; }
                }
                if (interrupted) Thread.currentThread().interrupt();
            }
        }
    }
}
```

`DocTrOcrProviderOptions.setThreadCount(n)` sets the threads each model uses for one image (0 = ONNX Runtime decides). `close()` waits for running recognitions; recognizing with a closed provider throws `ObjectDisposedException`. That is why the `finally` block waits for the pool: `pool.shutdown()` alone returns at once, and when a `task.get()` throws, the queued tasks start after the provider is closed.

## Languages and Characters

There is no language setting. The built-in model reads digits, Latin letters, the French accented letters (à â é è ê ë î ï ô ù û ü ç and their capitals), ASCII punctuation, °, and $ £ € ¥ ¢ ฿: English and French text. Other letters come back as look-alikes (`Größe` → `GroBe`), and non-Latin scripts (Cyrillic, Greek, CJK) come back as garbage. Tell the developer this before promising German, Spanish, or other languages.

For other alphabets, load a docTR model exported to ONNX and pass it to `DocTrOcrProviderOptions.setRecognitionModel(...)`:

| Constructor | Arguments |
|---|---|
| `new DocTrCustomRecognitionModel(InputStream or byte[], height, width, float[] mean, float[] std, String alphabet)` | Input size in pixels, RGB normalization (fractions 0-1), the model's alphabet |
| `... , DocTrRecognitionArchitecture.CRNN or PARSEQ)` | The model architecture (overload) |
| `new DocTrCustomModel(InputStream or byte[], height, width, mean, std)` | For `setDetectionModel` and `setPageOrientationModel` |

The model publisher's JSON config gives these values. To use another OCR engine, implement `IOcrProvider.recognizeText(DXImage)` and build results with `ImageTextFragmentFactory` (`createWord`, `createLineFromWords`, `createFragmentFromLines`; bounds in image pixels).

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Recognized text is empty for a scanned PDF, no error | JPEG page images, external decoder missing | `PdfRenderingSettings.setUseExternalDctDecoder(false)` before recognition |
| `NullPointerException ... PdfImagePlacement.getImage() is null` in `EMBEDDED_IMAGES` mode | Same | Same |
| `Cannot find class 'com.devexpress.pdf.drawing.skia.PdfSkiaDocumentRenderer'` | Recognition runs on `parallelStream()` / common fork-join pool threads | Use an `ExecutorService` |
| Every word appears twice in search results | OCR applied to a page that already had text, or applied twice (in any recognition mode) | Recognize again from the original scan; recognize only pages without `TextFragment`s |
| Region text is reversed (`ueos eur`) | Orientation detection on a narrow region | `DocTrOcrProviderOptions.setDetectPageOrientation(false)` |
| Region returns nothing | Region measured from the top | PDF regions use a bottom-left origin |
| `ArgumentException: '5' is not a valid value for 'pageIndices'` | Page index out of range | Zero-based indexes below `getPages().size()` |
| `NullPointerException` on `image.getWidth()` / `close()`, or an image is skipped | `DXImage.fromStream` returned `null` for a TIFF file | Read TIFF frames with `javax.imageio` and pass PNG bytes |
| `Cannot access a disposed object. Object name: 'SKBitmap'` on save | A `DXImage` was closed before the PDF was saved | Close images after `save` |
| `ObjectDisposedException` | Provider closed before recognition finished | Keep the provider open until all tasks complete |
| ä, ö, ñ, ß, or Cyrillic misread | Built-in alphabet is English/French | Custom recognition model |
