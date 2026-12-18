# Export Documents to PDF

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Convert a Word document (DOCX, DOC, RTF, ...) to PDF, to a file or to a byte array
- Export only some pages
- Leave comments out of the PDF, or get a bookmarks panel (outline) in the PDF
- Show current field results (dates, document properties) in the PDF
- Produce an accessible (PDF/UA) or archival (PDF/A) document
- Set PDF metadata, password-protect, digitally sign, or attach files to the exported PDF
- Reduce PDF size (JPEG compression, image rasterization)

## Concept

`WordDocument.ExportToPdf` lays out the document into pages and writes a PDF. Settings are in `PdfExportOptions` (namespace `DevExpress.Docs.Word.Export`). The enums and helper classes it uses (`PdfACompatibility`, `PdfUACompatibility`, `ImageQuality`, `MetadataExportMode`, `EncryptionOptions`, `Attachment`, `SignatureOptions`) are in `DevExpress.Docs.Pdf`; `PdfExportException` is in `DevExpress.Docs.Office`.

| Overload | Result |
|---|---|
| `ExportToPdf(Stream stream)` | Writes to the stream |
| `ExportToPdf(Stream stream, PdfExportOptions options)` | Writes to the stream |
| `byte[] ExportToPdf()` | Returns the PDF |
| `byte[] ExportToPdf(PdfExportOptions options)` | Returns the PDF |

There are no file-path overloads. PDF is the only export format. For HTML, MHT, or plain text, call `Save` with `DocumentFormat.Html` and `HtmlSaveOptions` (see [documents.md](documents.md)).

## Export a Document

```csharp
using DevExpress.Docs.Word;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.docx"))
using (WordDocument document = new WordDocument(input)) {
    // To a file
    using (FileStream output = File.Create("result.pdf"))
        document.ExportToPdf(output);

    // To a byte array, for example for a web response
    byte[] pdf = document.ExportToPdf();
    Console.WriteLine($"PDF size: {pdf.Length} bytes");
}
```

An empty document exports as one blank page.

## Configure Export Options

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;
using System.IO;

using (FileStream input = File.OpenRead("input.docx"))
using (WordDocument document = new WordDocument(input)) {
    PdfExportOptions options = new PdfExportOptions() {
        PageRange = "1,3-4",               // page numbers start at 1; "" = all pages
        ExportComments = false,            // default true: comment balloons are printed in the PDF
        UpdateFieldsBeforeExport = true,   // refresh DATE, DOCPROPERTY, ... results first
        ConvertImagesToJpeg = true,
        ImageQuality = ImageQuality.Medium,
        MetadataExportMode = MetadataExportMode.Merge
    };
    // DocumentOptions is get-only: set its properties
    options.DocumentOptions.Title = "Quarterly Status Report";
    options.DocumentOptions.Author = "Project Office";

    using (FileStream output = File.Create("result.pdf"))
        document.ExportToPdf(output, options);
}
```

| `PdfExportOptions` member | Default | Purpose |
|---|---|---|
| `PageRange` | `""` (all) | Pages and ranges separated by commas: `"1,3,5-7"` |
| `ExportComments` | `true` | Prints comments in balloons on a side pane; the page content is scaled down to make room |
| `ExportBookmarks` | `true` | Creates PDF outline entries, only for bookmarks that a hyperlink in the document points to |
| `ExportInteractiveControls` | `false` | `true` exports content controls (check boxes, drop-down lists, plain text) as fillable PDF form fields instead of static content |
| `ExportPageBackground` | `false` | Exports the page background color stored in the document |
| `UpdateFieldsBeforeExport` | `false` | Updates all fields before export; the new results stay in the `WordDocument` |
| `PdfACompatibility` | `None` | `PdfA1a`, `PdfA1b`, `PdfA2a`, `PdfA2b`, `PdfA3a`, `PdfA3b` |
| `PdfUACompatibility` | `None` | `PdfUA1`, `PdfUA2` (PDF 2.0) |
| `MetadataExportMode` | `Merge` | `Merge` (`DocumentOptions` values first, document properties for the rest), `SourceDocumentProperties`, `PdfDocumentOptions` |
| `DocumentOptions` (get-only) | | `Title`, `Author`, `Subject`, `Keywords`, `Application`, `Producer` |
| `ConvertImagesToJpeg` / `ImageQuality` | `false` / `Highest` | `ImageQuality`: `Lowest`, `Low`, `Medium`, `High`, `Highest` |
| `RasterizeImages` / `RasterizationResolution` | `false` / `96` | Rasterize vector images at the given DPI |
| `NonEmbeddedFonts` | `""` (embed all) | Fonts not to embed, for example `"Arial;Calibri"`, or `"*"` for none. Not allowed with PDF/A or PDF/UA |
| `ShowPrintDialogOnOpen` | `false` | Adds JavaScript that opens the print dialog. Not allowed with PDF/A |
| `EncryptionOptions` | `null` | PDF passwords and permissions |
| `SignatureOptions` (get-only) | | Certificate and signature details |
| `Attachments` (get-only) | empty | `ICollection<Attachment>` |

## Fields, Page Numbers, and the PDF Outline

```csharp
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;
using System.IO;

