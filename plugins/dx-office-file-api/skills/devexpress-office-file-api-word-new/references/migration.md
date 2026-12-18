# Migrate from the Legacy Word Processing Document API

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Port code from `RichEditDocumentServer` / `DevExpress.XtraRichEdit.API.Native` (`DevExpress.Document.Processor` package) to the new `DevExpress.Docs.Word.WordDocument`
- Recognize legacy members that do not exist in the new API (and stop writing them)
- Decide whether a feature can be migrated at all

## Concept

The two APIs share concepts (document, paragraphs, tables, sections, fields) but not code. The new API:

- loads through the `WordDocument` constructor and saves through `Save` with streams or byte arrays;
- exposes the document as objects: `Body` contains `Paragraph` and `Table` blocks, and a paragraph contains `TextFragment`, `Field`, `Hyperlink`, break, and shape elements;
- formats an element through its own properties (`TextFragment.CharacterProperties`, `Paragraph.Properties`, `Table.Properties`) instead of `BeginUpdateCharacters(range)` / `EndUpdateCharacters`;
- adds objects by constructing them first (`new Table(3, 4)`, `new Field("PAGE")`, `new Header()`) and adding them to a collection;
- has no `BeginUpdate` / `EndUpdate`, no `Document` property, and no `DocumentUnit`: sizes are in document units (1/300 inch), font sizes in points.

Do not mix the two APIs in one file. The type names collide (`Paragraph`, `Table`, `Section`, `Field`, `Hyperlink`, `Bookmark`, `Comment`, `DocumentFormat`, `DocumentRange`, `DocumentPosition`, and more); use namespace aliases if a file must reference both.

## Member Map

