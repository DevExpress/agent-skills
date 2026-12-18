# Export Workbooks to PDF

## When you need to:
- Convert a workbook (XLSX, XLS, CSV, ...) to PDF: to a file, a channel, or a `byte[]`
- Export only some sheets, or include hidden sheets
- Produce an accessible (PDF/UA) or archival (PDF/A) document
- Set PDF metadata, password-protect, digitally sign, or attach files to the exported PDF
- Reduce PDF size, control the culture of cell text, or convert a folder of workbooks

## Concept

`Workbook.exportToPdf` renders sheets to PDF. Every overload ends with `int... sheetIndexes`; omit them to export all visible sheets. Indexes refer to `workbook.getSheets()` (worksheets **and chart sheets**, in tab order), not to `getWorksheets()`. Settings are in `com.devexpress.docs.spreadsheet.exports.PdfExportOptions`; the types it uses (`PdfACompatibility`, `PdfUACompatibility`, `ImageQuality`, `MetadataExportMode`, `EncryptionOptions`, `Attachment`, `SignatureOptions`) are in **`com.devexpress.docs.pdf`**.

| Overload | Result |
|---|---|
| `exportToPdf(OutputStream, int...)` / `exportToPdf(WritableByteChannel, int...)` | Writes the PDF; does not close the stream |
| `exportToPdf(OutputStream \| WritableByteChannel, PdfExportOptions, int...)` | Same, with options |
| `byte[] exportToPdf(int...)` / `byte[] exportToPdf(PdfExportOptions, int...)` | Returns the PDF |

There is no page setup API (orientation, paper size, margins, print area, scaling, headers and footers) and no export to images or HTML. The export uses the page settings stored in a loaded file (an A4 landscape sheet from an XLSX file stays A4 landscape); sheets created in code use Letter portrait.

## Export a Workbook or Specific Sheets

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.channels.FileChannel;
import java.nio.file.*;

public class ExportToPdf {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("Document.xlsx"));
             Workbook workbook = new Workbook(input)) {

            // All visible, non-empty sheets
            try (OutputStream output = Files.newOutputStream(Path.of("output", "Document.pdf"))) {
                workbook.exportToPdf(output);
            }

            // One sheet, found by name (indexes refer to getSheets())
            int summaryIndex = -1;
            for (int i = 0; i < workbook.getSheets().getCount(); i++)
                if (workbook.getSheets().get(i).getName().equalsIgnoreCase("Summary"))
                    summaryIndex = i;
            if (summaryIndex < 0)
                throw new IllegalStateException("The workbook has no 'Summary' sheet.");
            try (FileChannel channel = FileChannel.open(Path.of("output", "Summary.pdf"),
                    StandardOpenOption.CREATE, StandardOpenOption.WRITE, StandardOpenOption.TRUNCATE_EXISTING)) {
                workbook.exportToPdf(channel, summaryIndex);
            }

            // byte[], for example for an HTTP response
            byte[] pdf = workbook.exportToPdf(0, 1);
            System.out.println("PDF bytes: " + pdf.length);
        }
    }
}
```

- **Hidden sheets are skipped**, even when you pass their index. Call `setExportHiddenSheets(true)` to export hidden and very hidden sheets.
- **Empty worksheets are skipped** (no cell values). If every exported sheet is empty or hidden, the result is a PDF with no pages and no exception; many viewers refuse to open it. If the PDF must have content, check `worksheet.getUsedRange().getHasData()` (an empty sheet returns `A1` with `false`) and the sheet visibility first.
- A wrong index throws `JavaException` "Cannot export the document to PDF."; `getCause()` is `ArgumentOutOfRangeException` "...The sheet index 7 is out of allowed range (0 to 2).".
- **Formulas are calculated before export by default** (`getCalculateBeforeExport()` is `true`): after `exportToPdf`, formula cells in the `Workbook` object have values.

## Configure Export Options

```java
import com.devexpress.docs.pdf.ImageQuality;
import com.devexpress.docs.pdf.MetadataExportMode;
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.docs.spreadsheet.exports.PdfExportOptions;

