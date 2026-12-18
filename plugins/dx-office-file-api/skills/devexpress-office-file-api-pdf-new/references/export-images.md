# Export Pages to Images

## When you need to:
- Convert PDF pages to PNG/JPEG bitmaps (previews, thumbnails)
- Convert PDF pages to SVG vector images
- Control output resolution or maximum image size

## Export Pages

`PdfDocument.ExportToImages` renders the pages you list and returns one `DXImage` per page (namespace `DevExpress.Drawing`). Page indexes are zero-based; call it without indexes to export every page.

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Drawing;
using System.IO;

using (FileStream input = File.OpenRead("Report.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // 96 DPI bitmaps of the first two pages
    DXImage[] images = pdfDocument.ExportToImages(0, 1);
    for (int i = 0; i < images.Length; i++) {
        using (images[i])
        using (FileStream output = File.Create($"page{i + 1}.png"))
            images[i].Save(output, DXImageFormat.Png);
    }
}
```

## Export Options

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Drawing;
using System.IO;

using (FileStream input = File.OpenRead("Report.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // High-resolution JPEG of page 1
    using (DXImage print = pdfDocument.ExportToImages(new ImageExportOptions { Resolution = 300 }, 0)[0])
    using (FileStream output = File.Create("page1.jpg"))
        print.Save(output, DXImageFormat.Jpeg);

    // Thumbnail: the longer side is 200 px
    using (DXImage thumbnail = pdfDocument.ExportToImages(new ImageExportOptions { LargestEdgeLength = 200 }, 0)[0])
    using (FileStream output = File.Create("thumbnail.png"))
        thumbnail.Save(output, DXImageFormat.Png);

    // Vector SVG of every page
    DXImage[] svgPages = pdfDocument.ExportToImages(
        new ImageExportOptions { ImageExportType = ImageExportType.Svg });
    for (int i = 0; i < svgPages.Length; i++) {
        using (svgPages[i])
        using (FileStream output = File.Create($"page{i + 1}.svg"))
            svgPages[i].Save(output, DXImageFormat.Svg);
    }
}
```

| `ImageExportOptions` property | Default | Description |
|---|---|---|
| `ImageExportType` | `Bitmap` | `ImageExportType.Bitmap` (raster) or `ImageExportType.Svg` (vector) |
| `Resolution` | `96` | Bitmap resolution in DPI. An A4 page at 96 DPI is 794 × 1123 px |
| `LargestEdgeLength` | `null` | Maximum length of the longer side in pixels; use it for thumbnails |

## Important Notes

- `DXImage` is `IDisposable`; dispose exported images, especially in loops over large documents.
- Save bitmaps with `DXImageFormat.Png`, `Jpeg`, `Bmp`, `Tiff`, or `Gif`; save SVG output with `DXImageFormat.Svg`.
- On Linux/macOS, add the `DevExpress.Drawing.Skia` package (see SKILL.md, Non-Windows Platform Support).
- To make scanned pages searchable instead of rendering them, use OCR ([ocr.md](ocr.md)).
