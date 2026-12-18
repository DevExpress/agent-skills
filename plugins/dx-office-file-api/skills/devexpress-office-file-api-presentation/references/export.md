# Export, Merge, Split, and Print — DevExpress Presentation API

This reference covers exporting presentations to PDF (with options), merging multiple presentations into one, splitting a presentation into parts, and printing.

## When to Use This Reference

Use this when you need to:
- Export a .pptx presentation to a PDF file or stream
- Configure PDF export options (hidden slides, password security, image optimization, digital signatures, attachments)
- Merge slides from multiple presentations into a single .pptx
- Split a presentation into separate files by extracting slide subsets
- Print a presentation to the default or a specified printer
- Copy individual slides from one presentation to another

## Key Classes and Types

| Class/Interface | Purpose |
|----------------|---------|
| `Presentation.ExportToPdf` | Export the presentation to PDF |
| `PdfExportOptions` | Configure PDF export (namespace: `DevExpress.Docs.Presentation.Export`) |
| `EncryptionOptions` | Password protection and permissions for exported PDF |
| `SignatureOptions` | Digital signature settings for exported PDF |
| `PrintOptions` | Print settings (namespace: `DevExpress.Docs.Presentation.Printing`) |
| `SlideCollection.Move` | Reorder slides |
| `Slide.Clone()` | Duplicate a slide for cross-presentation copying |

## PDF Export

### Basic Export

```csharp
using DevExpress.Docs.Presentation;

// ExportToPdf takes a Stream (there is no file-path overload)
using FileStream pdfStream = new FileStream("output.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream);
```

### Skip Hidden Slides

`ExportToPdf` exports hidden slides (`Slide.Visible = false`) by default. Set `ExportHiddenSlides` to `false` to leave them out:

```csharp
using DevExpress.Docs.Presentation;
using DevExpress.Docs.Presentation.Export;

using FileStream pdfStream = new FileStream("handout.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream, new PdfExportOptions { ExportHiddenSlides = false });
```

### Export with Options

```csharp
using DevExpress.Docs.Presentation;
using DevExpress.Docs.Presentation.Export;
using DevExpress.Docs.Pdf;

var options = new PdfExportOptions();

// Image optimization
options.ConvertImagesToJpeg = true;
options.ImageQuality = ImageQuality.Medium;
options.RasterizeImages = true;
options.RasterizationResolution = 150;  // DPI

using FileStream pdfStream = new FileStream("output.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream, options);
```

### PDF Security (Password Protection)

```csharp
using DevExpress.Docs.Presentation.Export;
using DevExpress.Docs.Pdf;

var options = new PdfExportOptions();

// User password restricts opening the document
// Owner password restricts operations (modification, printing, etc.)
// The constructor order is (ownerPassword, userPassword): use named arguments
options.EncryptionOptions = new EncryptionOptions(
    userPassword: "view123",
    ownerPassword: "admin456"
);

// Optionally restrict permissions and choose the algorithm
options.EncryptionOptions.PrintPermissions = DocumentPrintPermissions.NotAllowed;
options.EncryptionOptions.ModificationPermissions = DocumentModificationPermissions.NotAllowed;
options.EncryptionOptions.DataExtractionPermissions = DocumentDataExtractionPermissions.NotAllowed; // no copying text or images
options.EncryptionOptions.Algorithm = EncryptionAlgorithm.AES256;

using FileStream pdfStream = new FileStream("secured.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream, options);
```

`EncryptionOptions` settings (all in `DevExpress.Docs.Pdf`): `Algorithm` — `AES128` (default), `AES256`; `PrintPermissions` — `NotAllowed`, `LowQuality`, `Allowed` (default); `ModificationPermissions` — `NotAllowed`, `DocumentAssembling`, `Allowed` (default); `DataExtractionPermissions` — `NotAllowed`, `Accessibility`, `Allowed` (default); `InteractivityPermissions` — `NotAllowed`, `FormFillAndSign`, `Allowed` (default).

### PDF Attachments

```csharp
using DevExpress.Docs.Presentation.Export;
using DevExpress.Docs.Pdf;

var options = new PdfExportOptions();
options.Attachments.Add(new Attachment("data.xlsx", File.ReadAllBytes("data.xlsx")) {
    Description = "Source data spreadsheet"
});

using FileStream pdfStream = new FileStream("with-attachment.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream, options);
```

