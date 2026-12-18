# Migrate from PdfDocumentProcessor to PdfDocument

## Overview

The new `DevExpress.Docs.Pdf` namespace replaces the legacy `DevExpress.Pdf` namespace. Both are available side by side — you can migrate incrementally.

| | Legacy | New |
|-|--------|-----|
| NuGet package | `DevExpress.Document.Processor` | `DevExpress.Docs.Pdf` |
| Namespace | `DevExpress.Pdf` | `DevExpress.Docs.Pdf` |
| Entry point | `PdfDocumentProcessor` | `PdfDocument` |

## Migration Steps

1. Add the `DevExpress.Docs.Pdf` NuGet package:
   ```bash
   dotnet add package DevExpress.Docs.Pdf
   ```

2. Optionally remove `DevExpress.Document.Processor` (if no other features from it are used).

3. Replace the namespace import:
   ```csharp
   // Before:
   // using DevExpress.Pdf;
   
   // After:
   using DevExpress.Docs.Pdf;
   ```

4. Replace types using the mapping tables below.

5. Test: open/save documents, edit content, verify output.

## Before/After Example

### Legacy API

```csharp
using DevExpress.Drawing;
using DevExpress.Pdf;
using System.Drawing;
using System.Linq;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor()) {
    processor.LoadDocument("Result.pdf");

    // Annotations
    PdfPageFacade pageFacade = processor.DocumentFacade.Pages[0];
    var freeTextAnnotations = pageFacade.Annotations
        .Where(a => a.Type == PdfAnnotationType.FreeText);
    foreach (PdfFreeTextAnnotationFacade freeText in freeTextAnnotations) {
        freeText.InteriorColor = new PdfRGBColor(0.36, 0.54, 0.66);
        freeText.BorderWidth = 0.5;
        freeText.TextJustification = PdfTextJustification.Centered;
    }

    // Watermark (using PdfGraphics)
    using (DXSolidBrush brush = new DXSolidBrush(Color.FromArgb(63, Color.Black))) {
        using (PdfGraphics graphics = processor.CreateGraphicsPageSystem()) {
            graphics.DrawString("WATERMARK", new DXFont("Arial", 48), brush,
                new RectangleF(100, 300, 400, 100), PdfStringFormat.GenericTypographic);
            graphics.AddToPageForeground(processor.Document.Pages[0]);
        }
    }

    processor.SaveDocument("Result_1.pdf");
}
```

### New API

```csharp
using DevExpress.Docs.Pdf;
using System.Drawing;
using System.IO;
using System.Linq;

using (FileStream input = File.OpenRead("Result.pdf"))
using (PdfDocument document = new PdfDocument(input, new LoadOptions())) {

    // Annotations — direct typed access
    Page page = document.Pages[0];
    var freeTextAnnotations = page.Annotations.OfType<FreeTextAnnotation>();
    foreach (FreeTextAnnotation freeText in freeTextAnnotations) {
        freeText.Color = PdfColor.DarkSlateGray;
        freeText.Border = new AnnotationBorder { Width = 0.5 };
        freeText.TextJustification = TextJustification.Centered;
    }

    // Watermark — TextFragment on every page
    TextFragment watermark = new TextFragment {
        Text = "WATERMARK",
        Location = new PointF(150, 400),
        FontSize = 72,
        RotationAngle = 45,
        ForegroundFill = new SolidFill(PdfColor.Red, 0.2f)
    };
    for (int i = 0; i < document.Pages.Count; i++)
        document.Pages[i].Fragments.Add(watermark);

    using (FileStream output = File.Create("Result_1.pdf"))
        document.Save(output);
}
```

## Type Mapping Tables

### Core Document Types

| Legacy (`DevExpress.Pdf`) | New (`DevExpress.Docs.Pdf`) |
|--------------------------|----------------------------|
| `PdfDocumentProcessor` | `PdfDocument` |
| `PdfDocumentFacade` | `PdfDocument` |
| `PdfPageFacade` | `Page` |
| `PdfPage` | `Page` |

### Annotation Types