import java.io.*;
import java.nio.file.*;
import java.util.Locale;

public class PdfOptions {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            PdfExportOptions options = new PdfExportOptions();
            options.setExportHiddenSheets(true);
            options.setCulture(Locale.GERMANY);              // 1.234,50 instead of 1,234.50 in cell text
            options.setConvertImagesToJpeg(true);
            options.setImageQuality(ImageQuality.MEDIUM);
            options.setMetadataExportMode(MetadataExportMode.MERGE);
            options.getDocumentOptions().setTitle("Quarterly Report");   // getDocumentOptions() has no setter
            options.getDocumentOptions().setAuthor("Finance Team");

            try (OutputStream output = Files.newOutputStream(Path.of("output", "report.pdf"))) {
                workbook.exportToPdf(output, options);
            }
        }
        System.out.println("Size: " + Files.size(Path.of("output", "report.pdf")));
    }
}
```

| `PdfExportOptions` member | Default | Notes |
|---|---|---|
| `setExportHiddenSheets(boolean)` | `false` | Hidden and very hidden sheets |
| `setCalculateBeforeExport(boolean)` | `true` | Calculates formulas with outdated results |
| `setCulture(Locale)` | invariant | Culture of formatted cell text. `workbook.setCulture` does **not** affect the export |
| `setPdfACompatibility(PdfACompatibility)` | `NONE` | `PDF_A1A`, `PDF_A1B`, `PDF_A2A`, `PDF_A2B`, `PDF_A3A`, `PDF_A3B` |
| `setPdfUACompatibility(PdfUACompatibility)` | `NONE` | `PDF_UA_1`, `PDF_UA_2` (PDF 2.0) |
| `setMetadataExportMode(MetadataExportMode)` | `MERGE` | `MERGE` (document options first, then workbook properties), `SOURCE_DOCUMENT_PROPERTIES`, `PDF_DOCUMENT_OPTIONS` |
| `getDocumentOptions()` | empty | `DocumentExportOptions`: `setTitle`, `setAuthor`, `setSubject`, `setKeywords`, `setApplication`, `setProducer` |
| `setConvertImagesToJpeg(boolean)` / `setImageQuality(ImageQuality)` | `false` / `HIGHEST` | `LOWEST`, `LOW`, `MEDIUM`, `HIGH`, `HIGHEST` |
| `setRasterizeImages(boolean)` / `setRasterizationResolution(int)` | `false` / `96` | Values below 96 throw `ArgumentException` |
| `setNonEmbeddedFonts(String)` | `""` (embed all) | Font names separated by `;`, `"*"` for none. Not allowed with PDF/A or PDF/UA |
| `setShowPrintDialogOnOpen(boolean)` | `false` | Not allowed with PDF/A |
| `setEncryptionOptions(com.devexpress.docs.pdf.EncryptionOptions)` | `null` | PDF passwords and permissions |
| `getSignatureOptions()` | empty | Certificate and signature details |
| `getAttachments()` | empty | `Collection<Attachment>` |

To export the formula results stored in the file without calculation, call `setCalculateBeforeExport(false)`. Do this only for workbooks you did not modify: a formula you set in code and never calculated is exported empty.

## Accessible and Archival PDF (PDF/UA, PDF/A)

```java
import com.devexpress.docs.office.PdfExportException;
import com.devexpress.docs.pdf.PdfACompatibility;
import com.devexpress.docs.pdf.PdfUACompatibility;
import com.devexpress.docs.spreadsheet.*;
import com.devexpress.docs.spreadsheet.exports.PdfExportOptions;

import java.io.*;
import java.nio.file.*;

