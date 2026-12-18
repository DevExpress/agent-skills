# Export to PDF and Images

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Export a presentation to PDF (stream or channel), with or without hidden slides
- Set PDF metadata, compress or rasterize images, password-protect the PDF, attach files
- Render slides to PNG, JPEG, SVG, or other image files (previews, thumbnails)
- Make fonts available on a server and handle missing fonts
- Know which content PDF and image export leave out

## Export to PDF

`exportToPdf` writes every slide as one PDF page. Text stays real text (fonts are embedded), pictures keep their pixels.

```java
import com.devexpress.docs.presentation.Presentation;
import com.devexpress.docs.presentation.exports.PdfExportOptions;

import java.io.*;
import java.nio.channels.FileChannel;
import java.nio.file.*;

public class ExportToPdf {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            // 1. Default export to a stream
            try (OutputStream output = Files.newOutputStream(Path.of("deck.pdf"))) {
                presentation.exportToPdf(output);
            }

            // 2. Hide slide 2, export without hidden slides to a channel
            presentation.getSlides().get(1).setVisible(false);
            PdfExportOptions options = new PdfExportOptions();
            options.setExportHiddenSlides(false);
            try (FileChannel channel = FileChannel.open(Path.of("deck-visible.pdf"),
                    StandardOpenOption.CREATE, StandardOpenOption.WRITE, StandardOpenOption.TRUNCATE_EXISTING)) {
                presentation.exportToPdf(channel, options);
            }
        }
    }
}
```

| Overload | Notes |
|---|---|
| `exportToPdf(OutputStream)` | Default options |
| `exportToPdf(OutputStream, PdfExportOptions)` | |
| `exportToPdf(WritableByteChannel)` | Any NIO channel, e.g. `FileChannel` |
| `exportToPdf(WritableByteChannel, PdfExportOptions)` | |

- **Hidden slides are exported by default** (`getExportHiddenSlides()` is `true`). Call `setExportHiddenSlides(false)` to skip slides with `slide.getVisible() == false`.
- The API does not close the stream or channel you pass. Use try-with-resources.
- `PdfExportOptions` is in `com.devexpress.docs.presentation.exports`. The option types it uses (`EncryptionOptions`, `ImageQuality`, `MetadataExportMode`, `Attachment`) are in **`com.devexpress.docs.pdf`**. **Do not import `com.devexpress.docs.office.EncryptionOptions`**: that class encrypts the PPTX file (see [security.md](security.md)).
- Errors are thrown as `com.devexpress.system.JavaException` (unchecked) with the message "Cannot export the document to PDF."; the real reason is in `getCause()`.

## PdfExportOptions Members

