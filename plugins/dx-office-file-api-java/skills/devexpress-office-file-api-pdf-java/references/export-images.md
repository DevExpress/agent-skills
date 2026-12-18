# Export Pages to Images

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Render PDF pages to PNG or JPEG (previews, thumbnails)
- Render pages to SVG
- Control the resolution or the maximum image size

Call `PdfRenderingSettings.setUseExternalDctDecoder(false)` first: otherwise JPEG pictures inside the PDF render blank, without an error ([getting-started.md](getting-started.md#jpeg-images-inside-pdf-files)).

## Export Pages

`exportToImages` renders the listed pages (zero-based) and returns one `DXImage` per page; without indexes it renders every page. The default is a 96 DPI bitmap: an A4 page is 794 × 1123 px.

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.drawing.DXImageFormat;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;

public class PageThumbnails {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Files.createDirectories(Path.of("previews"));

            // Thumbnails: the longer side is 300 px
            ImageExportOptions thumbnail = new ImageExportOptions();
            thumbnail.setLargestEdgeLength(300);
            DXImage[] images = document.exportToImages(thumbnail);
            for (int i = 0; i < images.length; i++) {
                try (DXImage image = images[i];
                     OutputStream output = Files.newOutputStream(Path.of("previews", "page-" + (i + 1) + ".png"))) {
                    image.save(output, DXImageFormat.getPng());
                }
            }

            // First page at 300 DPI as JPEG
            ImageExportOptions print = new ImageExportOptions();
            print.setResolution(300);
            try (DXImage image = document.exportToImages(print, 0)[0];
                 OutputStream output = Files.newOutputStream(Path.of("previews", "page-1-300dpi.jpg"))) {
                image.save(output, DXImageFormat.getJpeg());
            }

            // Vector SVG of the first page
            ImageExportOptions svg = new ImageExportOptions();
            svg.setImageExportType(ImageExportType.SVG);
            try (DXImage image = document.exportToImages(svg, 0)[0];
                 OutputStream output = Files.newOutputStream(Path.of("previews", "page-1.svg"))) {
                image.save(output, DXImageFormat.getSvg());
            }
        }
    }
}
```

| `ImageExportOptions` setter | Default | Description |
|---|---|---|
| `setImageExportType` | `BITMAP` | `ImageExportType.BITMAP` or `SVG` |
| `setResolution` | `96` | Bitmap resolution in DPI |
| `setLargestEdgeLength` | `null` | Maximum length of the longer side in pixels (thumbnails) |

## Notes

- Close every `DXImage` (try-with-resources), especially in loops over large documents.
- Save bitmaps with `DXImageFormat.getPng()`, `getJpeg()`, `getBmp()`, `getTiff()`, or `getGif()`; SVG output with `getSvg()`. `image.save("file.png")` picks the format from the image.
- `image.getWidth()` and `getHeight()` return the size in pixels.
- Rendering needs the native Skija and LWJGL libraries ([getting-started.md](getting-started.md#native-libraries-per-platform)).
