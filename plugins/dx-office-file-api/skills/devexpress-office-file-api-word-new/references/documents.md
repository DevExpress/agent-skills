# Documents: Create, Load, Save, Convert, and Document Properties

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create a document, or open DOCX, DOC, DOCM, DOTX, DOTM, DOT, RTF, ODT, HTML, MHT, EPUB, TXT, WordML, or Flat OPC files
- Save a document to a stream or a byte array in a specific format; convert between formats
- Export HTML with embedded images, or plain text with a specific encoding
- Open a password-encrypted file
- Handle load and save errors
- Read or write document properties (title, author, custom properties), or keep personal data out of saved files

## Concept

`WordDocument` (namespace `DevExpress.Docs.Word`) is the document. It implements `IDisposable`: always use `using`. A document loads from a `Stream` or a `byte[]` and saves to a `Stream` or returns a `byte[]`; there are no file-path overloads. The document does not close or dispose the streams you pass. A new document contains one section and no paragraphs (`Body.Count == 0`).

`LoadOptions` and `SaveOptions` carry the format, the password (load only), security settings (load only, see [security.md](security.md)), and one options object per format (`DocxOptions`, `HtmlOptions`, `PlainTextOptions`, ...). All per-format option objects are created for you: set their properties directly or assign a new instance.

Legacy `RichEditDocumentServer` members (`LoadDocument`, `SaveDocument`, `Options.Import`/`Options.Export`, document events) do not exist; see [migration.md](migration.md).

## Create, Load, and Save

```csharp
using DevExpress.Docs.Word;
using System.IO;

// Create a document and save it to a file stream
using (WordDocument document = new WordDocument()) {
    document.Body.AddParagraph("Quarterly Report");
    document.Body.AddParagraph("Sales grew by 12% in the third quarter.");
    using (FileStream output = File.Create("report.docx"))
        document.Save(output, DocumentFormat.Docx);
}

// Load from a stream (format detected) and save to byte arrays in other formats
using (FileStream input = File.OpenRead("report.docx"))
using (WordDocument document = new WordDocument(input)) {
    document.Body.AddParagraph("Appendix");
    File.WriteAllBytes("report.rtf", document.Save(DocumentFormat.Rtf));
    File.WriteAllBytes("report.odt", document.Save(DocumentFormat.Odt));
    File.WriteAllBytes("report.txt", document.Save(DocumentFormat.PlainText));
}

// Load from a byte array with an explicit format
byte[] buffer = File.ReadAllBytes("report.rtf");
using (WordDocument document = new WordDocument(buffer, DocumentFormat.Rtf))
using (FileStream output = File.Create("report_from_rtf.docx"))
    document.Save(output, DocumentFormat.Docx);
```

| Load | Save |
|---|---|
| `new WordDocument()` | `Save(Stream)` - format from the `FileStream` file extension, otherwise DOCX |
| `new WordDocument(Stream)` / `new WordDocument(byte[])` - format detected from content | `Save(Stream, DocumentFormat)` |
| `new WordDocument(Stream, DocumentFormat)` / `new WordDocument(byte[], DocumentFormat)` | `Save(Stream, SaveOptions)` |
| `new WordDocument(Stream, LoadOptions)` / `new WordDocument(byte[], LoadOptions)` | `byte[] Save()` (DOCX), `byte[] Save(DocumentFormat)`, `byte[] Save(SaveOptions)` |

## Supported Formats

| `DocumentFormat` | Extensions | Load options | Save options |
|---|---|---|---|
| `Docx`, `Docm`, `Dotx`, `Dotm` | .docx, .docm, .dotx, .dotm | `DocxOptions`, `DocmOptions`, `DotxOptions`, `DotmOptions` | same names |
| `Doc`, `Dot` | .doc, .dot | `DocOptions`, `DotOptions` (`DocLoadOptions`) | `DocOptions`, `DotOptions` (`DocSaveOptions`) |
| `Rtf` | .rtf | - | `RtfOptions` |
| `Odt` | .odt | - | `OdtOptions` |
| `Html` | .htm, .html | `HtmlOptions` | `HtmlOptions` |
| `Mht` | .mht, .mhtml | `MhtOptions` | `MhtOptions` |
| `ePub` | .epub | - | - |
| `PlainText` | .txt | `PlainTextOptions` | `PlainTextOptions` |
| `WordML` | .xml | `WordMLOptions` | `WordMLOptions` |
| `FlatOpc`, `FlatOpcTemplate`, `FlatOpcMacroEnabled`, `FlatOpcMacroEnabledTemplate` | .xml | `FlatOpc...Options` | `FlatOpc...Options` |