### PDF Document Properties

```csharp
using DevExpress.Docs.Presentation.Export;

var options = new PdfExportOptions();
options.DocumentOptions.Title = "Q4 Report";
options.DocumentOptions.Author = "DevExpress";
options.DocumentOptions.Subject = "Quarterly Sales";
options.DocumentOptions.Keywords = "sales, Q4, 2025";

using FileStream pdfStream = new FileStream("output.pdf", FileMode.Create, FileAccess.ReadWrite);
presentation.ExportToPdf(pdfStream, options);
```

### PDF Export Limitations

Be aware of the following known limitations:
- All presentation content is exported **as images** — text in exported PDFs is not selectable.
- The following elements are **not exported** to PDF: SmartArt diagrams, Charts, Comments, `FillOverlayEffect`.
- `PdfExportOptions.NonEmbeddedFonts` has no effect (content is rasterized).
- PDF/A compliance mode is not available.
- Certain combinations of `ModificationPermissions` and `InteractivityPermissions` are not supported.

## Export Slides to Images

Export all slides or a specific subset to raster or vector images with full visual fidelity (themes, backgrounds, shapes).

```csharp
using DevExpress.Docs.Presentation;
using DevExpress.Drawing;
using System.IO;

using var presentation = new Presentation(File.ReadAllBytes("Presentation.pptx"));

// Export all slides to PNG files
DXImage[] images = presentation.ExportToImages();
for (int i = 0; i < images.Length; i++)
    images[i].Save($"Slide_{i + 1}.png", DXImageFormat.Png);
```

```vb
Imports DevExpress.Docs.Presentation
Imports DevExpress.Drawing
Imports System.IO

Using presentation As New Presentation(File.ReadAllBytes("Presentation.pptx"))
    Dim images As DXImage() = presentation.ExportToImages()
    For i As Integer = 0 To images.Length - 1
        images(i).Save($"Slide_{i + 1}.png", DXImageFormat.Png)
    Next
End Using
```

### Export Specific Slides

```csharp
// Export only slides 0 and 2 (zero-based index)
DXImage[] selected = presentation.ExportToImages(0, 2);
```

### Configure Resolution and Rendering

```csharp
var options = new ImageExportOptions
{
    Resolution = 150,    // DPI (default: 96)
    Rasterize = true     // Raster rendering (default: true)
};
DXImage[] images = presentation.ExportToImages(options);
```

## Merging Presentations

### Append All Slides from One Presentation to Another

```csharp
using DevExpress.Docs.Presentation;

Presentation target = new Presentation(File.ReadAllBytes("target.pptx"));
Presentation source = new Presentation(File.ReadAllBytes("source.pptx"));

// Append all slides from source to target
foreach (Slide slide in source.Slides) {
    target.Slides.Add(slide);
}

// Save the merged result
using FileStream outStream = new FileStream("merged.pptx", FileMode.Create);
target.Save(outStream);
```

**Notes on merging:**
- Merged slides keep their original formatting and styles.
- Slide masters used by source slides are automatically transferred to the target.
- If the target slide size is smaller, some shapes may fall outside the visible area but remain in the file.

### Insert a Single Slide from Another Presentation

```csharp
Presentation source = new Presentation(File.ReadAllBytes("source.pptx"));
Presentation target = new Presentation(File.ReadAllBytes("target.pptx"));

// Clone the slide before inserting to avoid modifying the source
Slide slideToInsert = source.Slides[0].Clone();

// Insert at the beginning of the target
target.Slides.Insert(0, slideToInsert);

using FileStream outStream = new FileStream("result.pptx", FileMode.Create);
target.Save(outStream);
```

### Merge Multiple Presentations

```csharp
string[] files = { "part1.pptx", "part2.pptx", "part3.pptx" };
Presentation merged = new Presentation();
merged.Slides.Clear();
// Match slide size from first file
merged.SlideSize = new Presentation(File.ReadAllBytes(files[0])).SlideSize;

foreach (string file in files) {
    Presentation part = new Presentation(File.ReadAllBytes(file));
    foreach (Slide slide in part.Slides) {
        merged.Slides.Add(slide);
    }
}

using FileStream outStream = new FileStream("final-merged.pptx", FileMode.Create);
merged.Save(outStream);
```