| Legacy | New |
|--------|-----|
| `PdfAnnotation` | `BaseAnnotation` |
| `PdfAnnotationFacade` | `BaseAnnotation` |
| `PdfFreeTextAnnotationFacade` | `FreeTextAnnotation` |
| `PdfTextAnnotationFacade` | `TextAnnotation` |
| `PdfMarkupAnnotationFacade` | `MarkupAnnotation` |
| `PdfCircleAnnotationFacade` | `CircleAnnotation` |
| `PdfSquareAnnotationFacade` | `SquareAnnotation` |
| `PdfLineAnnotationFacade` | `LineAnnotation` |
| `PdfInkAnnotationFacade` | `InkAnnotation` |
| `PdfRedactAnnotationFacade` | `RedactionAnnotation` |
| `PdfCaretAnnotationFacade` | `CaretAnnotation` |
| `PdfRubberStampAnnotationFacade` | `RubberStampAnnotation` |
| `PdfFileAttachmentAnnotationFacade` | `FileAttachmentAnnotation` |
| `PdfPathAnnotationFacade` | `PathAnnotation` |
| `PdfPolygonAnnotationFacade` | `PolygonAnnotation` |
| `PdfPolyLineAnnotationFacade` | `PolylineAnnotation` |
| `PdfPopupAnnotation` | `PopupAnnotation` |
| `PdfLinkAnnotationFacade` | `LinkAnnotation` |
| `PdfAnnotationType` enum | Use `is` operator: `annotation is FreeTextAnnotation` |

### Widget Annotations

| Legacy | New |
|--------|-----|
| `PdfWidgetAnnotation` | `WidgetAnnotation` |
| `PdfWidgetFacade` | `WidgetAnnotation` |
| `PdfComboBoxWidgetFacade` | `ComboBoxWidgetAnnotation` |
| `PdfListBoxWidgetFacade` | `ListBoxWidgetAnnotation` |
| `PdfSignatureWidgetFacade` | `SignatureWidgetAnnotation` |
| `PdfCheckBoxWidgetFacade` | `CheckBoxWidgetAnnotation` |
| `PdfButtonWidgetFacade` | `ButtonWidgetAnnotation` |
| `PdfRadioButtonWidgetFacade` | `RadioGroupItemWidgetAnnotation` |
| `PdfTextWidgetFacade` | `TextBoxWidgetAnnotation` |

### Form Fields

| Legacy | New |
|--------|-----|
| `PdfAcroFormCheckBoxField` | `CheckBoxField` |
| `PdfAcroFormComboBoxField` | `ComboBoxField` |
| `PdfAcroFormGroupField` | `GroupField` |
| `PdfAcroFormListBoxField` | `ListBoxField` |
| `PdfAcroFormRadioGroupField` | `RadioGroupField` |
| `PdfAcroFormSignatureField` | `SignatureField` |
| `PdfAcroFormTextBoxField` | `TextBoxField` |

### Content Operations

| Legacy | New |
|--------|-----|
| `PdfGraphics.DrawString` | `Page.AddTextFragment(string, float, float)` or `Page.Fragments.Add(TextFragment)` |
| `PdfGraphics.DrawImage` | `Page.AddImageFragment(DXImage, float, float)` or `Page.Fragments.Add(ImageFragment)` |
| `PdfGraphics.DrawRectangle` | `Page.Fragments.Add(PathFragment.Rectangle(bounds, fill, outline))` |
| `PdfGraphics.DrawLine` | `Page.Fragments.Add(PathFragment.Line(x1, y1, x2, y2, outline))` |
| `PdfGraphics.DrawBezier`, `DrawEllipse`, `DrawPolygon`, `DrawPath` | `Page.Fragments.Add(PathFragment.Path(graphicsPath, fill, outline))`; build the `GraphicsPath` with `AppendLineSegment` and `AppendBezierSegment` (an ellipse is four Bézier segments; set `Closed = true` for closed shapes) |
| `PdfPageFacade.ClearContent` | `PdfDocument.ClearContent(int, List<OrientedRectangle>, ...)` |

### Encryption

| Legacy | New |
|--------|-----|
| `PdfEncryptionOptions` | `EncryptionOptions` (passwords are constructor arguments: `new EncryptionOptions(ownerPassword, userPassword)`) |
| `PdfSaveOptions.EncryptionOptions` + `SaveDocument(stream, saveOptions)` | `PdfDocument.Encrypt(EncryptionOptions)`, then `Save` |
| `PdfEncryptionOptions.InteractivityPermissions` | `EncryptionOptions.InteractivityPermissions` |
| `PdfEncryptionOptions.ModificationPermissions` | `EncryptionOptions.ModificationPermissions` |
| `PdfEncryptionOptions.DataExtractionPermissions` | `EncryptionOptions.DataExtractionPermissions` |
| `PdfEncryptionOptions.PrintingPermissions` | `EncryptionOptions.PrintPermissions` |

Set permissions on `EncryptionOptions` before you call `Encrypt`. `PdfDocument.InteractivityPermissions`, `ModificationPermissions`, `DataExtractionPermissions`, and `PrintPermissions` are read-only: they report the permissions of the loaded or encrypted document (see [security.md](security.md)).