`DocumentFormat.Undefined` (the default in `LoadOptions` and `SaveOptions`) means "detect". The API cannot load PDF; it exports PDF with `ExportToPdf` ([export-pdf.md](export-pdf.md)).

Format detection:
- **Load**: every format above, including TXT, HTML, and encrypted DOCX, is detected from content, also from a `byte[]` or `MemoryStream`. An explicit format is not checked against the content: DOCX bytes loaded with `DocumentFormat.PlainText` become a document full of binary characters. Bytes that match no format load as plain text, not as an error.
- **Save**: `Save(Stream)`, `Save()`, and `DocumentFormat.Undefined` pick the format from a `FileStream` file extension (`.xml` gives WordML). Any other extension, a `MemoryStream`, or a `byte[]` gives DOCX. Pass the format explicitly.

## Load Options

```csharp
using DevExpress.Docs.Word;
using System.IO;
using System.Text;

// DOCX: skip malformed XML instead of failing
LoadOptions docxOptions = new LoadOptions() { DocumentFormat = DocumentFormat.Docx };
docxOptions.DocxOptions.IgnoreParseErrors = true;
using (FileStream input = File.OpenRead("report.docx"))
using (WordDocument document = new WordDocument(input, docxOptions)) { }

// Plain text in a legacy code page: turn off detection and set the encoding
File.WriteAllBytes("legacy.txt", Encoding.Latin1.GetBytes("Café\r\nSecond line"));
LoadOptions textOptions = new LoadOptions() {
    DocumentFormat = DocumentFormat.PlainText,
    PlainTextOptions = new PlainTextLoadOptions() { Encoding = Encoding.Latin1, AutoDetectEncoding = false }
};
using (WordDocument document = new WordDocument(File.ReadAllBytes("legacy.txt"), textOptions)) { }   // two paragraphs

// HTML: encoding and base URI for relative links and images
LoadOptions htmlOptions = new LoadOptions() {
    DocumentFormat = DocumentFormat.Html,
    HtmlOptions = new HtmlLoadOptions() { Encoding = Encoding.UTF8, IgnoreMetaCharset = true, SourceUri = "https://example.com/pages/" }
};
using (WordDocument document = new WordDocument(Encoding.UTF8.GetBytes("<p>Hello <b>world</b></p>"), htmlOptions)) { }
```

| Options class | Members |
|---|---|
| `DocxLoadOptions`, `DocmLoadOptions`, `DotxLoadOptions`, `DotmLoadOptions`, `WordMLLoadOptions`, `FlatOpc...LoadOptions` | `IgnoreParseErrors` (`false`) |
| `DocLoadOptions` | `KeepBookmarksForRemovedRanges`, `KeepCommentsForRemovedRanges`, `KeepPermissionsForRemovedRanges` |
| `HtmlLoadOptions` / `MhtLoadOptions` | `Encoding`, `AutoDetectEncoding` (`true`), `IgnoreMetaCharset` (`false`), `IgnoreMediaQueries`, `IgnoreFloatProperty`, `ImageScalingDpi`, `FontScalingDpiValue`, `ReplaceSpaceWithNonBreakingSpaceInsidePre`; HTML only: `SourceUri` |
| `PlainTextLoadOptions` | `Encoding` (`null`), `AutoDetectEncoding` (`true`) |

## Open an Encrypted Document

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

using (WordDocument document = new WordDocument()) {
    document.Body.AddParagraph("Confidential");
    document.Encrypt(new EncryptionOptions("password", EncryptionType.Strong));
    using (FileStream output = File.Create("encrypted.docx"))
        document.Save(output, DocumentFormat.Docx);
}

LoadOptions loadOptions = new LoadOptions() { Password = "password", DocumentFormat = DocumentFormat.Docx };
using (FileStream input = File.OpenRead("encrypted.docx"))
using (WordDocument document = new WordDocument(input, loadOptions)) {
    Console.WriteLine(document.EncryptionType);   // Strong: saving again keeps the password
}

