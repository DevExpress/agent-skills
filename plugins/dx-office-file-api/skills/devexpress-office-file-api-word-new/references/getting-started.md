# Getting Started with the New Word Processing Document API (.NET)

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the new Word Processing Document API to a .NET project
- Create a first document: a styled title, formatted text, a table, DOCX and PDF output
- Load a document and read its content
- Run on Linux, macOS, Docker, or in the cloud

For .NET Framework projects, see [getting-started-dotnet-fw.md](getting-started-dotnet-fw.md).

## System Requirements

- .NET 10 or later
- Windows, Linux, or macOS
- A DevExpress license that includes the Office File API

## Installation

```bash
dotnet add package DevExpress.Docs.Word
```

The package pulls in its dependencies (`DevExpress.Docs.Core`, `DevExpress.RichEdit.Core`, `DevExpress.Office.Core`, `DevExpress.Drawing`, and others). All DevExpress packages in a project must have the same version.

Do not confuse it with `DevExpress.Document.Processor`, which contains the legacy `RichEditDocumentServer` API.

### Non-Windows Platforms (Linux, macOS, Docker, Cloud)

The API draws text and images through `DevExpress.Drawing`. The SkiaSharp-based engine is selected automatically on non-Windows platforms; add its package:

```bash
dotnet add package DevExpress.Drawing.Skia
```

On Linux, also install font libraries: `sudo apt-get install -y libc6 libicu-dev libfontconfig1` (Debian/Ubuntu) or `sudo yum install -y glibc-devel libicu fontconfig` (RHEL/Fedora). Install the fonts your documents use; otherwise PDF export lays out text with substitute fonts, and line and page breaks move.

`DevExpress.Drawing.Skia` brings the Linux native assets with it. On macOS, if you get a `DllNotFoundException` for a SkiaSharp or HarfBuzz assembly, add `SkiaSharp.NativeAssets.macOS`.

## Key Namespaces

| Namespace | Contents |
|---|---|
| `DevExpress.Docs.Word` | `WordDocument`, `Paragraph`, `TextFragment`, `Table`, `Section`, `Header`, `Footer`, `Field`, `Hyperlink`, styles, lists, shapes, mail merge, load and save options |
| `DevExpress.Docs.Word.Export` | `PdfExportOptions` |
| `DevExpress.Docs` | `OfficeColor` and other types shared by the new Office APIs |
| `DevExpress.Docs.Office` | Chart model, themes, `EncryptionOptions`, `EncryptionType`, `HashAlgorithmType` |
| `DevExpress.Drawing` | `DXImage` for pictures |

## Document Structure

```
WordDocument
├─ Body (DocumentFragment): Paragraph and Table blocks
│  └─ Paragraph.InlineElements: TextFragment, breaks, Field, Hyperlink, shapes
├─ Sections: page setup, Headers, Footers
├─ ParagraphStyles, CharacterStyles, TableStyles, NumberingLists, Theme
├─ Bookmarks, Comments, Revisions, RangePermissions
└─ DocumentProperties
```

A new `WordDocument` contains one section, no paragraphs, and only the "Normal" paragraph style.

## Create Your First Document

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using WordDocument document = new WordDocument();

// A new document has only the "Normal" paragraph style. Add a custom or built-in style first.
ParagraphStyle titleStyle = document.ParagraphStyles.Add("Report Title");
titleStyle.ParentName = "Normal";
titleStyle.CharacterProperties.FontSize = 20;                    // points
titleStyle.CharacterProperties.Bold = true;
titleStyle.CharacterProperties.ForeColor = new OfficeColor(Color.SteelBlue);
titleStyle.ParagraphProperties.SpacingAfter = 60;                // document units: 1/300 inch

Paragraph title = document.Body.AddParagraph("Quarterly Sales Report");
title.StyleName = titleStyle.Name;

// A paragraph holds text fragments; each fragment has its own character formatting.
Paragraph summary = document.Body.AddParagraph("Total sales grew by ");
TextFragment growth = summary.AddText("14%");
growth.CharacterProperties.Bold = true;
summary.AddText(" in the second quarter.");