using (WordDocument document = new WordDocument()) {
    // A contents list: one hyperlink per bookmark makes the bookmark appear in the PDF outline
    Paragraph contents = document.Body.AddParagraph();
    contents.InlineElements.Add(new Hyperlink("Details") { Anchor = "Details" });

    Paragraph details = document.Body.AddParagraph("Details");
    details.Properties.PageBreakBefore = true;
    document.Bookmarks.Create(document.Body.GetRange(details), "Details");

    Paragraph summary = document.Body.AddParagraph("Summary");   // no hyperlink: not in the outline
    summary.Properties.PageBreakBefore = true;
    document.Bookmarks.Create(document.Body.GetRange(summary), "Summary");

    // PAGE and NUMPAGES render as "Page 3 of 3" without UpdateFieldsBeforeExport
    Paragraph pageNumber = document.Body.AddParagraph("Page ");
    pageNumber.InlineElements.Add(new Field("PAGE"));
    pageNumber.AddText(" of ");
    pageNumber.InlineElements.Add(new Field("NUMPAGES"));

    // DOCPROPERTY needs an update, otherwise its result is empty in the PDF
    document.DocumentProperties.Title = "Annual Report";
    Paragraph title = document.Body.AddParagraph("Title: ");
    title.InlineElements.Add(new Field("DOCPROPERTY Title"));

    PdfExportOptions options = new PdfExportOptions() { UpdateFieldsBeforeExport = true };
    using (FileStream output = File.Create("outline.pdf"))
        document.ExportToPdf(output, options);   // outline: "Details" only
}
```

- The API exports stored field results. `PAGE` and `NUMPAGES` are calculated during layout and are correct without an update. Other fields (`DATE`, `DOCPROPERTY`, `MERGEFIELD`, a field you inserted in code) need `UpdateFieldsBeforeExport = true` or `document.UpdateAllFields()` first ([fields-mail-merge.md](fields-mail-merge.md)).
- The PDF outline contains only document bookmarks that some hyperlink in the document points to. An unreferenced bookmark is not in the outline. To get an outline, build a contents list of hyperlinks ([hyperlinks-bookmarks.md](hyperlinks-bookmarks.md)).

## Accessible and Archival PDF (PDF/UA, PDF/A)

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.docx"))
using (WordDocument document = new WordDocument(input)) {
    document.DocumentProperties.Title = "Annual Report";   // a title helps screen reader users

    PdfExportOptions options = new PdfExportOptions() {
        PdfUACompatibility = PdfUACompatibility.PdfUA1,
        PdfACompatibility = PdfACompatibility.PdfA3a      // PDF/UA-1 can be combined with PDF/A; PDF/UA-2 cannot
    };
    try {
        using (FileStream output = File.Create("result_accessible.pdf"))
            document.ExportToPdf(output, options);
    }
    catch (PdfExportException e) {
        // The options conflict with the selected PDF/A or PDF/UA level
        foreach (string error in e.ValidationErrors)
            Console.WriteLine(error);
    }
}
```