try {
    using (WordDocument document = new WordDocument(File.ReadAllBytes("encrypted.docx"), new LoadOptions() { Password = "wrong" })) { }
}
catch (Exception e) {
    // "Cannot load the document." + InvalidOperationException:
    // "The specified password is incorrect." or "A password is required to open this file."
    Console.WriteLine($"{e.Message} {e.InnerException?.Message}");
}
```

`LoadOptions.Password` is cleared after every load attempt, successful or not. Set it again before you reuse the object. To encrypt, change, or remove a password, see [security.md](security.md).

## Save Options: HTML and Plain Text

```csharp
using DevExpress.Docs.Word;
using System.IO;
using System.Text;

using (FileStream input = File.OpenRead("report.docx"))
using (WordDocument document = new WordDocument(input)) {
    // Self-contained HTML: images as base64 data URIs, CSS inline, <body> fragment only
    SaveOptions htmlOptions = new SaveOptions() { DocumentFormat = DocumentFormat.Html };
    htmlOptions.HtmlOptions.EmbedImages = true;
    htmlOptions.HtmlOptions.CssPropertiesExportType = CssPropertiesExportType.Inline;
    htmlOptions.HtmlOptions.ExportRootTag = ExportRootTag.Body;
    htmlOptions.HtmlOptions.Encoding = new UTF8Encoding(false);   // no BOM
    using (FileStream output = File.Create("report.html"))
        document.Save(output, htmlOptions);

    // UTF-8 text with field codes: {code|result}
    SaveOptions textOptions = new SaveOptions() {
        DocumentFormat = DocumentFormat.PlainText,
        PlainTextOptions = new PlainTextSaveOptions() {
            Encoding = Encoding.UTF8,
            ExportHiddenText = true,        // required for the field code markers
            FieldCodeStartMarker = "{",
            FieldCodeEndMarker = "|",
            FieldResultEndMarker = "}"
        }
    };
    File.WriteAllBytes("report.txt", document.Save(textOptions));
}
```

`HtmlSaveOptions` (also the base of `MhtSaveOptions`): `EmbedImages` (`false`), `CssPropertiesExportType` (`Style`, `Link`, `Inline`), `ExportRootTag` (`Html`, `Body`), `Encoding` (`null`: UTF-8 with BOM), `UseHtml5`, `UriExportType` (`Relative`, `Absolute`), `TargetUri`, `FontUnit` (`Point`, `Pixel`), `ExportImageSize`, `KeepExternalImageSize`, `OverrideImageResolution`, `NumberingListExportFormat`, `ExportListItemStyle`, `IgnoreHangingIndentOnNumberingList`, `IgnoreParagraphOutlineLevel`, `KeepLineSpacing`, `DefaultCharacterPropertiesExportToCss`, `UseFontSubstitution`, `UnderlineTocHyperlinks`, `TabMarker`, footnote/endnote name and number formats, `ExportedDocumentProperties`.

`PlainTextSaveOptions`: `Encoding` (`null`: UTF-8 without a BOM), `ExportBulletsAndNumbers` (`true`), `ExportHiddenText` (`false`), `ExportFinalParagraphMark` (`false`), `ExportListLevelSeparator`, `FieldCodeStartMarker`, `FieldCodeEndMarker`, `FieldResultEndMarker`, footnote/endnote separators and number formats.

Other save options: `OpenXmlSaveOptions` (DOCX, DOCM, DOTX, DOTM, Flat OPC) - `ExportCompatibilitySettings`, `AllowAlternateStyleNames`, `LimitBookmarkNameTo40Chars`, `LimitFontNameTo31Chars`, `LimitStyleNameTo253Chars`, `AlternativeImageFolder`; `RtfSaveOptions` - `ExportTheme`, `ListExportFormat`, `BackColorExportMode`, `DuplicateObjectAsMetafile`, `ExportFinalParagraphMark`, `WrapContentInGroup`; `DocSaveOptions` - `AllowNonLinkedListDefinitions`. Every save options class except plain text has `ExportedDocumentProperties`.

## Document Properties

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.Collections.Generic;
using System.IO;

using (FileStream input = File.OpenRead("report.docx"))
using (WordDocument document = new WordDocument(input)) {
    DocumentProperties properties = document.DocumentProperties;
    properties.Title = "Project Status Report";
    properties.Author = "John Doe";
    properties.Subject = "Quarterly project status";
    properties.Keywords = "status, report";
    properties.Company = "Contoso";
    properties.Application = "Report Service";   // otherwise the API writes its own name and version

    // Custom properties: string, bool, int, double, decimal, DateTime
    properties.CustomProperties.Add("Department", "Sales");
    properties.CustomProperties.Add("Reviewed", true);
    properties.CustomProperties["Due Date"] = new DateTime(2026, 12, 31);   // indexer adds or replaces
    foreach (KeyValuePair<string, DocumentCustomProperty> item in properties.CustomProperties)
        Console.WriteLine($"{item.Key} ({item.Value.Type}) = {item.Value.Value}");

    using (FileStream output = File.Create("report_props.docx"))
        document.Save(output, DocumentFormat.Docx);

    // Write only some properties to the file (removes the author, company, custom properties, ...)
    SaveOptions saveOptions = new SaveOptions() { DocumentFormat = DocumentFormat.Docx };
    saveOptions.DocxOptions.ExportedDocumentProperties =
        DocumentPropertyNames.Title | DocumentPropertyNames.Subject | DocumentPropertyNames.Keywords;
    using (FileStream output = File.Create("report_public.docx"))
        document.Save(output, saveOptions);
}
```

