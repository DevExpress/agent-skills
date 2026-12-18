# Export Workbooks to PDF

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Convert an Excel workbook (XLSX, XLS, CSV, ...) to PDF, to a file or to a byte array
- Export only some sheets, or include hidden sheets
- Produce an accessible (PDF/UA) or archival (PDF/A) document
- Set PDF metadata, password-protect, digitally sign, or attach files to the exported PDF
- Reduce PDF size (JPEG compression, image rasterization)

## Concept

`Workbook.ExportToPdf` renders sheets to PDF. Every overload ends with `params int[] sheetIndexes`; omit it to export all visible sheets. Indexes refer to `Workbook.Sheets` (worksheets and chart sheets together), not to `Workbook.Worksheets`. Settings are in `PdfExportOptions` (namespace `DevExpress.Docs.Spreadsheet.Export`); the enums and helper classes it uses (`PdfACompatibility`, `PdfUACompatibility`, `ImageQuality`, `MetadataExportMode`, `EncryptionOptions`, `Attachment`) are in `DevExpress.Docs.Pdf`.

| Overload | Result |
|---|---|
| `ExportToPdf(Stream stream, params int[] sheetIndexes)` | Writes to the stream |
| `ExportToPdf(Stream stream, PdfExportOptions options, params int[] sheetIndexes)` | Writes to the stream |
| `byte[] ExportToPdf(params int[] sheetIndexes)` | Returns the PDF |
| `byte[] ExportToPdf(PdfExportOptions options, params int[] sheetIndexes)` | Returns the PDF |

This API exports to PDF only. There is no export to HTML, images, XPS, or printing, and there is no page setup API (orientation, margins, paper size, print area, scaling, headers/footers, print titles). The export uses the page settings stored in the loaded file (for example, a landscape sheet from an XLSX file stays landscape); sheets of a workbook created in code use default page settings.

## Export a Workbook or Specific Sheets

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    // All visible sheets
    using (FileStream output = File.Create("result.pdf"))
        workbook.ExportToPdf(output);

    // Only the first and the third sheet (indexes into workbook.Sheets)
    using (FileStream output = File.Create("result_selected.pdf"))
        workbook.ExportToPdf(output, 0, 2);

    // To a byte array, for example for a web response
    byte[] pdf = workbook.ExportToPdf();
    Console.WriteLine($"PDF size: {pdf.Length} bytes");

    // Find a sheet index by name
    int summaryIndex = -1;
    for (int i = 0; i < workbook.Sheets.Count; i++)
        if (workbook.Sheets[i].Name == "Summary") summaryIndex = i;
    if (summaryIndex >= 0)
        File.WriteAllBytes("summary.pdf", workbook.ExportToPdf(summaryIndex));
}
```

An index outside `Workbook.Sheets` throws `Exception` ("Cannot export the document to PDF") with an `ArgumentOutOfRangeException` inside.

## Configure Export Options

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Docs.Spreadsheet.Export;
using System.Globalization;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    PdfExportOptions options = new PdfExportOptions() {
        ExportHiddenSheets = true,                    // include Hidden and VeryHidden sheets
        ConvertImagesToJpeg = true,
        ImageQuality = ImageQuality.Medium,
        Culture = new CultureInfo("de-DE"),           // culture for formatted cell text
        MetadataExportMode = MetadataExportMode.Merge,
        ShowPrintDialogOnOpen = false
    };
    // DocumentOptions is get-only: set its properties
    options.DocumentOptions.Title = "Quarterly Report";
    options.DocumentOptions.Author = "Finance Team";
    options.DocumentOptions.Producer = "Report Service";

    using (FileStream output = File.Create("result.pdf"))
        workbook.ExportToPdf(output, options);
}
```

| `PdfExportOptions` member | Default | Purpose |
|---|---|---|
| `ExportHiddenSheets` | `false` | Export hidden and very hidden sheets |
| `CalculateBeforeExport` | `true` | Calculate formulas with outdated results first |
| `Culture` | `CultureInfo.InvariantCulture` | Culture used to format cell text |
| `PdfACompatibility` | `None` | `PdfA1a`, `PdfA1b`, `PdfA2a`, `PdfA2b`, `PdfA3a`, `PdfA3b` |
| `PdfUACompatibility` | `None` | `PdfUA1`, `PdfUA2` |
| `MetadataExportMode` | `Merge` | `Merge` (DocumentOptions values first, workbook properties for the rest), `SourceDocumentProperties`, `PdfDocumentOptions` |
| `DocumentOptions` (get-only) | | `Title`, `Author`, `Subject`, `Keywords`, `Application`, `Producer` |
| `ConvertImagesToJpeg` / `ImageQuality` | `false` / `Highest` | `ImageQuality`: `Lowest`, `Low`, `Medium`, `High`, `Highest` |
| `RasterizeImages` / `RasterizationResolution` | `false` / `96` | Rasterize vector images at the given DPI |
| `NonEmbeddedFonts` | `""` (embed all) | Fonts not to embed: `"Arial;Calibri"`, `"Arial,Bold"`, or `"*"` for none. Not allowed with PDF/A or PDF/UA |
| `ShowPrintDialogOnOpen` | `false` | |
| `EncryptionOptions` | `null` | PDF passwords and permissions |
| `SignatureOptions` (get-only) | | Certificate and signature details |
| `Attachments` (get-only) | empty | `ICollection<Attachment>` |

