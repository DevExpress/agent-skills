# Reduce PDF File Size

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Compress or downsample images in a PDF (brochures, scans, photo reports)
- Remove metadata, attachments, JavaScript, thumbnails, bookmarks, or tags
- Make a lighter copy for e-mail or upload

**Before you start**: call `PdfRenderingSettings.setUseExternalDctDecoder(false)` once. Images already stored as JPEG must be decoded to be recompressed, and without this call `optimize` and `compressImages` throw `libturbojpeg native library is not available` ([getting-started.md](getting-started.md#jpeg-images-inside-pdf-files)).

## Optimize a Document

`optimize(OptimizationOptions)` applies the selected clean-up and image compression and returns `true` if it changed anything. All options are off by default: `optimize(new OptimizationOptions())` changes nothing.

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;

public class ShrinkBrochure {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            ImageCompressionOptions images = new ImageCompressionOptions();
            images.setCompressionType(ImageCompressionType.JPEG);
            images.setJpegQuality(75);
            images.setDownsamplingResolution(150);

            OptimizationOptions options = new OptimizationOptions();
            options.setRemoveMetadata(true);
            options.setRemoveAttachments(true);
            options.setRemoveJavaScriptActions(true);
            options.setRemoveThumbnails(true);
            options.setImageCompressionOptions(images);

            boolean changed = document.optimize(options);
            try (OutputStream output = Files.newOutputStream(Path.of("small.pdf"))) {
                document.save(output);
            }
            System.out.println("Changed: " + changed + ", size: " + Files.size(Path.of("small.pdf")) + " bytes");
        }
    }
}
```

| `OptimizationOptions` setter | Removes / does |
|---|---|
| `setRemoveMetadata` | Document information and XMP metadata |
| `setRemoveAttachments` | Embedded files |
| `setRemoveJavaScriptActions` | JavaScript actions |
| `setRemoveThumbnails` | Page thumbnails |
| `setRemoveBookmarkOutlines` | Bookmarks |
| `setRemoveLogicalStructure` | Structure tree (tags): the file is no longer tagged, PDF/UA and PDF/A "a" conformance are lost |
| `setImageCompressionOptions` | Image compression; `null` (default) leaves images unchanged |

Keep attachments for ZUGFeRD/Factur-X invoices: the invoice XML is an attachment.

## Compress Images Only

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;

public class CompressImages {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            ImageCompressionOptions options = new ImageCompressionOptions();
            options.setJpegQuality(60);
            options.setDownsamplingResolution(100);
            options.setBitonalCompressionType(BitonalImageCompressionType.CCITT_GROUP_4);
            document.compressImages(options);
            try (OutputStream output = Files.newOutputStream(Path.of("compressed.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| `ImageCompressionOptions` setter | Default | Description |
|---|---|---|
| `setCompressionType` | `JPEG` | Color images: `ImageCompressionType.JPEG` or `FLATE` (lossless) |
| `setGrayscaleCompressionType` | `JPEG` | `GrayscaleImageCompressionType.JPEG` or `FLATE` |
| `setBitonalCompressionType` | `CCITT_GROUP_4` | Black-and-white images: `BitonalImageCompressionType.CCITT_GROUP_4`, `CCITT_GROUP_3`, `FLATE` |
| `setJpegQuality` | `100` | 0 (smallest) to 100 (best) |
| `setDownsamplingResolution` | `110` | Target resolution in DPI |
| `setInterpolationMode` | default | `DXInterpolationMode` used for downsampling |
| `setConvertGrayscale` | `false` | Convert color images to grayscale |
| `setIgnoreSizeReduction` | `false` | Recompress even if an image gets larger, and images at or below the target resolution |

## How Image Compression Decides

- Only images **above** `DownsamplingResolution` (effective DPI on the page) are recompressed: downsampled to that resolution and saved with the selected compression.
- Images at or below it stay unchanged, even with a lower `JpegQuality`, unless `setIgnoreSizeReduction(true)`.
- So to shrink a file with pictures of about 120 DPI, set a lower resolution (for example, 100) or `setIgnoreSizeReduction(true)` with a lower JPEG quality. Check the result size; try lower values if it is still too large.
- Compression is lossy and cannot be undone: write the result to a new file.

## Signed Documents

On a signed input file, the default `SaveMode.AUTO` silently drops the optimization: the output has the same size as the input. Save with `SaveMode.REWRITE` to shrink it; this removes the signatures ([digital-signatures.md](digital-signatures.md#save-signed-documents)). To get a small signed file, optimize first, then sign.
