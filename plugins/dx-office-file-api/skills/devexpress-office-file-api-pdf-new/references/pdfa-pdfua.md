# PDF/A and PDF/UA Compliance

## When you need to:
- Check whether a PDF conforms to PDF/A-1/2/3 (a/b) or PDF/UA-1/2
- Convert an existing PDF to PDF/A for archiving
- Make a tagged PDF conform to PDF/UA (accessibility)
- List and act on compliance issues (missing fonts, metadata, tags, and so on)

## API Overview

| Member | Returns | Description |
|---|---|---|
| `ValidatePdfA(PdfACompatibility)` / `(PdfACompatibility, ValidationOptions)` | `ValidationResult` | Checks the document against a PDF/A level; does not change it |
| `ValidatePdfUA(PdfUACompatibility)` / `(PdfUACompatibility, ValidationOptions)` | `ValidationResult` | Checks the document against PDF/UA |
| `ConvertToPdfA(PdfACompatibility)` | `ConversionResult` | Changes the document in memory to meet PDF/A; call `Save` afterwards |
| `ConvertToPdfUA(PdfUACompatibility)` | `ConversionResult` | Sets the PDF/UA claim, mark info, and viewer settings; call `Save` afterwards |
| `OutputIntents` | `IList<OutputIntent>` | Color profiles; `ConvertToPdfA` adds an sRGB output intent if none exists |

`PdfACompatibility`: `PdfA1a`, `PdfA1b`, `PdfA2a`, `PdfA2b`, `PdfA3a`, `PdfA3b`. `PdfUACompatibility`: `PdfUA1`, `PdfUA2`.

`ValidationResult`: `IsValid`, `Issues`. `ConversionResult`: `Status` (`ConversionStatus.Success`, `Warnings`, `Errors`), `Issues`. Each `ComplianceIssue` has `Severity` (`Error`, `Warning`, `Information`), `Rule` (`ComplianceRule` enum, for example `FontNotEmbedded`, `ConformanceClaimMissing`, `AnnotationAppearanceMissing`, `EncryptionRemoved`, `SignaturesInvalidated`, `StructureTreeMissing`, `DocumentTitleMissing`), `Message`, and `PageIndex` (`-1` for document-level issues).

## Validate a Document

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("Report.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    ValidationResult result = pdfDocument.ValidatePdfA(PdfACompatibility.PdfA2b);
    Console.WriteLine(result.IsValid ? "PDF/A-2b compliant" : "Not compliant");
    foreach (ComplianceIssue issue in result.Issues) {
        string where = issue.PageIndex >= 0 ? $"page {issue.PageIndex + 1}" : "document";
        Console.WriteLine($"{issue.Severity} {issue.Rule} ({where}): {issue.Message}");
    }
}
```

A file that is not marked as PDF/A reports `ConformanceClaimMissing`. A PDF/A file validated against another level reports `ConformanceClaimMismatch`.

## Convert to PDF/A

`ConvertToPdfA` embeds fonts, adds the output intent and XMP conformance claim, and removes or replaces content that the level prohibits. Check `ConversionResult.Issues` for what the conversion changed, then validate: a `Success` status does not guarantee a valid file (for example, an empty signature field without an appearance still fails with `AnnotationAppearanceMissing`).

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;
using System.Linq;

using (FileStream input = File.OpenRead("Report.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    ConversionResult conversion = pdfDocument.ConvertToPdfA(PdfACompatibility.PdfA3b);
    foreach (ComplianceIssue issue in conversion.Issues)
        Console.WriteLine($"{issue.Severity} {issue.Rule}: {issue.Message}");   // e.g. Warning EncryptionRemoved

    if (conversion.Status == ConversionStatus.Errors) {
        Console.WriteLine("Conversion failed; the document was not saved.");
        return;
    }

    ValidationResult check = pdfDocument.ValidatePdfA(PdfACompatibility.PdfA3b);
    if (!check.IsValid) {
        foreach (var rule in check.Issues.Select(i => i.Rule).Distinct())
            Console.WriteLine($"Still failing: {rule}");
        return;
    }

    using (FileStream output = File.Create("Report_PDFA.pdf"))
        pdfDocument.Save(output);
}
```

Typical conversion warnings: `EncryptionRemoved` (PDF/A forbids encryption; open an encrypted file with the owner password first), `SignaturesInvalidated` (convert before signing, then sign the PDF/A file — see [digital-signatures.md](digital-signatures.md)), `XfaRemoved`, `ActionsRemoved`, `EmbeddedFilesRemoved`, `TransparencyRemoved`, `FontSubstituted`.

Use PDF/A-3 (`PdfA3a`/`PdfA3b`) when the file must keep embedded files, for example a ZUGFeRD/Factur-X invoice ([metadata-attachments.md](metadata-attachments.md)). The "a" levels (`PdfA1a`, `PdfA2a`, `PdfA3a`) also require a tagged document.

## Make a Document PDF/UA-Compliant

`ConvertToPdfUA` does not tag content. Before converting, build the structure tree that tags every content fragment ([structure-tree.md](structure-tree.md)), set the document title, and set the language. The conversion then adds the PDF/UA claim, `MarkInfo`, and `ViewerPreferences.DisplayDocTitle`.

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Drawing.Printing;
using System;
using System.Drawing;
using System.Globalization;
using System.IO;

using (PdfDocument document = new PdfDocument()) {
    Page page = document.Pages.Add(DXPaperKind.A4);

    StructureElement root = document.StructureTree.AddChildElement(Pdf17StructureType.Document);
    root.AddChildElement(Pdf17StructureType.H1).AddFragment(page, new TextFragment {
        Text = "Invoice", Location = new PointF(50, 800),
        Font = new TextFont("Arial", TextFontStyle.Bold), FontSize = 24
    });
    root.AddChildElement(Pdf17StructureType.P).AddFragment(page, new TextFragment {
        Text = "Total: $50.00", Location = new PointF(50, 700), Font = new TextFont("Arial")
    });

    document.Metadata.DocumentInfo.Title = "Invoice";
    document.LanguageCulture = new CultureInfo("en-US");

    document.ConvertToPdfUA(PdfUACompatibility.PdfUA1);
    ValidationResult result = document.ValidatePdfUA(PdfUACompatibility.PdfUA1);
    foreach (ComplianceIssue issue in result.Issues)
        Console.WriteLine($"{issue.Rule}: {issue.Message}");

    using (FileStream output = File.Create("Invoice_PDFUA.pdf"))
        document.Save(output);
}
```

Common PDF/UA issues and fixes:

| `ComplianceRule` | Fix |
|---|---|
| `StructureTreeMissing`, `ContentNotTagged` | Add content through `StructureElement.AddFragment` ([structure-tree.md](structure-tree.md)) |
| `StructureNestingInvalid` | Put elements under a `Document` root element |
| `DocumentTitleMissing` | Set `Metadata.DocumentInfo.Title` |
| `LanguageMissing` | Set `PdfDocument.LanguageCulture` |
| `TabOrderNotStructure` | Set `page.TabOrder = AnnotationTabOrder.StructureOrder` on pages with annotations |
| `FormFieldAlternateNameMissing` | Set `FormField.AlternateName` on each field |
| `AlternateDescriptionMissing` | Set `StructureElement.AlternateDescription` on `Figure` and `Formula` elements |

## Important Notes

- `Validate*` methods only read the document. `Convert*` methods change it in memory; nothing is written until `Save`.
- Run conversion before signing: conversion rewrites the file and invalidates existing signatures.
- `ValidationOptions.ForcePreProcessing = true` validates the document as if it were fully rewritten on save (use it to check an edited document before you save it).