| Member | Default | Notes |
|---|---|---|
| `setExportHiddenSlides(boolean)` | `true` | Presentation-specific |
| `getDocumentOptions()` | empty | `DocumentExportOptions`: `setAuthor`, `setTitle`, `setSubject`, `setKeywords`, `setApplication`, `setProducer` |
| `setMetadataExportMode(MetadataExportMode)` | `MERGE` | Where author/title/subject/keywords come from |
| `setConvertImagesToJpeg(boolean)` | `false` | Re-encode pictures as JPEG |
| `setImageQuality(ImageQuality)` | `HIGHEST` | JPEG quality: `LOWEST`, `LOW`, `MEDIUM`, `HIGH`, `HIGHEST` |
| `setRasterizeImages(boolean)` | `false` | Rasterize vector images (EMF/WMF/SVG pictures) |
| `setRasterizationResolution(int)` | `96` | DPI for rasterized images. **Values below 96 throw `ArgumentException`** |
| `setEncryptionOptions(com.devexpress.docs.pdf.EncryptionOptions)` | `null` | PDF passwords and permissions |
| `getAttachments()` | empty | `Collection<Attachment>` |
| `getSignatureOptions()` | | **Fails in the current build**, see [Digital Signatures](#digital-signatures) |
| `setNonEmbeddedFonts(String)` | `""` | Font names, separated by `;`, that are not embedded |
| `setShowPrintDialogOnOpen(boolean)` | `false` | The viewer opens the print dialog |

PDF/A and PDF/UA conformance options do not exist for presentation export.

## Optimize Images

```java
import com.devexpress.docs.pdf.ImageQuality;
import com.devexpress.docs.presentation.exports.PdfExportOptions;

PdfExportOptions options = new PdfExportOptions();
options.setConvertImagesToJpeg(true);          // pictures become JPEG streams
options.setImageQuality(ImageQuality.MEDIUM);
options.setRasterizeImages(true);              // vector pictures become bitmaps
options.setRasterizationResolution(150);       // DPI, minimum 96

try (OutputStream output = Files.newOutputStream(Path.of("small.pdf"))) {
    presentation.exportToPdf(output, options);
}
```

By default pictures are stored lossless (Flate), so a slide with a photo produces a bigger PDF than the PPTX. In a test, one 640 × 480 photo: 162 KB by default, 51 KB with `setConvertImagesToJpeg(true)` and `ImageQuality.LOW`.

## PDF Document Properties

```java
import com.devexpress.docs.pdf.MetadataExportMode;
import com.devexpress.docs.presentation.exports.PdfExportOptions;

PdfExportOptions options = new PdfExportOptions();
options.getDocumentOptions().setAuthor("John Doe");
options.getDocumentOptions().setTitle("Quarterly Review");
options.getDocumentOptions().setSubject("Q3 results");
options.getDocumentOptions().setKeywords("review, Q3, sales");
options.getDocumentOptions().setApplication("Report Service");
options.getDocumentOptions().setProducer("Example Corp.");
options.setMetadataExportMode(MetadataExportMode.MERGE);

try (OutputStream output = Files.newOutputStream(Path.of("with-metadata.pdf"))) {
    presentation.exportToPdf(output, options);
}
```

| `MetadataExportMode` | Author, title, subject, keywords in the PDF |
|---|---|
| `MERGE` (default) | Values set in `getDocumentOptions()`; empty ones are taken from `presentation.getDocumentProperties()` |
| `PDF_DOCUMENT_OPTIONS` | Only `getDocumentOptions()` values |
| `SOURCE_DOCUMENT_PROPERTIES` | Only the presentation's document properties; `getDocumentOptions()` values are ignored |

## Password-Protect the PDF

```java
import com.devexpress.docs.pdf.DocumentDataExtractionPermissions;
import com.devexpress.docs.pdf.DocumentInteractivityPermissions;
import com.devexpress.docs.pdf.DocumentModificationPermissions;
import com.devexpress.docs.pdf.DocumentPrintPermissions;
import com.devexpress.docs.pdf.EncryptionAlgorithm;
import com.devexpress.docs.pdf.EncryptionOptions;
import com.devexpress.docs.presentation.exports.PdfExportOptions;

EncryptionOptions encryption = new EncryptionOptions("OWNER_PASSWORD", "USER_PASSWORD");
encryption.setAlgorithm(EncryptionAlgorithm.AES_256);
encryption.setPrintPermissions(DocumentPrintPermissions.LOW_QUALITY);
encryption.setDataExtractionPermissions(DocumentDataExtractionPermissions.NOT_ALLOWED);
encryption.setModificationPermissions(DocumentModificationPermissions.NOT_ALLOWED);
encryption.setInteractivityPermissions(DocumentInteractivityPermissions.NOT_ALLOWED);

PdfExportOptions options = new PdfExportOptions();
options.setEncryptionOptions(encryption);
try (OutputStream output = Files.newOutputStream(Path.of("protected.pdf"))) {
    presentation.exportToPdf(output, options);
}
```

- **Import `com.devexpress.docs.pdf.EncryptionOptions` by its full name.** With both `import com.devexpress.docs.pdf.*;` and `import com.devexpress.docs.office.*;` the name `EncryptionOptions` is ambiguous and the code does not compile.
- Constructor order: **owner password first, then user (open) password**. The user password opens the file; the owner password unlocks all operations. If the owner password is empty or equals the user password, the password gives full access.
- **Defaults: `AES_128`, every permission `ALLOWED`.** Set each permission you want to block.

| Setter | Values |
|---|---|
| `setAlgorithm` | `EncryptionAlgorithm.AES_128`, `AES_256` |
| `setPrintPermissions` | `DocumentPrintPermissions.NOT_ALLOWED`, `LOW_QUALITY`, `ALLOWED` |
| `setModificationPermissions` | `DocumentModificationPermissions.NOT_ALLOWED`, `DOCUMENT_ASSEMBLING`, `ALLOWED` |
| `setDataExtractionPermissions` | `DocumentDataExtractionPermissions.NOT_ALLOWED`, `ACCESSIBILITY`, `ALLOWED` |
| `setInteractivityPermissions` | `DocumentInteractivityPermissions.NOT_ALLOWED`, `FORM_FILL_AND_SIGN`, `ALLOWED` |

**These modification + interactivity pairs are not supported and make `exportToPdf` throw `JavaException` ("Cannot export the document to PDF."):**

| Modification | Interactivity |
|---|---|
| `ALLOWED` | `NOT_ALLOWED` |
| `ALLOWED` | `FORM_FILL_AND_SIGN` |
| `DOCUMENT_ASSEMBLING` | `FORM_FILL_AND_SIGN` |
| `DOCUMENT_ASSEMBLING` | `ALLOWED` |

Encrypting the PPTX with `presentation.encrypt(...)` does not encrypt the exported PDF; only `setEncryptionOptions` does.

## Attach Files

```java
import com.devexpress.docs.pdf.Attachment;
import com.devexpress.docs.presentation.exports.PdfExportOptions;
import java.time.OffsetDateTime;

Attachment attachment = new Attachment("logo.png", Files.readAllBytes(Path.of("logo.png")));
attachment.setMimeType("image/png");
attachment.setDescription("Company logo");
attachment.setCreationDate(OffsetDateTime.now());       // required
attachment.setModificationDate(OffsetDateTime.now());   // required

PdfExportOptions options = new PdfExportOptions();
options.getAttachments().add(attachment);
try (OutputStream output = Files.newOutputStream(Path.of("with-attachment.pdf"))) {
    presentation.exportToPdf(output, options);
}
```

**Set both `setCreationDate` and `setModificationDate`.** Without them `exportToPdf` throws `NullPointerException` ("dateTime is null").

## Digital Signatures

`PdfExportOptions.getSignatureOptions()` (`setCertificate(InputStream | byte[] | KeyStore..., password)`, `setHashAlgorithm(HashAlgorithm.SHA_256)`, `setReason`, `setLocation`, `setContactInfo`, `setSignerName`, `setCertificationLevel`) is documented, but **in the current build every signed export throws `JavaException` ("Cannot export the document to PDF.", cause `NotSupportedException: Stream does not support reading.")** with a `FileOutputStream`, `Files.newOutputStream`, or a `FileChannel` (also opened with `READ`), and leaves a broken file.

Workaround: export without a signature, then sign the PDF with the PDF Document API for Java (`com.devexpress:devexpress-docs-pdf`): load it into `com.devexpress.docs.pdf.PdfDocument`, add a `SignatureField` with a `SignatureWidgetAnnotation` on a page (a zero-size `RectangleF` makes the signature invisible), call `document.addSignature(field, signatureOptions)`, then `document.save(output)`. See the PDF skill's `digital-signatures.md`.

## Export Slides to Images

`exportToImages` returns one `DXImage` per requested slide (`com.devexpress.drawing`). Close each image: it holds native memory.

```java
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class SlidesToPng {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Path outputDir = Path.of("slides");
            Files.createDirectories(outputDir);

            // All slides (hidden slides included), vector images at 96 DPI
            DXImage[] images = presentation.exportToImages();
            try {
                for (int i = 0; i < images.length; i++) {
                    images[i].save(outputDir.resolve("slide-" + (i + 1) + ".png").toString(), DXImageFormat.getPng());
                }
            } finally {
                for (DXImage image : images) image.close();
            }

            // Slides 1 and 3 as 300 DPI bitmaps, saved as JPEG to a stream
            ImageExportOptions options = new ImageExportOptions();
            options.setRasterize(true);
            options.setResolution(300);
            DXImage[] selected = presentation.exportToImages(options, 0, 2);
            for (int i = 0; i < selected.length; i++) {
                try (DXImage image = selected[i];
                     OutputStream output = Files.newOutputStream(outputDir.resolve("print-" + i + ".jpg"))) {
                    image.save(output, DXImageFormat.getJpeg());
                }
            }

            // Vector SVG of the first slide
            try (DXImage image = presentation.exportToImages(0)[0]) {
                image.save(outputDir.resolve("slide-1.svg").toString(), DXImageFormat.getSvg());
            }
        }
    }
}
```

| Overload | Exports |
|---|---|
| `exportToImages(int... slideIndexes)` | Listed slides (zero-based); no indexes = all slides |
| `exportToImages(ImageExportOptions options, int... slideIndexes)` | The same, with options |

| `ImageExportOptions` | Default | Notes |
|---|---|---|
| `setRasterize(boolean)` | `false` | `false`: vector `DXMetafile` (EMF); `true`: `DXBitmap` with the DPI stored in the image |
| `setResolution(float)` | `96` | DPI. Sets the pixel size: a 13.33 × 7.5 in (16:9) slide is 1280 × 720 px at 96 DPI (1279 × 720 for a vector image), 4000 × 2250 at 300 DPI |

- **Hidden slides are included**; `exportToImages` has no option to skip them. Pass the indexes of visible slides (`slide.getVisible()`).
- An index out of range throws `JavaException` ("Cannot export presentation slides as images.").
- **Always pass a `DXImageFormat` to `save`.** `save("slide.png")` without a format writes the image's own format (EMF for vector images) whatever the file extension.
- `DXImageFormat` getters: `getPng()`, `getJpeg()`, `getSvg()`, `getBmp()`, `getGif()`, `getTiff()`, `getEmf()`, `getWmf()`, `getIcon()`.
- `DXImage.save` overloads: `(String path, DXImageFormat)`, `(OutputStream, DXImageFormat)`, `(WritableByteChannel, DXImageFormat)`. `getWidth()`/`getHeight()` are pixels; `getHorizontalResolution()` is DPI.
- Vector images saved as PNG/JPEG are rendered at the export resolution; for print quality use `setRasterize(true)` with a higher `setResolution`.

## JPEG Pictures

JPEG pictures on slides render correctly in both PDF and image export with the default settings, in new and reloaded files. **No `com.devexpress.pdf.PdfRenderingSettings.setUseExternalDctDecoder(false)` call is needed** for the Presentation API: that setting only affects rendering of existing PDF files in the PDF Document API.

## Fonts

Export uses fonts installed on the machine. In a server or Docker container the presentation's fonts are often missing: the API substitutes another font, which changes line breaks and layout. Register font files before you load the presentation:

```java
import com.devexpress.docs.presentation.Presentation;
import com.devexpress.drawing.DXFontRepository;