public class AccessiblePdf {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            // Alternative text for pictures, charts, and shapes, or mark them as decorative
            for (Worksheet worksheet : workbook.getWorksheets())
                for (ShapeBase shape : worksheet.getShapes())
                    if (shape.getAlternativeText() == null || shape.getAlternativeText().isBlank())
                        shape.setDecorative(true);

            PdfExportOptions options = new PdfExportOptions();
            options.setPdfUACompatibility(PdfUACompatibility.PDF_UA_1);
            options.setPdfACompatibility(PdfACompatibility.PDF_A3A);   // PDF/UA-1 can be combined with PDF/A
            options.getDocumentOptions().setTitle("Annual Report");     // screen readers announce the title

            Path target = Path.of("output", "report-accessible.pdf");
            try {
                byte[] pdf = workbook.exportToPdf(options);
                Files.write(target, pdf);                                // write only after a successful export
                System.out.println("Written: " + target);
            } catch (PdfExportException e) {
                // The options conflict with the PDF/A or PDF/UA level
                for (String error : e.getValidationErrors())
                    System.err.println(error);
                throw e;
            }
        }
    }
}
```

Conflicts throw `com.devexpress.docs.office.PdfExportException`; `getValidationErrors()` lists the reasons:

| Combination | Message |
|---|---|
| Any PDF/A level + `setEncryptionOptions` | "Encryption is not supported in a PDF/A document." |
| `PDF_UA_2` + any PDF/A level | "The specified PDF/A and PDF/UA compatibility levels cannot be combined." |
| PDF/A or PDF/UA + `setNonEmbeddedFonts` | "All fonts should be embedded into PDF/A and PDF/UA documents." |
| Any PDF/A level + `setShowPrintDialogOnOpen(true)` | "The PDF/A standard implicitly forbids showing the print dialog on opening a document." |
| `PDF_UA_2` + `AES_128` encryption | "Only AES-256 encryption is supported in PDF/UA-2 documents." |
| `PDF_A1*`/`PDF_A2*` + attachments | "File attachments are not supported in PDF/A-1a, PDF/A-1b, PDF/A-2a, and PDF/A-2b documents." Use `PDF_A3A`/`PDF_A3B` |

- The `a` levels (`PDF_A1A`, `PDF_A2A`, `PDF_A3A`) and PDF/UA produce a tagged PDF. PDF/A-1 does not support transparency.
- PDF/UA-2 writes PDF 2.0.
- Shape accessibility members are on `ShapeBase`: `setAlternativeText(String)` and `setDecorative(boolean)`. Do not rely on color alone to convey information in the sheet.

## Encrypt and Attach Files

Passwords come from environment variables in this sample: a password in source code is visible to everyone who can read the code or the repository. In an application, read it from the user or a secret store.

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.docs.spreadsheet.DocumentFormat;
import com.devexpress.docs.spreadsheet.SaveOptions;
import com.devexpress.docs.spreadsheet.Workbook;
import com.devexpress.docs.spreadsheet.exports.PdfExportOptions;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.time.OffsetDateTime;

public class ProtectedPdf {
    public static void main(String[] args) throws Exception {
        String ownerPassword = requireEnv("PDF_OWNER_PASSWORD");   // required: controls permissions
        String userPassword = requireEnv("PDF_USER_PASSWORD");     // required to open the PDF
        Files.createDirectories(Path.of("output"));

        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            // com.devexpress.docs.pdf.EncryptionOptions, not com.devexpress.docs.office.EncryptionOptions (XLSX encryption)
            EncryptionOptions encryption = new EncryptionOptions(ownerPassword, userPassword);
            encryption.setAlgorithm(EncryptionAlgorithm.AES_256);                        // default AES_128
            encryption.setPrintPermissions(DocumentPrintPermissions.ALLOWED);
            encryption.setModificationPermissions(DocumentModificationPermissions.NOT_ALLOWED);
            encryption.setDataExtractionPermissions(DocumentDataExtractionPermissions.ACCESSIBILITY);
            encryption.setInteractivityPermissions(DocumentInteractivityPermissions.NOT_ALLOWED);

            PdfExportOptions options = new PdfExportOptions();
            options.setEncryptionOptions(encryption);

            // Attach the first worksheet as CSV (a CSV file holds one worksheet)
            SaveOptions csv = new SaveOptions();
            csv.setDocumentFormat(DocumentFormat.CSV);
            csv.getCsvOptions().setWorksheet(workbook.getWorksheets().get(0));
            Attachment data = new Attachment("source.csv", workbook.save(csv));
            data.setMimeType("text/csv");
            data.setDescription("Source data");
            data.setRelationship(AssociatedFileRelationship.DATA);   // default SOURCE
            OffsetDateTime now = OffsetDateTime.now();
            data.setCreationDate(now);                                 // both dates are required, see below
            data.setModificationDate(now);
            options.getAttachments().add(data);

            try (OutputStream output = Files.newOutputStream(Path.of("output", "report-protected.pdf"))) {
                workbook.exportToPdf(output, options);
            }
        }
        String head = new String(Files.readAllBytes(Path.of("output", "report-protected.pdf")), StandardCharsets.ISO_8859_1);
        System.out.println("Encrypted: " + head.contains("/Encrypt"));
    }

    static String requireEnv(String name) {
        String value = System.getenv(name);
        if (value == null || value.isBlank())
            throw new IllegalStateException("Set the " + name + " environment variable.");
        return value;
    }
}
```

