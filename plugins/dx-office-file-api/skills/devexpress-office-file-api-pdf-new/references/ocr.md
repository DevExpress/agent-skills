# OCR: Recognize Text in Scans and Images

## When you need to:
- Make a scanned PDF searchable (add an invisible text layer)
- Extract text from a scanned PDF or from PNG/JPEG/TIFF images
- Convert images to a searchable PDF
- Get recognized words and lines with bounds and confidence

## Installation

OCR is a separate package, `DevExpress.Docs.Ocr`, that works with `PdfDocument`. It runs locally with built-in ONNX models and does not call external services. The package does not include the native ONNX Runtime, so add `Microsoft.ML.OnnxRuntime` too:

```bash
dotnet add package DevExpress.Docs.Ocr
dotnet add package Microsoft.ML.OnnxRuntime --version 1.31.0
```

Use the `Microsoft.ML.OnnxRuntime` version that `DevExpress.Docs.Ocr` references through `Microsoft.ML.OnnxRuntime.Managed`; check it with `dotnet list package --include-transitive`. Without the native package, Windows may load an older `onnxruntime.dll` from `System32`, and recognition fails with `TypeInitializationException` ("The requested API version ... is not available").

Namespace: `DevExpress.Docs.Ocr`.

## Make a Scanned PDF Searchable

```csharp
using DevExpress.Docs.Ocr;
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("Scanned.pdf"))
using (PdfDocument document = new PdfDocument(input))
using (DocTrOcrProvider provider = new DocTrOcrProvider()) {
    OcrEngine engine = new OcrEngine(provider);

    PdfDocumentRecognitionResult result = engine.RecognizePdfDocument(document);
    foreach (PdfPageRecognitionResult pageResult in result.PageResults) {
        Console.WriteLine($"Page {pageResult.PageIndex + 1}:");
        foreach (PdfTextFragment fragment in pageResult.TextFragments)
            Console.WriteLine(fragment.Text);
    }

    // Add the recognized text to the pages as a searchable text layer
    result.ApplyToDocument();
    using (FileStream output = File.Create("Searchable.pdf"))
        document.Save(output);
}
```

`ApplyToDocument` adds the text layer to the in-memory document; save and reload the file before you call `FindText` on it. `result.GetText()` returns all recognized text as one string.

Options and overloads:

- `RecognizePdfDocument(document, options, cancellationToken, params int[] pageIndices)` limits recognition to specific pages.
- `PdfDocumentRecognitionOptions.RecognitionMode`: `RenderedPage` (default) renders each page and recognizes it; `EmbeddedImages` recognizes the images embedded in the page.
- `PdfDocumentRecognitionOptions.Resolution` sets the render resolution in DPI (default 300).
- `PdfDocumentRecognitionOptions.Regions` limits recognition to areas of the page (`RectangleF` list).
- `PdfGenerationOptions` (`Font`, `PageSize`, `RotatePages`) configures the generated text layer and pages: pass it to `ApplyToDocument(options)` or `ToPdf(options)`.

## Recognize Text in Images

```csharp
using DevExpress.Docs.Ocr;
using DevExpress.Docs.Pdf;
using DevExpress.Drawing;
using System;
using System.IO;

using (DXImage image = DXImage.FromStream(File.OpenRead("Receipt.png")))
using (DocTrOcrProvider provider = new DocTrOcrProvider()) {
    OcrEngine engine = new OcrEngine(provider);

    ImageRecognitionResult result = engine.RecognizeImage(image);
    Console.WriteLine(result.GetText());
    foreach (ImageTextFragment fragment in result.TextFragments)
        foreach (ImageTextWord word in fragment.Words)
            Console.WriteLine($"{word.Text} at {word.Bounds}, confidence {word.Confidence:P0}");

    // Image to searchable PDF
    using (PdfDocument pdf = result.ToPdf())
    using (FileStream output = File.Create("Receipt.pdf"))
        pdf.Save(output);
}
```

`RecognizeImages(IEnumerable<DXImage>)` processes several images (for example, the frames of a multi-page scan) and returns `ImageRecognitionResults`; its `ToPdf()` creates one page per image.

## Result Structure

| Level | PDF result types | Image result types | Members |
|---|---|---|---|
| Document / batch | `PdfDocumentRecognitionResult` | `ImageRecognitionResults` | `GetText()`, `ToPdf()`, `PageResults` / `ImageResults`; PDF only: `ApplyToDocument()` |
| Page / image | `PdfPageRecognitionResult` | `ImageRecognitionResult` | `GetText()`, `TextFragments`, `RegionGroups`, `ToPdf()`, `ToPdfPage()`; PDF only: `ApplyToPage()`, `PageIndex` |
| Fragment | `PdfTextFragment` | `ImageTextFragment` | `Text`, `Bounds`, `Confidence`, `Lines`, `Words`, `TextRotationAngle` |
| Line / word | `PdfTextLine`, `PdfTextWord` | `ImageTextLine`, `ImageTextWord` | `Text`, `Bounds`, `Confidence` |

## Provider Settings

`new DocTrOcrProvider(new DocTrOcrProviderOptions { ... })`:

| Option | Description |
|---|---|
| `ThreadCount` | Threads used for recognition |
| `DetectPageOrientation` | Detect and correct rotated pages |
| `MemoryAllocationMode` | `DocTrMemoryAllocationMode.Pooled` or `OnDemand` |
| `DetectionModel`, `RecognitionModel`, `PageOrientationModel` | Custom ONNX models (`DocTrCustomModel`, `DocTrCustomRecognitionModel`) |

To plug in another OCR engine, implement `IOcrProvider.RecognizeText(DXImage, CancellationToken)` and pass it to `new OcrEngine(provider)`.

## Important Notes

- `DocTrOcrProvider` is `IDisposable`. Create one provider and reuse it for many documents.
- Recognition is CPU-intensive. Pass a `CancellationToken` for long documents in services.