// A table. New cells contain no blocks: add a paragraph to each cell.
string[,] data = {
    { "Region", "Q1", "Q2" },
    { "North", "$12,000", "$15,500" },
    { "South", "$9,800", "$10,200" }
};
Table table = new Table(3, 3);
document.Body.Add(table);
for (int r = 0; r < table.Rows.Count; r++)
    for (int c = 0; c < table.Rows[r].Cells.Count; c++)
        table.Rows[r].Cells[c].Content.Add(new Paragraph(data[r, c]));

table.PreferredWidth = TableWidth.Percent(100);
TableBorder border = new TableBorder(BorderLineStyle.Single, 3, new OfficeColor(Color.SteelBlue));
TableBorders borders = table.Properties.Borders;
borders.Left = borders.Top = borders.Right = borders.Bottom = border;
borders.InsideHorizontal = borders.InsideVertical = border;

// Close the document with a paragraph: otherwise one is added on save after the table.
document.Body.AddParagraph("Figures are preliminary.");

// A FileStream: the format comes from the file extension. Pass DocumentFormat to be explicit.
using (FileStream docx = File.Create("SalesReport.docx"))
    document.Save(docx, DocumentFormat.Docx);

using (FileStream pdf = File.Create("SalesReport.pdf"))
    document.ExportToPdf(pdf);
```

## Load an Existing Document

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

// The caller owns the stream: keep it open while the document loads, then dispose it.
using FileStream input = File.OpenRead("SalesReport.docx");
using WordDocument document = new WordDocument(input, DocumentFormat.Docx);

// Body enumerates top-level blocks: paragraphs and tables (table-cell paragraphs are inside the table).
foreach (Block block in document.Body) {
    if (block is Paragraph paragraph)
        Console.WriteLine($"[{paragraph.StyleName}] {paragraph.GetText().TrimEnd()}");   // GetText ends with "\r\n"
    else if (block is Table table)
        Console.WriteLine($"[Table] {table.Rows.Count} rows");
}

// All body text, paragraphs separated by "\r\n" (headers, footers, and comments are not included).
Console.WriteLine(document.Body.GetText());
```

You can also load from a `byte[]`: `new WordDocument(File.ReadAllBytes("in.docx"))`. To open an encrypted file, pass `new LoadOptions { Password = "..." }`. See [Documents](documents.md) for formats and options and [Security](security.md) for untrusted files.

## Gotchas

- **Dispose the document.** `WordDocument` is `IDisposable`; wrap it in `using`.
- **Styles must exist before you use their names.** A new document has only "Normal". Create a style with `ParagraphStyles.Add("Name")` or add a built-in one with `ParagraphStyles.Add(BuiltInParagraphStyle.Heading1)` (named "Heading 1"). In a loaded document, `Add` throws if the style already exists: use `document.ParagraphStyles["Heading 1"] ?? document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1)`. See [Formatting and Styles](formatting-and-styles.md).
- **Units.** Font size is in points. Indents, spacing, margins, and page size are in document units (1/300 inch).
- **Fields are not calculated on insert.** Call `document.UpdateAllFields()` when you need field results in the saved file. `PAGE` and `NUMPAGES` are rendered on PDF export anyway. See [Fields and Mail Merge](fields-mail-merge.md).
- **No `LoadDocument` / `SaveDocument` / `Document`.** Those are legacy `RichEditDocumentServer` members. Use the `WordDocument` constructor, `Save`, and `Body`. See [Migration](migration.md).

## What to Learn Next

- [Text and Paragraphs](text-and-paragraphs.md) - paragraphs, text, breaks, find and replace
- [Formatting and Styles](formatting-and-styles.md) - fonts, paragraph settings, styles, themes
- [Tables](tables.md)
- [Sections, Headers, and Footers](sections-headers-footers.md)
- [Export to PDF](export-pdf.md)
