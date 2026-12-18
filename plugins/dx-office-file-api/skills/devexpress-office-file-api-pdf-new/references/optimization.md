# Reduce PDF File Size

## When you need to:
- Compress or downsample images in a PDF
- Remove metadata, attachments, JavaScript, thumbnails, bookmarks, or tags to make a file smaller
- Prepare a lighter copy of a document for email or web upload

## Optimize a Document

`PdfDocument.Optimize(OptimizationOptions)` applies the selected clean-up steps and image compression to the loaded document and returns `true` if it changed anything. All options are off by default: `Optimize(new OptimizationOptions())` changes nothing. Save the document afterwards.

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("Brochure.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    var options = new OptimizationOptions {
        RemoveMetadata = true,
        RemoveAttachments = true,
        RemoveJavaScriptActions = true,
        RemoveThumbnails = true,
        ImageCompressionOptions = new ImageCompressionOptions {
            CompressionType = ImageCompressionType.Jpeg,
            JpegQuality = 75,
            DownsamplingResolution = 150
        }
    };
    bool changed = pdfDocument.Optimize(options);

    using (FileStream output = File.Create("Brochure_small.pdf"))
        pdfDocument.Save(output);
    Console.WriteLine($"Changed: {changed}, size: {new FileInfo("Brochure_small.pdf").Length} bytes");
}
```

| `OptimizationOptions` property | Removes / does |
|---|---|
| `RemoveMetadata` | Document information and XMP metadata |
| `RemoveAttachments` | Embedded file attachments |
| `RemoveJavaScriptActions` | JavaScript actions |
| `RemoveThumbnails` | Page thumbnail images |
| `RemoveBookmarkOutlines` | Bookmarks (document outline) |
| `RemoveLogicalStructure` | Structure tree (tags). The file is no longer tagged, so PDF/UA and PDF/A "a" conformance are lost |
| `ImageCompressionOptions` | Image compression settings; `null` (default) leaves images unchanged |

Keep `RemoveAttachments` off for ZUGFeRD/Factur-X invoices: the invoice XML is an attachment.

## Compress Images Only

`PdfDocument.CompressImages(ImageCompressionOptions)` recompresses images without other clean-up.

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream input = File.OpenRead("Scan.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    pdfDocument.CompressImages(new ImageCompressionOptions {
        JpegQuality = 60,
        DownsamplingResolution = 200,
        BitonalCompressionType = BitonalImageCompressionType.CcittGroup4
    });
    using (FileStream output = File.Create("Scan_compressed.pdf"))
        pdfDocument.Save(output);
}
```

| `ImageCompressionOptions` property | Default | Description |
|---|---|---|
| `CompressionType` | `Jpeg` | Color images: `ImageCompressionType.Jpeg` or `Flate` (lossless) |
| `GrayscaleCompressionType` | `Jpeg` | Grayscale images: `GrayscaleImageCompressionType.Jpeg` or `Flate` |
| `BitonalCompressionType` | `CcittGroup4` | Black-and-white images: `BitonalImageCompressionType.CcittGroup4`, `CcittGroup3`, or `Flate` |
| `JpegQuality` | `100` | JPEG quality, 0 (lowest) to 100 (highest) |
| `DownsamplingResolution` | `110` | Target image resolution in DPI |
| `InterpolationMode` | `Default` | `DXInterpolationMode` (namespace `DevExpress.Drawing`) used for downsampling |
| `ConvertGrayscale` | `false` | Convert color images to grayscale |
| `IgnoreSizeReduction` | `false` | Apply the settings even if an image gets larger, and to images at or below `DownsamplingResolution` |

## Important Notes

- Only images above `DownsamplingResolution` are recompressed: they are downsampled to it and saved with the selected compression. Images at or below it stay unchanged, even with a lower `JpegQuality`, unless `IgnoreSizeReduction = true`. The default 110 DPI suits screen viewing; for print, set 300 or higher and `IgnoreSizeReduction = true` so that low-resolution images are recompressed too.
- Image compression is lossy. Write the result to a new file and keep the original.
- Signed documents: the default `SaveMode.Auto` appends an incremental update and keeps the signed revision, so the file does not get smaller and the original images and removed content stay in it. To shrink the file, save with `new SaveOptions { SaveMode = SaveMode.Rewrite }`, which removes the signatures. To get both a small file and a signature, optimize first, then sign (see [digital-signatures.md](digital-signatures.md)).
