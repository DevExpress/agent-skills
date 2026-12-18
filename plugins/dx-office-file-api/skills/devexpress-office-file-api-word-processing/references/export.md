# Export — DevExpress Word Processing Document API

The Word Processing Document API can export documents to PDF, HTML, RTF, ODT, plain text, and series of page images. PDF export supports advanced options including PDF/A compliance, password security, digital signature metadata, and accessibility (PDF/UA). HTML export supports embedded or external images. Printing is supported on Windows and via CUPS on Linux/macOS.

## When to Use This Reference

Use this when you need to:
- Export a Word document to PDF with custom options (page range, PDF/A, password, author)
- Export to HTML with embedded images or external image files
- Save in RTF, ODT, plain text, MHT, or WordML formats
- Export document pages as a series of PNG/JPG images
- Print a document using the default printer or custom `PrinterSettings`
- Configure printing options (background color, comment display)
- Handle `BeforeExport` to customize format-specific export options

## PDF Export

### Basic Export to PDF

```csharp
using DevExpress.XtraRichEdit;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);
    server.ExportToPdf("output.pdf");
}
```

### Export to PDF with Options

```csharp
using DevExpress.XtraRichEdit;
using PdfExportOptions = DevExpress.XtraPrinting.PdfExportOptions;
using PdfJpegImageQuality = DevExpress.XtraPrinting.PdfJpegImageQuality;
using System.IO;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);

    PdfExportOptions options = new PdfExportOptions();

    // Document metadata
    options.DocumentOptions.Author = "My Application";
    options.DocumentOptions.Title = "Exported Report";

    // Image quality (smaller file)
    options.ConvertImagesToJpeg = true;
    options.ImageQuality = PdfJpegImageQuality.High;

    // Page range: export pages 1, 3, and 5-12. Pages past the end are skipped;
    // ExportToPdf throws ArgumentException when no page of the range exists.
    options.PageRange = "1,3,5-12";

    // Compression
    options.Compressed = true;

    // Export to file
    server.ExportToPdf("output.pdf", options);

    // Or export to a stream
    using (FileStream stream = new FileStream("output.pdf", FileMode.Create))
    {
        server.ExportToPdf(stream, options);
    }
}
```

### What the PDF Shows: Comments, Fields, Outline

The PDF shows the document as laid out on screen, with three defaults that often surprise:

```csharp
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);

    // Comments are printed in a side pane by default. PdfExportOptions has no option for it.
    server.Options.Comments.Visibility = RichEditCommentVisibility.Hidden;

    // Fields keep the result stored in the file (DOCPROPERTY, DATE, REF, TOC, ...). Update them first.
    server.Document.UpdateAllFields();

    // The PDF has no outline (bookmarks pane) unless you turn it on.
    // Outline entries are named after the bookmarks. Only bookmarks that a hyperlink in the document
    // points to (Hyperlink.Anchor) get an entry: a bookmark without a link is left out.
    server.Options.Bookmarks.DisplayBookmarksInPdfNavigationPane = PdfBookmarkDisplayMode.All;

    server.ExportToPdf("output.pdf");
}
```

`using DevExpress.XtraPrinting;` together with `using DevExpress.XtraRichEdit.API.Native;` makes `Document` ambiguous (CS0104): both namespaces have a `Document` type. Import only the printing types you need with aliases:

```csharp
using PdfExportOptions = DevExpress.XtraPrinting.PdfExportOptions;
using PdfACompatibility = DevExpress.XtraPrinting.PdfACompatibility;
```

### PDF/A Compliance

```csharp
using PdfExportOptions = DevExpress.XtraPrinting.PdfExportOptions;
using PdfACompatibility = DevExpress.XtraPrinting.PdfACompatibility;

PdfExportOptions options = new PdfExportOptions();
options.PdfACompatibility = PdfACompatibility.PdfA2b; // ISO 19005-2:2011

// Validate() returns a list of error messages. It is never null: an empty list means the options are valid.
IList<string> errors = options.Validate();
if (errors.Count > 0)
    throw new InvalidOperationException(string.Join(Environment.NewLine, errors));

server.ExportToPdf("output_pdfa.pdf", options);
```

Available values: `PdfACompatibility.None` (default), `PdfA1a`, `PdfA1b`, `PdfA2a`, `PdfA2b`, `PdfA3a`, `PdfA3b`.