| Task | Legacy (`RichEditDocumentServer`) | New (`WordDocument`) |
|---|---|---|
| Package | `DevExpress.Document.Processor` | `DevExpress.Docs.Word` |
| Create | `new RichEditDocumentServer()`, then `server.Document` | `new WordDocument()`; content is in `document.Body` |
| Load | `server.LoadDocument("in.docx", DocumentFormat.OpenXml)` | `new WordDocument(stream, DocumentFormat.Docx)` or `new WordDocument(bytes)` |
| Save | `server.SaveDocument("out.docx", DocumentFormat.OpenXml)` | `document.Save(stream, DocumentFormat.Docx)` (`DocumentFormat.OpenXml` does not exist) |
| Export to PDF | `server.ExportToPdf(stream, options)` | `document.ExportToPdf(stream, new PdfExportOptions { ... })` (`DevExpress.Docs.Word.Export`) |
| Export to HTML | `server.SaveDocument(stream, DocumentFormat.Html)` | `document.Save(stream, DocumentFormat.Html)`; options in `SaveOptions.HtmlOptions` |
| Batch updates | `BeginUpdate()` / `EndUpdate()` | Not needed; there is no such method |
| Append text | `doc.AppendText("...")` | `document.Body.AddText("...")` |
| Append a paragraph | `doc.Paragraphs.Append()` + `doc.InsertText(...)` | `document.Body.AddParagraph("...")` |
| Insert text at a position | `doc.InsertText(position, "...")` | `document.Body.InsertText(position, "...")` (`DocumentPosition` or a character index) |
| Enumerate paragraphs | `doc.Paragraphs` | `document.Body.OfType<Paragraph>()` (top level only; paragraphs in table cells are in `TableCell.Content`) |
| Bold text | `cp = doc.BeginUpdateCharacters(range); cp.Bold = true; doc.EndUpdateCharacters(cp);` | `paragraph.AddText("...").CharacterProperties.Bold = true` |
| Paragraph alignment | `BeginUpdateParagraphs(range)` ... `Alignment = ParagraphAlignment.Center` | `paragraph.Properties.Alignment = ParagraphAlignment.Center` |
| Paragraph style | `doc.ParagraphStyles.CreateNew()` + `Add(style)` | `document.ParagraphStyles.Add("Name")` or `Add(BuiltInParagraphStyle.Heading1)` |
| Measurement units | `doc.Unit = DocumentUnit.Inch` | No unit setting: document units (1/300 inch); font size in points |
| Find | `doc.FindAll("text", SearchOptions.None)` | `document.Body.FindText("text", options)` returns a list of `DocumentRange` |
| Replace | `doc.ReplaceAll("old", "new", SearchOptions.None)` | `document.Body.ReplaceText("old", "new")` (case-insensitive, matches part of words by default; headers and footers have their own `ReplaceText`) |
| Get text | `doc.GetText(doc.Range)` | `document.Body.GetText()` |
| Create a table | `doc.Tables.Create(position, 3, 4)` | `Table table = new Table(3, 4); document.Body.Add(table);` |
| Table cell | `table[row, column]` / `table.Cell(row, column)` | `table.Rows[row].Cells[column]`; text goes to `cell.Content.Add(new Paragraph("..."))` |
| New section | `doc.AppendSection()` / `doc.InsertSection(position)` | `paragraph.Mark.Type = ParagraphMarkType.SectionBreakNextPage` (the next paragraph starts a section) |
| Header | `section.BeginUpdateHeader()` ... `EndUpdateHeader(header)` | `Header header = new Header(); header.AddParagraph("..."); section.Headers[HeaderFooterType.Odd] = header;` |
| Field | `doc.Fields.Create(position, "PAGE")` | `paragraph.InlineElements.Add(new Field("PAGE"))` |
| Update fields | `doc.Fields.Update()` | `document.UpdateAllFields()` |
| Update a table of contents | `doc.Fields.Update()` on a `TOC` field | `document.UpdateAllFields()` fills the `TOC` with entries and page numbers; see [Fields and Mail Merge](fields-mail-merge.md#table-of-contents-toc) |
| Hyperlink | `doc.Hyperlinks.Create(range)`, `NavigateUri = "..."` | `paragraph.InlineElements.Add(new Hyperlink("text") { Uri = "https://..." })`; to a bookmark: `Anchor = "BookmarkName"` |
| Bookmark | `doc.Bookmarks.Create(range, "Name")` | `document.Bookmarks.Create(range, "Name")` (`range` from `document.Body.GetRange(element)`) |
| Comment | `doc.Comments.Create(range, "Author")` | `Comment c = document.Comments.Create(range, new CommentDefinition { Author = "..." }); c.Content.AddText("...");` |
| Picture | `doc.Images.Append(DocumentImageSource...)` / `doc.Shapes.InsertPicture(...)` | `new PictureShape(DXImage.FromStream(stream))` added to `paragraph.InlineElements` |
| Mail merge | `server.Options.MailMerge.DataSource = data; server.MailMerge(options, target)` | `document.MailMerge(new MailMergeOptions { DataSource = data })` returns the merged `WordDocument` |
| Append another document | `doc.AppendDocumentContent("other.docx", DocumentFormat.OpenXml)` | `document.Body.InsertDocumentContent(position, new DocumentRange(other.Body, 0, other.Body.Length))`; see [Extract and Copy](extract-and-copy.md) |
| Track changes | `doc.TrackChanges.Enabled = true` | `document.TrackChanges = true; document.RevisionAuthor = "...";` |
| Accept revisions | `doc.Revisions.AcceptAll()` | `document.Revisions.AcceptAll()` |
| Protect | `doc.Protect("pwd", DocumentProtectionType.ReadOnly)` | `document.Protect(new DocumentProtectionOptions("pwd", HashAlgorithmType.Sha512) { ProtectionType = DocumentProtectionType.ReadOnly })` |
| Encrypt | `doc.Encryption.Type = ...; doc.Encryption.Password = "..."` | `document.Encrypt(new EncryptionOptions("pwd", EncryptionType.Strong))` (`DevExpress.Docs.Office`), then `Save` |
| Inspect / sanitize | `wordProcessor.Inspect()` / `Sanitize()` | `document.Inspect()` / `document.Sanitize()`; see [Security](security.md) |

## Ported Example

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;

using FileStream input = File.OpenRead("input.docx");
using WordDocument document = new WordDocument(input, DocumentFormat.Docx);

// Replace text in the body. Headers and footers have their own ReplaceText.
int count = document.Body.ReplaceText("Contoso Ltd.", "Northwind Traders");

// Append a heading. In a loaded document the style may already exist: Add throws if it does.
ParagraphStyle heading = document.ParagraphStyles["Heading 1"]
    ?? document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1);
Paragraph notesHeading = document.Body.AddParagraph("Notes");
notesHeading.StyleName = heading.Name;