import java.io.*;
import java.nio.file.*;

public class ExportWithFonts {
    public static void main(String[] args) throws Exception {
        // Fonts used by the deck (TTF, OTF with CFF outlines, TTC/OTC; not variable fonts)
        DXFontRepository.getInstance().addFont("fonts/BrandSans.ttf");

        // Called for fonts that are neither installed nor registered
        DXFontRepository.addQueryNotFoundFontEventHandler("missing-fonts", (sender, e) -> {
            System.out.println("Missing font: " + e.getRequestedFont());
            // e.setFontFileData(bytes) supplies the font data for this request
        });

        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             OutputStream output = Files.newOutputStream(Path.of("fonts.pdf"))) {
            presentation.exportToPdf(output);
        } finally {
            DXFontRepository.removeQueryNotFoundFontEventHandler("missing-fonts");
        }
    }
}
```

- `DXFontRepository` (`com.devexpress.drawing`) is process-wide: `addFont(String path | byte[] | InputStream | ReadableByteChannel)`, `getFonts()`, `getIsEmpty()`, `clear()`. Registered fonts are not saved into the PPTX.
- **A registered font wins over an installed font of the same family.** The family comes from the font file, not the file name: registering `ARIALN.TTF` (family "Arial", style "Narrow") turned all Arial text in the PDF into Arial Narrow. Register only the fonts the deck needs.
- A missing font does not throw: export succeeds with a substitute font. The handler receives `getRequestedFont()` (the name in the presentation); `getActualFont()` can be `null`.
- Fonts are embedded in the PDF as subsets. `setNonEmbeddedFonts("Calibri;Arial")` leaves the listed fonts out (smaller file; the viewer must have them).

## What Export Leaves Out

- **Not exported to PDF**: SmartArt diagrams, comments, fill overlay effects.
- Notes pages are not exported: the PDF has one page per slide.
- Shape hyperlinks become PDF links. URI links are exported only for `http`, `https`, and `mailto`. "Last viewed slide" and "end show" actions have no PDF equivalent and are dropped.
- Bullet formats that PDF export does not support are drawn as an Arabic number followed by a period ("1.").
- Slides with 3D charts need the LWJGL OpenGL natives on the classpath (`org.lwjgl:lwjgl-opengl:3.4.3` plus `:natives-<os>`) for PDF and image export, in addition to the `lwjgl` and `lwjgl-harfbuzz` natives every export needs.
- PDF/A and PDF/UA output are not available.

## API Reference

| Type | Package | Members |
|---|---|---|
| `Presentation` | `com.devexpress.docs.presentation` | `exportToPdf(...)`, `exportToImages(...)` |
| `PdfExportOptions` | `com.devexpress.docs.presentation.exports` | See [PdfExportOptions Members](#pdfexportoptions-members) |
| `ImageExportOptions` | `com.devexpress.docs.presentation` | `setRasterize`, `setResolution` |
| `DocumentExportOptions`, `EncryptionOptions`, `Attachment`, `SignatureOptions`, `ImageQuality`, `MetadataExportMode`, `EncryptionAlgorithm`, `Document*Permissions`, `HashAlgorithm` | `com.devexpress.docs.pdf` | PDF output settings |
| `DXImage`, `DXImageFormat`, `DXFontRepository` | `com.devexpress.drawing` | Image results, formats, fonts |