> **Limitations**: PDF/A does not support password security, `NeverEmbeddedFonts`, or `ShowPrintDialogOnOpen`. Transparent images are not supported in PDF/A-1.

### PDF/UA (Accessibility)

```csharp
using PdfExportOptions = DevExpress.XtraPrinting.PdfExportOptions;
using PdfUACompatibility = DevExpress.XtraPrinting.PdfUACompatibility;

PdfExportOptions options = new PdfExportOptions();
options.PdfUACompatibility = PdfUACompatibility.PdfUA1;  // ISO 14289-1
// or: PdfUACompatibility.PdfUA2;                          // ISO 14289-2
server.ExportToPdf("output_pdfua.pdf", options);
```

### Password Security

```csharp
using PdfExportOptions = DevExpress.XtraPrinting.PdfExportOptions;
using PdfEncryptionLevel = DevExpress.XtraPrinting.PdfEncryptionLevel;
using PrintingPermissions = DevExpress.XtraPrinting.PrintingPermissions;

PdfExportOptions options = new PdfExportOptions();
options.PasswordSecurityOptions.OpenPassword = "open123";
options.PasswordSecurityOptions.EncryptionLevel = PdfEncryptionLevel.AES256;
options.PasswordSecurityOptions.PermissionsOptions.PrintingPermissions = PrintingPermissions.LowResolution;
options.PasswordSecurityOptions.PermissionsOptions.EnableCopying = false;
```

### Page Background Color

```csharp
using System.Drawing;

server.Options.Printing.EnablePageBackgroundOnPrint = true;
server.Document.SetPageBackground(Color.LightYellow);
server.ExportToPdf("output.pdf");
```

## HTML Export

### Export to HTML String

```csharp
// Access HTML content directly via the Document property
string htmlContent = server.Document.HtmlText;
File.WriteAllText("output.html", htmlContent);
```

### Export to HTML with Options via BeforeExport

```csharp
using DevExpress.XtraRichEdit.Export;      // HtmlDocumentExporterOptions
using DevExpress.XtraRichEdit.Export.Html; // CssPropertiesExportType

server.BeforeExport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.Html)
    {
        HtmlDocumentExporterOptions htmlOptions = e.Options as HtmlDocumentExporterOptions;
        htmlOptions.EmbedImages = true;           // Embed images as base64 data URIs
        htmlOptions.CssPropertiesExportType = CssPropertiesExportType.Style; // Inline CSS
        htmlOptions.UseFontSubstitution = false;
    }
};

server.SaveDocument("output.html", DocumentFormat.Html);
```

### Export Images to Separate Files

```csharp
using DevExpress.XtraRichEdit.Export; // HtmlDocumentExporterOptions

server.BeforeExport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.Html)
    {
        HtmlDocumentExporterOptions opts = e.Options as HtmlDocumentExporterOptions;
        opts.EmbedImages = false; // Images are written to separate files next to the HTML file
        opts.UriExportType = DevExpress.XtraRichEdit.Export.Html.UriExportType.Relative; // Relative image links
    }
};
server.SaveDocument("output.html", DocumentFormat.Html);
```

## RTF Export

```csharp
// Save as RTF
server.SaveDocument("output.rtf", DocumentFormat.Rtf);

// Access RTF content as a string
string rtfContent = server.Document.RtfText;
```

Configure RTF-specific options in `BeforeExport`:
```csharp
using DevExpress.XtraRichEdit.Export; // RtfDocumentExporterOptions

server.BeforeExport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.Rtf)
    {
        RtfDocumentExporterOptions rtfOptions = e.Options as RtfDocumentExporterOptions;
        // Configure as needed
    }
};
```

## ODT Export

```csharp
server.SaveDocument("output.odt", DocumentFormat.OpenDocument);

// Access ODT bytes
byte[] odtBytes = server.Document.OpenDocumentBytes;
```

## Plain Text Export

```csharp
server.SaveDocument("output.txt", DocumentFormat.PlainText);

// Access as string
string plainText = server.Document.Text;
```

Configure in `BeforeExport`:
```csharp
using DevExpress.XtraRichEdit.Export; // PlainTextDocumentExporterOptions

server.BeforeExport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.PlainText)
    {
        PlainTextDocumentExporterOptions opts = e.Options as PlainTextDocumentExporterOptions;
        opts.ExportHiddenText = false;
    }
};
```

## DOCX-Specific Export Options

