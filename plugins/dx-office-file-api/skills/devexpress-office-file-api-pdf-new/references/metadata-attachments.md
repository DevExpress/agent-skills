# Metadata and Attachments — New PDF Document API

## When You Need to:
- Read or write standard PDF document properties (Title, Author, Subject, Keywords)
- Read or write XMP metadata schemas (Dublin Core, PDF, XMP rights)
- Embed file attachments in a PDF document
- Attach a ZUGFeRD/Factur-X electronic invoice XML to a PDF

## Document Metadata

Access standard PDF metadata via `PdfDocument.Metadata`:

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream documentInput = File.OpenRead("input.pdf"))
using (PdfDocument document = new PdfDocument(documentInput)) {

    // Read/write standard document info via DocumentInfo
    DocumentInfo info = document.Metadata.DocumentInfo;
    info.Title = "Annual Report 2026";
    info.Author = "Finance Team";
    info.Subject = "Q4 Financial Summary";
    info.Keywords = "finance, annual report, 2026";

    using (FileStream output = File.Create("output.pdf"))
        document.Save(output);
}
```

## XMP Metadata

XMP metadata provides richer, schema-based metadata stored as XML in the PDF. Access it via `DocumentMetadata.Xmp`:

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

// Load XMP from a file and embed it
using (FileStream documentInput = File.OpenRead("input.pdf"))
using (PdfDocument document = new PdfDocument(documentInput)) {
    using (FileStream xmlStream = new FileStream("metadata.xml", FileMode.Open, FileAccess.Read)) {
        document.Metadata.Xmp = XmpMetadata.FromStream(xmlStream);
    }
    using (FileStream output = File.Create("output.pdf"))
        document.Save(output);
}
```

Load methods: `XmpMetadata.FromByteArray(byte[])`, `XmpMetadata.FromStream(Stream)`, `XmpMetadata.FromString(string)`.

### Predefined XMP Schemas

| Namespace | Prefix | Class |
|-----------|--------|-------|
| Basic XMP | `xmp` | `XmpBasicSchema` |
| Adobe PDF | `pdf` | `XmpPdfSchema` |
| PDF/A | `pdfaid` | `XmpPdfASchema` |
| PDF/UA | `pdfua` | `XmpPdfUASchema` |
| Dublin Core | `dc` | `XmpDublinCoreSchema` |
| Rights Management | `xmpRights` | `XmpRightsManagementSchema` |

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream documentInput = File.OpenRead("input.pdf"))
using (PdfDocument document = new PdfDocument(documentInput)) {
    XmpMetadata metadata = new XmpMetadata();
    XmpRightsManagementSchema rights = metadata.XmpRightsManagementSchema;
    rights.Marked = true;
    rights.Owner.Add(new XmpString("DevExpress"));
    rights.WebStatement = new XmpString("https://www.devexpress.com/support/eulas/");
    rights.UsageTerms.Add("EN-US", "Copyright (C) 2026 DevExpress. All Rights Reserved.");
    document.Metadata.Xmp = metadata;
    using (FileStream output = File.Create("output.pdf"))
        document.Save(output);
}
```

### Custom XMP Schemas

```csharp
XmpMetadata metadata = new XmpMetadata();
XmpCustomSchema customSchema = metadata.CustomSchema;
metadata.RegisterNamespace("http://www.example.com/custom/1.0/", "dx");
customSchema["Team"] = "Office";
customSchema["Project"] = "PDF API";
document.Metadata.Xmp = metadata;
```

### Manage Metadata Nodes (Raw Access)

Use `DocumentMetadata.Xmp.RawData` (`XmpRawAccess`) to get/set/remove individual properties via `"prefix:name"` or `"URI:name"` identifiers:

```csharp
// Read properties
string identifier = document.Metadata.Xmp.RawData.GetString("xmp:Identifier");

// Write properties
document.Metadata.Xmp.RawData.SetString("xmp:Label", "Final");
document.Metadata.Xmp.RawData.SetString("xmp:CreatorTool", "MyApp");

// Remove properties
document.Metadata.Xmp.RawData.Remove("xmp:Label");
```

## Synchronize Basic and XMP Metadata

Three sync modes: `InfoToXmp`, `XmpToInfo`, `Auto`.

**On load** — pass `LoadOptions` to the `PdfDocument` constructor:

```csharp
using (FileStream documentInput = File.OpenRead("input.pdf"))
using (PdfDocument document = new PdfDocument(documentInput,
    new LoadOptions { MetadataSyncMode = MetadataSyncMode.XmpToInfo })) {
    // metadata is synchronized on open
}
```

**On save** — pass `SaveOptions` to `PdfDocument.Save`:

```csharp
SaveOptions saveOptions = new SaveOptions { MetadataSyncMode = MetadataSyncMode.InfoToXmp };
using (FileStream output = File.Create("output.pdf"))
    document.Save(output, saveOptions);