Conflicts throw `PdfExportException` (not wrapped) with the messages in `ValidationErrors`:

| Combination | Result |
|---|---|
| Any PDF/A level + `EncryptionOptions` | "Encryption is not supported in a PDF/A document." |
| `PdfA1a`/`PdfA1b`/`PdfA2a`/`PdfA2b` + `Attachments` | Not supported; use `PdfA3a`/`PdfA3b` |
| Any PDF/A level + `PdfUA2` | "The specified PDF/A and PDF/UA compatibility levels cannot be combined." |
| PDF/A or PDF/UA + `NonEmbeddedFonts` | "All fonts should be embedded into PDF/A and PDF/UA documents." |
| PDF/A + `ShowPrintDialogOnOpen = true` | Forbidden by PDF/A |

## Encrypt, Sign, and Attach Files

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;
using System.IO;
using System.Security.Cryptography.X509Certificates;
using System.Text;

using (FileStream input = File.OpenRead("input.docx"))
using (WordDocument document = new WordDocument(input)) {
    PdfExportOptions options = new PdfExportOptions() {
        // DevExpress.Docs.Pdf.EncryptionOptions(ownerPassword, userPassword)
        EncryptionOptions = new EncryptionOptions("owner-password", "user-password") {
            Algorithm = EncryptionAlgorithm.AES256,
            PrintPermissions = DocumentPrintPermissions.Allowed,
            ModificationPermissions = DocumentModificationPermissions.NotAllowed,
            DataExtractionPermissions = DocumentDataExtractionPermissions.NotAllowed,
            InteractivityPermissions = DocumentInteractivityPermissions.NotAllowed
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
        document.ExportToPdf(output, options);
}
```

The user password opens the PDF; the owner password lifts the restrictions. `SignatureOptions` also has `ContactInfo`, `SigningTime`, and `CertificationLevel`. On .NET Framework, load the certificate with `new X509Certificate2("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD")`.

## Handle Export Errors

`ExportToPdf` throws `Exception` "Cannot export the document to PDF." with the cause in `InnerException` when, for example, `PageRange` contains no page of the document or invalid permission combinations are set. PDF/A and PDF/UA conflicts throw `PdfExportException` directly. A `null` stream or options object throws `ArgumentNullException`.

## Gotchas

- `ExportComments` is `true` by default: review comments end up in the PDF that you send to customers, and pages are scaled down to fit the comment pane. Set `ExportComments = false` for final documents.
- `PageRange` parsing is lenient. Pages outside the document are ignored if at least one page matches (`"1,5"` in a 3-page document exports page 1). A range with no existing page (`"5"`) or page `0` throws. A string that is not a range (`"abc"`) exports all pages without an error. Validate user input yourself.
- With any non-empty `PageRange`, the PDF has no outline, even when the range covers all pages.
- `UpdateFieldsBeforeExport = true` changes the source `WordDocument`: updated results stay in the document and are saved with it.
- `ExportToPdf` does not close the output stream. Dispose it yourself.
- Name clash: `DevExpress.Docs.Office.EncryptionOptions` (Word file encryption, [security.md](security.md)) and `DevExpress.Docs.Pdf.EncryptionOptions` (PDF passwords) both exist. If a file imports both namespaces, use an alias (`using PdfEncryptionOptions = DevExpress.Docs.Pdf.EncryptionOptions;`).
- `PdfExportOptions` here is `DevExpress.Docs.Word.Export.PdfExportOptions`. Do not use legacy `DevExpress.XtraPrinting.PdfExportOptions` ([migration.md](migration.md)).
- Fonts: on Linux and in containers, install the fonts the document uses; otherwise text is measured and drawn with substitute fonts ([getting-started.md](getting-started.md)).