Paragraph notes = document.Body.AddParagraph("Reviewed by ");
notes.AddText("Finance").CharacterProperties.Bold = true;

// Bookmark and comment on the new paragraph.
DocumentRange range = document.Body.GetRange(notes);
document.Bookmarks.Create(range, "Notes");
// Fill the comment text through Comment.Content, or pass a filled CommentContent in CommentDefinition.Content.
Comment comment = document.Comments.Create(range, new CommentDefinition { Author = "Reviewer" });
comment.Content.AddText("Check the figures.");

// Footer with the page number.
Footer footer = new Footer();
footer.AddParagraph("Page ").InlineElements.Add(new Field("PAGE"));
document.Sections[0].Footers[HeaderFooterType.Odd] = footer;

document.UpdateAllFields();
document.Encrypt(new EncryptionOptions("pwd", EncryptionType.Strong));

using (FileStream output = File.Create("output.docx"))
    document.Save(output, DocumentFormat.Docx);

// PDF export includes comments by default.
using (FileStream pdf = File.Create("output.pdf"))
    document.ExportToPdf(pdf, new PdfExportOptions { ExportComments = false });

Console.WriteLine($"Replaced: {count}, comments: {document.Comments.Count()}");
```

## Not Available in the New API

These legacy features have no public API in `DevExpress.Docs.Word`. Do not write legacy member names against `WordDocument`; they will not compile.

| Legacy feature | Legacy member or approach |
|---|---|
| Footnotes and endnotes | `doc.Footnotes`, `doc.Endnotes` (existing notes load and save, but appear only as `UnsupportedInline` elements) |
| Watermarks | `doc.WatermarkManager` (workaround: a rotated shape behind text in each header; see [Shapes, Pictures, and Charts](shapes-pictures-charts.md)) |
| Content controls and form fields | `doc.ContentControls`, check box form fields |
| Document comparison | `RichEditDocumentServerExtensions.Compare(original, revised)` |
| Page count and layout | `server.DocumentLayout`, `GetPageCount()` |
| Export to images, printing | `server.ExportToImages(...)`, `server.Print()` |
| Custom XML parts | `doc.CustomXmlParts` |
| Document variables collection | `doc.Variables` (use `DOCVARIABLE` fields with a `DocumentVariableProvider` instead; see [Fields and Mail Merge](fields-mail-merge.md)) |
| Page background color | `doc.SetPageBackground(...)` |

`Inspect` and `Sanitize` can still detect or remove some of these items (custom XML parts, macros, comments, tracked changes, hidden text). See [Security](security.md).

What to do when a task needs one of these features:

1. If the project already uses the legacy API, keep the legacy API for this task (use the `devexpress-office-file-api-word-processing` skill).
2. Otherwise, tell the developer the new API does not support the feature yet. Do not add the legacy package or mix both APIs without the developer's explicit agreement.
3. Offer the workaround when one exists (watermark shape, `PAGE` / `NUMPAGES` fields instead of a page count).

## Gotchas

- **`DocumentFormat.OpenXml` does not exist.** Use `DocumentFormat.Docx` (also `Docm`, `Dotx`, `Doc`, `Rtf`, `Odt`, `Html`, `Mht`, `PlainText`, `WordML`, `FlatOpc`, `ePub`).
- **No file-path overloads.** Constructors and `Save` take a `Stream` or `byte[]`. On load the format is detected from the content; a stated format is not checked, so pass the right one or none. `Save(stream)` without a format picks it from a `FileStream` extension and writes DOCX otherwise (see [Documents](documents.md)).
- **Styles are not created on demand.** Setting `StyleName = "Heading 1"` in a new document does nothing useful until the style exists. Add it with `ParagraphStyles.Add(BuiltInParagraphStyle.Heading1)`; in a loaded document check `ParagraphStyles["Heading 1"]` first, because `Add` throws for an existing name.
- **`Body` is not a range.** Paragraphs inside table cells, headers, footers, comments, and text boxes are separate `DocumentFragment` / `BlockCollection` objects. Text APIs on `Body` (`ReplaceText`, `GetText`, `FindText`) do not reach headers and footers.
- **Elements are not copied on add.** Adding a `Block` or `Inline` that already belongs to another document shares it (edits show in both); adding it twice to one fragment throws. Add `element.Clone()` or use `InsertDocumentContent` (see [Extract and Copy](extract-and-copy.md)).