- `new EncryptionOptions(owner, user)`: a `null` or empty owner password throws `ArgumentException`. An empty user password is allowed (the PDF opens without a password, the permissions still apply).
- Permission defaults are `ALLOWED`. Enum values: print `NOT_ALLOWED`, `LOW_QUALITY`, `ALLOWED`; modification `NOT_ALLOWED`, `DOCUMENT_ASSEMBLING`, `ALLOWED`; data extraction `NOT_ALLOWED`, `ACCESSIBILITY`, `ALLOWED`; interactivity `NOT_ALLOWED`, `FORM_FILL_AND_SIGN`, `ALLOWED`.
- **Set both `setCreationDate` and `setModificationDate` on every `Attachment`.** If either is `null` (the default), `exportToPdf` throws `NullPointerException` ("Cannot invoke ...DateTime.getKind()").
- Attachments are allowed with PDF/A-3 but not with PDF/A-1 or PDF/A-2. CSV options: [workbooks.md](workbooks.md).

## Sign the PDF

```java
import com.devexpress.docs.pdf.HashAlgorithm;
import com.devexpress.docs.pdf.SignatureOptions;
import com.devexpress.docs.spreadsheet.Workbook;
import com.devexpress.docs.spreadsheet.exports.PdfExportOptions;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class SignedPdf {
    public static void main(String[] args) throws Exception {
        String certificatePassword = System.getenv("SIGNING_PASSWORD");
        if (certificatePassword == null || certificatePassword.isBlank())
            throw new IllegalStateException("Set the SIGNING_PASSWORD environment variable.");
        Files.createDirectories(Path.of("output"));

        PdfExportOptions options = new PdfExportOptions();
        SignatureOptions signature = options.getSignatureOptions();
        try (InputStream certificate = Files.newInputStream(Path.of("YOUR_CERTIFICATE.p12"))) {   // PKCS#12 (.p12/.pfx)
            signature.setCertificate(certificate, certificatePassword);
        }
        signature.setSignerName("Finance Team");
        signature.setReason("Approved");
        signature.setLocation("Head Office");
        signature.setHashAlgorithm(HashAlgorithm.SHA_256);   // default SHA_256; SHA_384, SHA_512

        // Sign into a byte array: some builds throw "Stream does not support reading" for a write-only OutputStream.
        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Files.write(Path.of("output", "report-signed.pdf"), workbook.exportToPdf(options));
        }
        String pdf = new String(Files.readAllBytes(Path.of("output", "report-signed.pdf")), StandardCharsets.ISO_8859_1);
        System.out.println("Signed: " + pdf.contains("/ByteRange"));
    }
}
```