### Color, Font, and Style Types

| Legacy | New |
|--------|-----|
| `PdfRGBColor` | `PdfColor` |
| `PdfColor` | `PdfColor` |
| `PdfColorSpace` | `ColorSpace` |
| `PdfTextJustification` | `TextJustification` |
| `PdfFont` | `TextFont` (from `DevExpress.Docs.Pdf`) |

### Icon and Action Types

| Legacy | New |
|--------|-----|
| `PdfRubberStampAnnotationIconName` | `RubberStampAnnotationIconName` |
| `PdfFileAttachmentAnnotationIconName` | `FileAttachmentAnnotationIconName` |
| `PdfTextAnnotationIconName` | `TextAnnotationIconName` |
| `PdfAction` | `InteractiveAction` |

Legacy icon names are `string` constants in static classes, and the legacy `IconName` properties are `string`. In the new API, `IconName` is typed: `TextAnnotation.IconName` takes the `TextAnnotationIconName` enum, `FileAttachmentAnnotation.IconName` takes the `FileAttachmentAnnotationIconName` enum, and `RubberStampAnnotation.IconName` takes the `RubberStampAnnotationIconName` struct. Replace string assignments and comparisons (`IconName == "Draft"`) with these values. For a stamp, use a static field (`RubberStampAnnotationIconName.Draft`) or `RubberStampAnnotationIconName.FromName("MyStamp")` for a custom name; `ToString()` returns the name and `IsCustom` tells custom stamps from standard ones.

### Document Metadata

| Legacy | New |
|--------|-----|
| `DevExpress.Pdf.PdfMetadata` | `DevExpress.Docs.Pdf.DocumentMetadata` |
| `DevExpress.Pdf.Xmp.XmpMetadata` | `DevExpress.Docs.Pdf.XmpMetadata` |
| `DevExpress.Pdf.Xmp.XmpSimpleNode` | `DevExpress.Docs.Pdf.XmpValue` |
| `DevExpress.Pdf.Xmp.XmpArray` | `XmpArray<T>` / `XmpDateArray` / `XmpStringArray` |

### Signatures, Compliance, Optimization, and Navigation

| Legacy | New |
|--------|-----|
| `PdfDocumentSigner.SaveDocument(stream, PdfSignatureBuilder[])` | `PdfDocument.AddSignature(SignatureField, SignatureOptions)`, then `Save` |
| `Pkcs7Signer` | `Pkcs7DocumentSigner` with `SignatureOptions` (see [digital-signatures.md](digital-signatures.md)) |
| `PdfDocumentSigner.GetSignatureInfo()` | `PdfDocument.GetSignatures()` |
| `PdfDocumentSigner.GetPdfPkcs7Signature(name)` / `PdfPkcs7Signature` | `PdfSignatureValidator.GetPkcs7Signature(name)` / `Pkcs7Signature` |
| `PdfDocumentConverter.Convert(PdfCompatibility)` | `PdfDocument.ConvertToPdfA(PdfACompatibility)` |
| `PdfConversionReport` / `PdfConversionIssue` | `ConversionResult` / `ComplianceIssue` |
| `PdfConversionIssueSeverity` / `PdfConversionStatus` | `ComplianceIssueSeverity` / `ConversionStatus` |
| `PdfDocumentProcessor.OptimizeDocument(PdfOptimizationOptions)` | `PdfDocument.Optimize(OptimizationOptions)` |
| `PdfImageCompressionOptions` | `ImageCompressionOptions` |
| `PdfDocumentProcessor.Document.Bookmarks` (`PdfBookmark`) | `PdfDocument.Bookmarks` (`Bookmark`) |
| `PdfDocumentProcessor.CreateBitmap` / `CreateDXBitmap` / `CreateSvgImage` | `PdfDocument.ExportToImages(ImageExportOptions, params int[])` |
| `PdfDocumentProcessor.CheckFormFieldNameCollisions` | `PdfDocument.GetFieldNameCollisions()` |

Legacy page numbers start at 1 (`CreateBitmap(1, ...)` is the first page); `ExportToImages` takes zero-based page indexes.

## Coexistence

Both namespaces can coexist in one project. Some type names exist in both (`PdfDocument`, `PdfColor`), so in a file that imports both namespaces these names fail with `CS0104` (ambiguous reference). Use aliases:

```csharp
using NewPdf = DevExpress.Docs.Pdf;
using LegacyPdf = DevExpress.Pdf;
```