## Accessible and Archival PDF (PDF/UA, PDF/A)

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Docs.Spreadsheet.Export;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    // Alternative text for pictures, charts, and shapes, or mark them as decorative
    foreach (Worksheet worksheet in workbook.Worksheets)
        foreach (ShapeBase shape in worksheet.Shapes)
            if (string.IsNullOrEmpty(shape.AlternativeText))
                shape.Decorative = true;

    PdfExportOptions options = new PdfExportOptions() {
        PdfUACompatibility = PdfUACompatibility.PdfUA1,
        PdfACompatibility = PdfACompatibility.PdfA3a     // PDF/UA-1 can be combined with PDF/A; PDF/UA-2 cannot
    };
    options.DocumentOptions.Title = "Annual Report";     // a document title helps screen reader users

    try {
        using (FileStream output = File.Create("result_accessible.pdf"))
            workbook.ExportToPdf(output, options);
    }
    catch (PdfExportException e) {
        // The options conflict with the selected PDF/A or PDF/UA level
        foreach (string error in e.ValidationErrors)
            Console.WriteLine(error);
    }
}
```

PDF/A restrictions: no encryption (any PDF/A level), no attachments in PDF/A-1 and PDF/A-2 (use PDF/A-3), all fonts embedded (do not use `NonEmbeddedFonts` with PDF/A or PDF/UA). The `a` levels (`PdfA1a`, `PdfA2a`, `PdfA3a`) produce a tagged PDF. `PdfUA2` cannot be combined with any PDF/A level; use `PdfUA1` with PDF/A. A conflict throws `PdfExportException` (namespace `DevExpress.Docs.Office`) with the messages in `ValidationErrors`.

## Encrypt, Sign, and Attach Files

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Docs.Spreadsheet.Export;
using System;
using System.IO;
using System.Security.Cryptography.X509Certificates;
using System.Text;

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string ownerPassword = Environment.GetEnvironmentVariable("PDF_OWNER_PASSWORD")
    ?? throw new InvalidOperationException("PDF_OWNER_PASSWORD is not set.");
string userPassword = Environment.GetEnvironmentVariable("PDF_USER_PASSWORD")
    ?? throw new InvalidOperationException("PDF_USER_PASSWORD is not set.");
string certificatePassword = Environment.GetEnvironmentVariable("CERTIFICATE_PASSWORD")
    ?? throw new InvalidOperationException("CERTIFICATE_PASSWORD is not set.");

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    PdfExportOptions options = new PdfExportOptions() {
        // DevExpress.Docs.Pdf.EncryptionOptions(ownerPassword, userPassword)
        EncryptionOptions = new EncryptionOptions(ownerPassword, userPassword) {
            Algorithm = EncryptionAlgorithm.AES256,
            PrintPermissions = DocumentPrintPermissions.Allowed,
            ModificationPermissions = DocumentModificationPermissions.NotAllowed,
            DataExtractionPermissions = DocumentDataExtractionPermissions.Accessibility,
            InteractivityPermissions = DocumentInteractivityPermissions.FormFillAndSign
        }
    };

    // Digital signature
    options.SignatureOptions.Certificate = X509CertificateLoader.LoadPkcs12FromFile("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");
    options.SignatureOptions.SignerName = "John Doe";
    options.SignatureOptions.Reason = "Approved";
    options.SignatureOptions.Location = "Head Office";
    options.SignatureOptions.HashAlgorithm = HashAlgorithm.SHA256;

    // File attachment
    options.Attachments.Add(new Attachment("data.csv", Encoding.UTF8.GetBytes("Region,Sales\nNorth,100")) {
        MimeType = "text/csv",
        Description = "Source data",
        Relationship = AssociatedFileRelationship.Data
    });

    using (FileStream output = File.Create("result_secure.pdf"))
        workbook.ExportToPdf(output, options);
}
```

On .NET Framework, load the certificate with `new X509Certificate2("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD")` (`X509CertificateLoader` is not available on .NET Framework).

## Export Without Formula Calculation

```csharp
using DevExpress.Docs.Spreadsheet;
using DevExpress.Docs.Spreadsheet.Export;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    // Use formula results stored in the file; do this only for workbooks you did not modify
    PdfExportOptions options = new PdfExportOptions() { CalculateBeforeExport = false };
    using (FileStream output = File.Create("result.pdf"))
        workbook.ExportToPdf(output, options);
}
```

## Gotchas

- Name clash: `DevExpress.Docs.Office.EncryptionOptions` (workbook file encryption, [security.md](security.md)) and `DevExpress.Docs.Pdf.EncryptionOptions` (PDF passwords) both exist. If a file imports both namespaces, qualify the type or use an alias (`using PdfEncryptionOptions = DevExpress.Docs.Pdf.EncryptionOptions;`).
- Hidden sheets are skipped even when you pass their index explicitly: the PDF has no pages for them and no exception is thrown. Set `ExportHiddenSheets = true`.
- Empty worksheets are not exported (Excel behavior). A workbook that contains only empty sheets produces a PDF with no pages, which many viewers refuse to open.
- With the default `CalculateBeforeExport = true`, `ExportToPdf` calculates the workbook itself: formula cell values change in the `Workbook` object after export. With `false`, a formula you assigned in code and never calculated is exported as an empty value or zero.
- `ExportToPdf` does not close the output stream. Dispose it yourself.
- `PdfExportOptions` is the spreadsheet class in `DevExpress.Docs.Spreadsheet.Export`. Do not use legacy `DevExpress.XtraPrinting.PdfExportOptions` or `Workbook.ExportToPdf(string path)`; there are no file-path overloads.
- Shape accessibility properties are on `ShapeBase`: `AlternativeText` and `Decorative` (see [pictures-and-shapes.md](pictures-and-shapes.md)). In-cell pictures use `CellImage(image, altText, isDecorative)`.
- Fonts: on Linux and in containers, install the fonts the workbook uses; otherwise text is measured and drawn with substitute fonts ([getting-started.md](getting-started.md)).