```

**On demand** — call `DocumentMetadata.Synchronize`:

```csharp
document.AppendDocument(File.OpenRead("part2.pdf"));
document.Metadata.Synchronize(MetadataSyncMode.InfoToXmp);
```

### Migration Note

| Legacy (`DevExpress.Pdf`) | New (`DevExpress.Docs.Pdf`) |
|--------------------------|----------------------------|
| `PdfMetadata` | `DocumentMetadata` — access via `PdfDocument.Metadata` |
| `PdfMetadata.Title` / `.Author` etc | `DocumentMetadata.DocumentInfo.Title` / `.Author` etc |
| `DevExpress.Pdf.Xmp.XmpMetadata` | `DevExpress.Docs.Pdf.XmpMetadata` — access via `DocumentMetadata.Xmp` |
| `DevExpress.Pdf.Xmp.XmpSimpleNode` | `XmpValue` |
| `DevExpress.Pdf.Xmp.XmpArray` | `XmpBoolArray` / `XmpDateArray` / `XmpStringArray` |

## File Attachments

Embed files inside a PDF using the `Attachment` class:

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream documentInput = File.OpenRead("input.pdf"))
using (PdfDocument document = new PdfDocument(documentInput)) {

    // Create an attachment from a file
    byte[] excelData = File.ReadAllBytes("data.xlsx");
    var attachment = new Attachment("data.xlsx", excelData);
    attachment.Description = "Source spreadsheet";
    attachment.MimeType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
    attachment.Relationship = AssociatedFileRelationship.Supplement;

    document.Attachments.Add(attachment);

    using (FileStream output = File.Create("output.pdf"))
        document.Save(output);
}
```

```vb
Imports DevExpress.Docs.Pdf
Imports System.IO

Using documentInput As FileStream = File.OpenRead("input.pdf"), document As New PdfDocument(documentInput)
    Dim excelData As Byte() = File.ReadAllBytes("data.xlsx")
    Dim attachment As New Attachment("data.xlsx", excelData)
    attachment.Description = "Source spreadsheet"
    attachment.MimeType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    attachment.Relationship = AssociatedFileRelationship.Supplement

    document.Attachments.Add(attachment)
    Using output As FileStream = File.Create("output.pdf")
        document.Save(output)
    End Using
End Using
```

### Attachment Properties

| Property | Type | Description |
|----------|------|-------------|
| `Data` | `byte[]` | Attachment file bytes |
| `FileName` | `string` | File name shown in PDF viewer |
| `Description` | `string` | Human-readable description |
| `MimeType` | `string` | MIME type (e.g., `"application/pdf"`) |
| `CreationDate` | `DateTimeOffset?` | When the file was created |
| `ModificationDate` | `DateTimeOffset?` | When the file was last modified |
| `Relationship` | `AssociatedFileRelationship` | File association type (`Supplement`, `Source`, `Data`, `Alternative`, `Unspecified`) |

## ZUGFeRD / Factur-X Electronic Invoicing

Attach a structured invoice XML to create a hybrid PDF/A-3 invoice (ZUGFeRD/Factur-X):

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream input = File.OpenRead("invoice.pdf"))
using (PdfDocument document = new PdfDocument(input)) {
    // Attach ZUGFeRD XML — simplest overload (auto-detects version/conformance)
    byte[] invoiceXml = File.ReadAllBytes("invoice.xml");
    document.AttachZugferdInvoice(invoiceXml);

    using (FileStream output = File.Create("zugferd_invoice.pdf"))
        document.Save(output);
}
```

**Overloads:**
- `AttachZugferdInvoice(byte[] invoiceData)` — attach from byte array (auto-detect)
- `AttachZugferdInvoice(Stream invoiceStream)` — attach from stream (auto-detect)
- `AttachZugferdInvoice(Stream, ZugferdVersion, ZugferdConformanceLevel)` — explicit version/conformance

> **Note:** `AttachZugferdInvoice` does not convert the document to PDF/A-3b. Ensure the source document is PDF/A-3b compliant before attaching the invoice.

## Key API

| Member | Description |
|--------|-------------|
| `PdfDocument.Metadata` | `DocumentMetadata` — PDF metadata container |
| `DocumentMetadata.DocumentInfo` | `DocumentInfo` — standard PDF doc properties (Title, Author, Subject, Keywords) |
| `DocumentMetadata.Xmp` | `XmpMetadata` — XMP metadata object |
| `DocumentMetadata.Synchronize(MetadataSyncMode)` | Synchronize between DocumentInfo and XMP (`InfoToXmp`, `XmpToInfo`, `Auto`) |
| `XmpMetadata.FromStream(Stream)` / `FromByteArray(byte[])` / `FromString(string)` | Load XMP from external source |
| `XmpMetadata.RawData` | `XmpRawAccess` — get/set/remove properties via `"prefix:name"` |
| `XmpRawAccess.GetString(string)` | Read a property value |
| `XmpRawAccess.SetString(string, string)` | Write a property value |
| `XmpRawAccess.Remove(string)` | Delete a property |
| `XmpRightsManagementSchema` / `XmpDublinCoreSchema` / `XmpBasicSchema` | Predefined XMP schema objects |
| `XmpCustomSchema` | Custom namespace schema; use `RegisterNamespace` first |
| `LoadOptions.MetadataSyncMode` / `SaveOptions.MetadataSyncMode` | Auto-sync on load or save |
| `PdfDocument.Attachments` | `AttachmentCollection` — add/remove file attachments |
| `Attachment(string fileName, byte[] data)` | Constructor |
| `Attachment.Description` | Human-readable description |
| `Attachment.Data` | File content as byte array |
| `Attachment.FileName` | Attachment file name |
| `Attachment.MimeType` | MIME type string |
| `Attachment.Relationship` | `AssociatedFileRelationship` enum |
| `PdfDocument.AttachZugferdInvoice(byte[])` | Attach a ZUGFeRD/Factur-X XML invoice |