## Splitting Presentations

### Extract Slides into a New Presentation

```csharp
using DevExpress.Docs.Presentation;

Presentation original = new Presentation(File.ReadAllBytes("large-presentation.pptx"));

// Create a new presentation to hold extracted slides
Presentation part1 = new Presentation();
part1.Slides.Clear();
part1.SlideSize = original.SlideSize;  // Match slide dimensions

// Move slides 0-2 to the new presentation
// Note: removing from original shifts indices — iterate carefully
List<Slide> slidesToMove = new List<Slide>();
for (int i = 0; i < Math.Min(3, original.Slides.Count); i++) {
    slidesToMove.Add(original.Slides[i].Clone());
}

foreach (Slide s in slidesToMove) {
    part1.Slides.Add(s);
}

// Save both parts
using FileStream f1 = new FileStream("part1.pptx", FileMode.Create);
part1.Save(f1);

// Remove those slides from the original if desired
for (int i = Math.Min(3, original.Slides.Count) - 1; i >= 0; i--) {
    original.Slides.RemoveAt(i);
}

using FileStream f2 = new FileStream("remaining.pptx", FileMode.Create);
original.Save(f2);
```

## Printing

### Print with Default Printer

```csharp
using DevExpress.Docs.Presentation;
using DevExpress.Docs.Presentation.Printing;

using var presentation = new Presentation(File.ReadAllBytes("input.pptx"));
presentation.Print();
```

### Print with Options

```csharp
using DevExpress.Docs.Presentation;
using DevExpress.Docs.Presentation.Printing;

using var presentation = new Presentation(File.ReadAllBytes("input.pptx"));

PrintOptions options = new PrintOptions();
options.PrintHiddenSlides = true;
options.PrinterSettings.Copies = 2;
options.PrinterSettings.PageRange = "1-3";  // Print only slides 1 through 3

presentation.Print(options);
```

**Note:** Printing in non-Windows environments (macOS, Linux) requires the `libcups2` package (CUPS). Ensure it is installed separately.

## Configuration Options

| Option | Class | Description |
|--------|-------|-------------|
| `ExportHiddenSlides` | `PdfExportOptions` | Export hidden slides (default: `true`) |
| `ConvertImagesToJpeg` | `PdfExportOptions` | Convert bitmaps to JPEG to reduce file size |
| `ImageQuality` | `PdfExportOptions` | Quality level for JPEG conversion (`Low`, `Medium`, `High`) |
| `RasterizeImages` | `PdfExportOptions` | Rasterize vector images |
| `RasterizationResolution` | `PdfExportOptions` | DPI for rasterization (default: 96) |
| `EncryptionOptions` | `PdfExportOptions` | Password, permission and algorithm settings (`DevExpress.Docs.Pdf.EncryptionOptions`, not the `DevExpress.Docs.Office` type used by `Presentation.Encrypt`) |
| `SignatureOptions` | `PdfExportOptions` | Digital signature settings |
| `Attachments` | `PdfExportOptions` | List of files to attach to the PDF |
| `DocumentOptions` | `PdfExportOptions` | PDF metadata (title, author, subject, keywords) |
| `PrintHiddenSlides` | `PrintOptions` | Whether to print hidden slides |
| `PrinterSettings.Copies` | `PrintOptions` | Number of copies |
| `PrinterSettings.PageRange` | `PrintOptions` | Page range string (e.g., `"1-3,5"`) |

## Troubleshooting

- **Hidden slides appear in the PDF**: `ExportToPdf` exports hidden slides by default. Pass `new PdfExportOptions { ExportHiddenSlides = false }`.
- **Charts and SmartArt missing in PDF**: Known limitation — these elements are not exported. Use screenshots or pre-rendered images as a workaround.
- **Merged slide shapes are off-screen**: Target presentation slide size is different from source. Set `target.SlideSize` to match the source before merging.
- **Printing fails on Linux/macOS**: Install `libcups2` and ensure a CUPS printer is configured.
- **Wrong slide count after splitting with RemoveAt in loop**: When removing by index in a forward loop, index shifts cause elements to be skipped. Iterate backwards or collect slides to remove first.