`SignatureOptions.setCertificate` also accepts `(byte[], String)`, `(ReadableByteChannel, String)`, `(KeyStore, String alias, char[] password)`, and `(X509Certificate, PrivateKey)`. Other members: `setContactInfo`, `setSigningTime(OffsetDateTime)`, `setCertificationLevel(CertificationLevel)` (`NO_CERTIFICATION` default, `NO_CHANGES_ALLOWED`, `FILL_FORMS`, `FILL_FORMS_AND_ANNOTATE`).

## Convert a Folder of Workbooks

Use one `Workbook` per file and close it before the next one. One bad file should not stop the batch:

```java
import com.devexpress.docs.spreadsheet.Workbook;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class ConvertFolder {
    public static void main(String[] args) throws Exception {
        Path inputFolder = Path.of(args.length > 0 ? args[0] : ".");
        Path outputFolder = Path.of("output", "pdf");
        Files.createDirectories(outputFolder);

        List<Path> files = new ArrayList<>();
        try (DirectoryStream<Path> stream = Files.newDirectoryStream(inputFolder, "*.{xlsx,xlsm,xlsb,xls}")) {
            for (Path file : stream)
                if (Files.isRegularFile(file))
                    files.add(file);
        }

        int failed = 0;
        for (Path file : files) {
            String name = file.getFileName().toString();
            Path target = outputFolder.resolve(name.substring(0, name.lastIndexOf('.')) + ".pdf");
            try (InputStream input = Files.newInputStream(file);
                 Workbook workbook = new Workbook(input)) {
                byte[] pdf = workbook.exportToPdf();
                Files.write(target, pdf);              // no partial PDF when the export fails
                System.out.println(name + " -> " + target.getFileName());
            } catch (RuntimeException e) {             // JavaException and other unchecked API errors
                failed++;
                System.err.println(name + ": " + e.getMessage() + (e.getCause() != null ? " (" + e.getCause().getMessage() + ")" : ""));
            }
        }
        System.out.println("Converted: " + (files.size() - failed) + ", failed: " + failed);
    }
}
```

- Files come from users or other systems: set load limits and remove macros and external links before export ([security.md](security.md)).
- To convert files in parallel, give each task its own `Workbook` and close the executor in `finally` ([java-conventions.md](java-conventions.md#threads)).

## Fonts on Servers and in Containers

The export measures and draws text with the fonts installed on the machine and embeds them in the PDF. On Linux servers and in Docker images, install the fonts that the workbooks use (for example, the Microsoft core fonts or metric-compatible fonts, plus fontconfig) with the image's package manager at build time. Without them, text is drawn with substitute fonts: column widths, line breaks, and page breaks can differ from Excel. Platform packages: [getting-started.md](getting-started.md).

## Gotchas

- Name clash: `com.devexpress.docs.office.EncryptionOptions` encrypts the XLSX file ([security.md](security.md)); `com.devexpress.docs.pdf.EncryptionOptions` sets PDF passwords. Do not import both packages with `*`: import the class you need by name.
- `PdfExportOptions` is in `com.devexpress.docs.spreadsheet.exports`, not in `com.devexpress.docs.spreadsheet`.
- `exportToPdf` does not close the stream or channel you pass.
- `exportToPdf(OutputStream)` writes into the stream while it renders: if it throws, the file is incomplete. Export to `byte[]` and write the file after success when other systems pick up the output.
- A signed export (`getSignatureOptions().setCertificate(...)`) into a write-only `OutputStream` can throw `NotSupportedException` "Stream does not support reading". Export to `byte[]` and write the file.
- To export an encrypted workbook, load it with a password first ([security.md](security.md)). The PDF is not encrypted unless you set `setEncryptionOptions`.
