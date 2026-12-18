# PDF/A and PDF/UA Compliance

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Convert a document to PDF/A-1b, PDF/A-2b, or PDF/A-3b for archiving
- Convert a document to PDF/UA-1 for accessibility
- Validate a document against PDF/A or PDF/UA and list the issues
- Declare conformance for a document you built to the standard yourself

| Conformance level | Convert | Validate |
|---|---|---|
| PDF/A-1b, PDF/A-2b, PDF/A-3b (`PDF_A1B`, `PDF_A2B`, `PDF_A3B`) | Yes | Yes |
| PDF/A-1a, PDF/A-2a, PDF/A-3a (`PDF_A1A`, `PDF_A2A`, `PDF_A3A`) | No | Yes |
| PDF/UA-1 (`PdfUACompatibility.PDF_UA_1`) | Yes | Yes |
| PDF/UA-2 (`PDF_UA_2`) | No | Yes |

## Convert to PDF/A and Validate

`convertToPdfA` embeds fonts, adds an output intent, removes what the standard forbids (encryption, JavaScript, XFA), and writes the conformance level to XMP metadata. It changes the document in memory; save it afterwards. Validate after converting: conversion cannot fix every issue.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ArchivePdfA {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            ConversionResult conversion = document.convertToPdfA(PdfACompatibility.PDF_A3B);
            System.out.println("Conversion: " + conversion.getStatus());          // SUCCESS, WARNINGS, ERRORS
            for (ComplianceIssue issue : conversion.getIssues())
                System.out.println("  " + issue.getSeverity() + " " + issue.getRule() + ": " + issue.getMessage());

            ValidationResult validation = document.validatePdfA(PdfACompatibility.PDF_A3B);
            System.out.println("PDF/A-3b valid: " + validation.getIsValid());
            for (ComplianceIssue issue : validation.getIssues()) {
                String where = issue.getPageIndex() >= 0 ? "page " + (issue.getPageIndex() + 1) : "document";
                System.out.println("  " + issue.getSeverity() + " (" + where + ") " + issue.getRule() + ": " + issue.getMessage());
            }

            if (conversion.getStatus() != ConversionStatus.ERRORS && validation.getIsValid()) {
                try (OutputStream output = Files.newOutputStream(Path.of("archive.pdf"))) {
                    document.save(output);
                }
            }
        }
    }
}
```

| Level | Embedded files (attachments) |
|---|---|
| PDF/A-1b | Removed |
| PDF/A-2b | Kept; reported as `EMBEDDED_FILES_NOT_VALIDATED` (an error) |
| PDF/A-3b | Kept, any type: use it for ZUGFeRD/Factur-X invoices |

- Errors make validation fail; warnings and information messages do not.
- Converting removes signatures (the content changes). Convert first, then sign.
- An encrypted document loses its encryption: PDF/A does not allow it.

## Convert to PDF/UA

PDF/UA needs a title and a tagged document. `convertToPdfUA` sets viewer preferences and the tagged flag, adds descriptions to links and fields, and embeds fonts, but it cannot tag untagged content: build the structure tree first ([structure-tree.md](structure-tree.md)) or start from a tagged file.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ConvertPdfUA {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("tagged.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            document.getMetadata().getDocumentInfo().setTitle("Annual Report");
            document.convertToPdfUA(PdfUACompatibility.PDF_UA_1);
            ValidationResult validation = document.validatePdfUA(PdfUACompatibility.PDF_UA_1);
            for (ComplianceIssue issue : validation.getIssues())
                System.out.println(issue.getSeverity() + ": " + issue.getMessage());
            if (validation.getIsValid()) {
                try (OutputStream output = Files.newOutputStream(Path.of("accessible.pdf"))) {
                    document.save(output);
                }
            }
        }
    }
}
```

For a document that must meet both standards, call `convertToPdfUA` and then `convertToPdfA` on the same document.

## Validation Options

Validation checks the document as it would be saved. For a loaded signed document that is saved as an incremental update, `new ValidationOptions()` with `setForcePreProcessing(true)` validates the fully rewritten document instead; the next `save` then rewrites the file and invalidates existing signatures.

## Declare Conformance Without Conversion

`document.getMetadata().setPdfACompatibility(PdfACompatibility.PDF_A3B)` and `setPdfUACompatibility(PdfUACompatibility.PDF_UA_1)` only write the claim to XMP metadata. Use them for documents you built to the standard, and validate afterwards.

## Output Intents

`document.getOutputIntents()` lists the color profiles. `convertToPdfA` adds sRGB (or a CMYK profile for CMYK-only documents) when the document uses device colors.