Built-in properties: `Title`, `Subject`, `Author`, `Keywords`, `Description`, `Category`, `ContentStatus`, `Created`, `Modified`, `Printed`, `LastModifiedBy`, `DocumentRevision`, `DocumentVersion`, `Application`, `Version`, `Company`, `Manager`, `Security` (read-only). `CustomProperties` maps `string` to `DocumentCustomProperty` (namespace `DevExpress.Docs.Office`); values convert implicitly; read them with `Value`, `Type` (`DocumentCustomPropertyValueType`), or `ToStringValue()`, `ToIntValue()`, `ToDateTimeValue()`, ...

| Behavior | Detail |
|---|---|
| New document | `Created` = now, `DocumentRevision` = `"1"`, `Application`/`Version` = DevExpress Office File API name and version |
| Each `Save` | Sets `Modified` to now and `LastModifiedBy` to `""`; from the second save of the same instance, increments `DocumentRevision` |
| Validation | `DocumentRevision`/`DocumentVersion` need a non-negative whole number (`ArgumentException`); `Version` needs `X.Y` such as `"16.0"` (`FormatException`) |
| `CustomProperties.Add` with an existing name | `ArgumentException`; use the indexer to replace |
| `ExportedDocumentProperties` | `DocumentPropertyNames` flags; default `All`. `CustomProperties` is all-or-nothing. Applies to that save only |

To show a property in the text, insert a `DOCPROPERTY Title` field and call `UpdateAllFields()` ([fields-mail-merge.md](fields-mail-merge.md)). For PDF metadata, see `MetadataExportMode` in [export-pdf.md](export-pdf.md).

## Load and Save Errors

| Situation | Exception |
|---|---|
| Corrupt file, wrong password, missing password | `Exception` "Cannot load the document."; the reason is in `InnerException` |
| Save fails | `Exception` "Cannot save the document." with `InnerException` |
| `null` stream, buffer, or options | `ArgumentNullException` |
| Undefined enum value such as `(DocumentFormat)99` | `ArgumentOutOfRangeException` |
| A `LoadOptions.SecurityLoadingLimits` limit is exceeded | `SecurityLoadingLimitExceededException` (namespace `DevExpress.Docs`), not wrapped ([security.md](security.md)) |

## Gotchas

- Dispose the `WordDocument` and the streams you pass to it. The document does not close input or output streams, and it does not rewind an output `MemoryStream` (set `Position = 0` before you read it).
- `Save()` and `Save(Stream)` on a non-file stream write DOCX even if you meant another format. Pass `DocumentFormat`.
- HTML without `EmbedImages = true` writes image files to a `_files` folder in the process working directory (not next to the HTML file, also for `Save(DocumentFormat.Html)` to a byte array) and references them as `_files/image0.png`. Set `EmbedImages = true` for a self-contained page, or save as `Mht`.
- Field code markers in plain text appear only with `ExportHiddenText = true`; otherwise the text contains field results only.
- Encryption applies only to DOCX, DOCM, DOTX, DOTM, DOC, and DOT. Saving an encrypted document as RTF, ODT, HTML, TXT, or Flat OPC writes an unencrypted file without a warning.
- To export to PDF, see [export-pdf.md](export-pdf.md). To protect, encrypt, or load untrusted files, see [security.md](security.md).