```csharp
using DevExpress.XtraRichEdit.Export; // OpenXmlDocumentExporterOptions, DocumentPropertyNames

server.BeforeExport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.Docx)
    {
        OpenXmlDocumentExporterOptions docxOptions = e.Options as OpenXmlDocumentExporterOptions;
        docxOptions.ExportedDocumentProperties =
            DocumentPropertyNames.Title |
            DocumentPropertyNames.LastModifiedBy |
            DocumentPropertyNames.Modified;
    }
};
server.SaveDocument("output.docx", DocumentFormat.Docx);
```

## Export Pages as Images

Export each document page as a raster image (PNG, JPEG, etc.):

```csharp
using DevExpress.XtraRichEdit;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);

    // Export all pages to a folder
    // The API uses the DocumentLayout for image rendering
    // Use the async API for image series export:
    // server.ExportToImages(...)  -- check MCP/docs for exact overload
}
```

> For image series export, use `RichEditDocumentServer` with the layout engine. Consult the DevExpress documentation (`devexpress_docs_search` with "export to images Word Processing") for the exact `ExportToImages` overload available in your version.

> **Non-Windows**: image export renders PDF/document page content, so on Linux, macOS, Docker, or cloud hosts it requires the `DevExpress.Pdf.SkiaRenderer` package in addition to `DevExpress.Drawing.Skia`. The Skia drawing engine is enabled automatically on non-Windows platforms. See [Non-Windows Platform Support](getting-started.md#non-windows-platform-support-linux-macos-docker-cloud) in Getting Started.

## Printing

### Print with Default Printer

```csharp
using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);
    server.Print(); // Uses system default printer
}
```

### Print with Custom Settings

```csharp
using System.Drawing.Printing;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);

    PrinterSettings settings = new PrinterSettings();
    settings.PrinterName = "My Printer";
    settings.Copies = 2;
    settings.FromPage = 1;
    settings.ToPage = 5;

    server.Print(settings);
}
```

### Print Options

```csharp
PrintingOptions printOptions = server.Options.Printing;
printOptions.EnableCommentBackgroundOnPrint = false;
printOptions.EnablePageBackgroundOnPrint = true;
```

### Print on Linux/macOS (CUPS)

```csharp
using DevExpress.Drawing.Printing;

// Use DXPrinterSettings instead of System.Drawing.Printing.PrinterSettings
DXPrinterSettings dxSettings = new DXPrinterSettings();
dxSettings.PrinterName = "CUPS_Printer_Name";
server.Print(dxSettings);
```

> Requires the `libcups2` package to be installed on the system.

## BeforeImport — Customize Load Options

```csharp
using DevExpress.XtraRichEdit.Import;

server.BeforeImport += (sender, e) =>
{
    if (e.DocumentFormat == DocumentFormat.PlainText)
    {
        ((PlainTextDocumentImporterOptions)e.Options).AutoDetectEncoding = true;
    }
    if (e.DocumentFormat == DocumentFormat.Html)
    {
        ((HtmlDocumentImporterOptions)e.Options).AsyncImageLoading = false;
    }
};
server.LoadDocument("input.html", DocumentFormat.Html);
```

## Troubleshooting

| Symptom | Cause | Solution |
|---------|-------|----------|
| `No usable version of ICU libraries` on Linux | Missing ICU for PDF | Set `DXEXPORT_ICU_VERSION_OVERRIDE=65.1` env var or install `libicu` |
| PDF/A export fails validation | Incompatible options (e.g., password + PDF/A) | Call `options.Validate()` before export: it returns a list of error messages, empty (never `null`) when the options are valid. Disable the conflicting options |
| Exported PDF has no hyperlinks in Adobe Reader | Adobe Reader setting | Enable "Create links from URLs" in Adobe Reader Preferences > General |
| HTML images missing | `EmbedImages = false`: images are separate files that the HTML links to, and only the `.html` file was copied or served | Set `EmbedImages = true` to embed images as base64, or deploy the image files with the HTML (`UriExportType = Relative`). To control image locations, export with `Document.GetHtmlText(range, IUriProvider)` |
| Print produces wrong page size | `PrinterSettings.DefaultPageSettings.Landscape` ignored | Set page size via `Section.Page.PaperKind` and `Section.Page.Landscape` instead |
| WMF images not exported to PDF | WMF not supported in PDF export | Convert WMF to EMF or EMF+ before saving the document |
