# Extract Text and Images, Copy and Merge Documents

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Get all text of a document (for search, indexing, AI/LLM input) or of one paragraph, table, cell, section, or range
- Get text from headers, footers, comments, text boxes, and footnotes
- Save all pictures of a document to files
- Copy a part of one document (with formatting, bookmarks, comments) into another
- Copy paragraphs or tables between documents with `Clone()`
- Merge (append) several documents into one, on new pages or in new sections

## Concept

A document has several content containers: `WordDocument.Body`, headers and footers (`Section.Headers`/`Footers`), comment content (`Comment.Content`), and text boxes (`Shape.Content`). Each is a `DocumentFragment` (or `SectionHeaderFooterBase` with the same members) of blocks (`Paragraph`, `Table`). **Body text never includes the other containers**: walk them yourself.

To copy content, either insert a copy of a `DocumentRange` (`InsertDocumentContent`, formatting rules set by `InsertOptions`) or add document elements. **Adding an element does not copy it**: the same object is then shared by both documents. Add `element.Clone()` instead.

## Extract Text

```csharp
using System;
using System.IO;
using System.Linq;
using System.Text;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Paragraph paragraph = document.Body.AddParagraph("Total: ");
paragraph.InlineElements.Add(new Field("= 2 + 3"));
paragraph.InlineElements.Add(new LineBreak());
paragraph.AddText("next line");
var table = new Table(1, 2);
table.Rows[0].Cells[0].Content.Add(new Paragraph("A1"));
table.Rows[0].Cells[1].Content.Add(new Paragraph("B1"));
document.Body.Add(table);
document.UpdateAllFields();

// 1. Body text with field codes: "Total: \u0013= 2 + 3\u00155\vnext line\r\nA1\r\nB1\r\n"
string raw = document.Body.GetText();

// 2. Text of elements: field results only, each paragraph ends with \r\n
Console.WriteLine(paragraph.GetText());                    // Total: 5\vnext line\r\n
Console.WriteLine(table.Rows[0].Cells[1].GetText());       // B1\r\n
Console.WriteLine(document.Body.GetText(document.Body.GetRange(table)));   // A1\r\nB1\r\n
Console.WriteLine(document.Sections[0].GetText());         // same as Body.GetText() for one section

// 3. Plain text export: field results, list numbers, footnotes, \r\n for line breaks
using var stream = new MemoryStream();
document.Save(stream, DocumentFormat.PlainText);           // UTF-8 without a BOM
string plain = Encoding.UTF8.GetString(stream.ToArray());  // "Total: 5\r\nnext line\r\nA1\r\nB1\r\n"

// Clean text per paragraph (good input for search or an LLM)
foreach (Block block in document.Body) {
    if (block is Paragraph p)
        Console.WriteLine(p.GetText().TrimEnd());
    else if (block is Table t)
        foreach (TableRow row in t.Rows)
            Console.WriteLine(string.Join("\t", row.Cells.Select(c => c.GetText().TrimEnd())));
}
```

What each method returns:

| Content | `DocumentFragment.GetText()` / `GetText(range)` / `Section.GetText()` | `Paragraph`/`Table`/`TableRow`/`TableCell`/`Field`/`Hyperlink.GetText()` | `Save(..., DocumentFormat.PlainText)` |
|---|---|---|---|
| Paragraph end | `\r\n`, **except after the last paragraph** when the fragment ends with a paragraph | `\r\n` (also the last one) | `\r\n` |
| Line break | `\v` | `\v` | `\r\n` |
| Fields | `\u0013` + code + `\u0015` + result | Result | Result |
| Hyperlinks | `\u0013HYPERLINK\u0015` + display text | Display text | Display text |
| List numbers and bullets | Included (`1.first`) | Not included | Included |
| Shapes / pictures (inline) | `\b` (U+0008) placeholder | Not included | Not included |
| Footnote reference | Nothing (an `UnsupportedInline` with empty `DisplayText`) | Nothing | `[1]` and the note text after a `----` separator at the end |
| Deleted revisions | Included until accepted | | |
| Headers, footers, comments, text boxes | **Not included** | | Not included |

- `GetText(range)` positions are model positions: a paragraph mark is 1 position but 2 characters in the string. Do not use string indexes as `DocumentPosition`s.
- Field results are only current after `UpdateAllFields()`; a new field has no result yet ([Fields and Mail Merge](fields-mail-merge.md)).
- Accept or reject tracked changes first if you need the final text ([Comments and Revisions](comments-revisions.md)).

## Text of Headers, Footers, Comments, and Text Boxes

```csharp
using System;
using System.Collections.Generic;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Paragraph paragraph = document.Body.AddParagraph("Body text ");
var shape = new Shape(ShapeType.Rectangle) { Width = 300, Height = 100, Content = new ShapeTextBoxContent() };
shape.Content.AddParagraph("Text box text");
paragraph.InlineElements.Add(shape);
var header = new Header();
header.AddParagraph("Header text");
document.Sections[0].Headers[HeaderFooterType.Odd] = header;
var footer = new Footer();
footer.AddParagraph("Page ").InlineElements.Add(new Field("PAGE"));
document.Sections[0].Footers[HeaderFooterType.Odd] = footer;
Comment comment = document.Comments.Create(document.Body.GetRange(paragraph), new CommentDefinition { Author = "Ann" });
comment.Content.AddText("Comment text");

foreach (Section section in document.Sections) {
    foreach (HeaderFooterType type in section.Headers.Types)      // only the types that exist
        Console.WriteLine($"Header {type}: {section.Headers[type].GetText()}");
    foreach (HeaderFooterType type in section.Footers.Types)
        Console.WriteLine($"Footer {type}: {section.Footers[type].GetText()}");   // Page \u0013PAGE\u0015
}
foreach (Comment c in document.Comments) {
    Console.WriteLine($"Comment by {c.Author} on \"{c.GetCommentedText()}\": {c.GetText()}");
    foreach (Reply r in c.Replies)
        Console.WriteLine($"  Reply by {r.Author}: {r.GetText()}");
}
foreach (Shape textBox in FindTextBoxes(document.Body))
    Console.WriteLine($"Text box: {textBox.Content.GetText()}");

// Text boxes in body paragraphs and table cells (groups and canvases: walk ContainerShapeBase.Shapes too)
static IEnumerable<Shape> FindTextBoxes(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph p) {
            foreach (Inline inline in p.InlineElements)
                if (inline is Shape s && s.Content != null)
                    yield return s;
        }
        else if (block is Table t) {
            foreach (TableRow row in t.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Shape s in FindTextBoxes(cell.Content))
                        yield return s;
        }
    }
}
```

- `Section.Headers.Types` lists the header types (`First`, `Odd`, `Even`) the section has; an empty list means the section uses the previous section's headers.
- `Shape.Content` is `null` for a shape without text.
- The API has no footnote or endnote classes: footnote references are `UnsupportedInline` elements, and footnote text is not reachable through the object model. Use plain-text export to get footnote text.

## Extract Images

```csharp
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;
using DevExpress.Drawing;

byte[] png = File.ReadAllBytes("red.png");
PictureShape NewPicture() => new PictureShape(DXImage.FromStream(new MemoryStream(png)));

// Create a sample document with pictures in the body, a table cell, and the page header
using (var sample = new WordDocument()) {
    sample.Body.AddParagraph("Photo: ").InlineElements.Add(NewPicture());
    var table = new Table(1, 1);
    var cellParagraph = new Paragraph("In a cell: ");
    cellParagraph.InlineElements.Add(NewPicture());
    table.Rows[0].Cells[0].Content.Add(cellParagraph);
    sample.Body.Add(table);
    sample.Body.AddParagraph("End");
    var header = new Header();
    header.AddParagraph("Logo: ").InlineElements.Add(NewPicture());
    sample.Sections[0].Headers[HeaderFooterType.Odd] = header;
    using var output = File.Create("Pictures.docx");
    sample.Save(output, DocumentFormat.Docx);
}

using var stream = File.OpenRead("Pictures.docx");
using var document = new WordDocument(stream);
Directory.CreateDirectory("images");

// Walk every part: body, headers, footers, comments, table cells, and text boxes
int index = 0;
foreach (Paragraph paragraph in GetAllParagraphs(document))
    foreach (PictureShape picture in GetPictures(paragraph.InlineElements)) {
        if (picture.Image is OfficeImage image)                    // embedded image
            image.DXImage.Save(Path.Combine("images", $"Image{++index}.png"), DXImageFormat.Png);
        else if (picture.Image is UriOfficeImage linked)           // linked file: only the location
            System.Console.WriteLine($"Linked: {linked.Uri}");
    }
System.Console.WriteLine(index);   // 3: body, table cell, header

// Paragraphs of every part, table cells included
static IEnumerable<Paragraph> GetAllParagraphs(WordDocument document) {
    foreach (IEnumerable<Block> part in GetAllParts(document))
        foreach (Paragraph paragraph in GetParagraphs(part))
            yield return paragraph;
}

static IEnumerable<Paragraph> GetParagraphs(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph)
            yield return paragraph;
        else if (block is Table table)
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Paragraph nested in GetParagraphs(cell.Content))
                        yield return nested;
    }
}

// Every part with its own text: body, headers, footers, comments, replies, and the text boxes in each
static List<IEnumerable<Block>> GetAllParts(WordDocument document) {
    var parts = new List<IEnumerable<Block>> { document.Body };
    foreach (Section section in document.Sections) {
        foreach (Header header in section.Headers)
            if (!parts.Contains(header))      // sections can share one header object
                parts.Add(header);
        foreach (Footer footer in section.Footers)
            if (!parts.Contains(footer))
                parts.Add(footer);
    }
    foreach (Comment comment in document.Comments) {
        parts.Add(comment.Content);
        foreach (Reply reply in comment.Replies)
            parts.Add(reply.Content);
    }
    for (int i = 0; i < parts.Count; i++)     // the list grows: text boxes inside text boxes are found too
        foreach (Shape textBox in GetTextBoxes(parts[i]))
            parts.Add(textBox.Content);
    return parts;
}

// Text boxes in paragraphs and table cells, also inside groups and canvases
static IEnumerable<Shape> GetTextBoxes(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph) {
            foreach (Shape shape in GetTextBoxShapes(paragraph.InlineElements))
                yield return shape;
        }
        else if (block is Table table)
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Shape shape in GetTextBoxes(cell.Content))
                        yield return shape;
    }
}

static IEnumerable<Shape> GetTextBoxShapes(IEnumerable<Inline> elements) {
    foreach (Inline element in elements) {
        if (element is Shape shape && shape.Content != null)
            yield return shape;
        else if (element is ContainerShapeBase container)
            foreach (Shape nested in GetTextBoxShapes(container.Shapes))
                yield return nested;
    }
}

// Also inside groups, canvases, hyperlinks, and field results (an updated DOCVARIABLE field keeps its picture there)
static IEnumerable<PictureShape> GetPictures(IEnumerable<DocumentElement> elements) {
    foreach (DocumentElement element in elements) {
        if (element is PictureShape picture)
            yield return picture;
        else if (element is ContainerShapeBase container)
            foreach (PictureShape child in GetPictures(container.Shapes))
                yield return child;
        else if (element is Hyperlink link)
            foreach (PictureShape child in GetPictures(link.Content))
                yield return child;
        else if (element is Field field)
            foreach (PictureShape child in GetPictures(field.Result))
                yield return child;
    }
}
```

A walk over `document.Body` alone misses logos in headers and footers, and pictures in comments and text boxes. A walk over `Paragraph.InlineElements` alone misses group and canvas members (`ContainerShapeBase.Shapes`) and pictures in field results: after `UpdateAllFields` with a `DOCVARIABLE` provider, the picture is in `Field.Result`, also after a DOCX round trip. `GetPictures` covers both. A picture added to `Hyperlink.Content` is loaded back next to the link, not inside it. See [Every Paragraph of the Document](text-and-paragraphs.md#every-paragraph-of-the-document) and [Shapes, Pictures, and Charts](shapes-pictures-charts.md).

## Copy a Range to Another Document (InsertDocumentContent)

`DocumentFragment.InsertDocumentContent(DocumentPosition | int position, DocumentRange source[, InsertOptions])` inserts a **copy** of the source range and returns the inserted `DocumentRange`. The source can be in another document, the same document, or the same fragment, and is not modified. The copy includes paragraphs, tables, fields, hyperlinks, shapes, and the bookmarks, comments, and range permissions that the range fully covers. It does not include headers, footers, or section settings of the source.

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var source = new WordDocument();
ParagraphStyle accent = source.ParagraphStyles.Add("Accent");
accent.CharacterProperties.Bold = true;
source.Body.AddParagraph("Budget Overview").StyleName = "Accent";
var budget = new Table(2, 2);
budget.Rows[0].Cells[0].Content.Add(new Paragraph("Item"));
budget.Rows[0].Cells[1].Content.Add(new Paragraph("Cost"));
budget.Rows[1].Cells[0].Content.Add(new Paragraph("Servers"));
budget.Rows[1].Cells[1].Content.Add(new Paragraph("12,000"));
source.Body.Add(budget);
source.Bookmarks.Create(source.Body.GetRange(budget), "BudgetTable");

using var target = new WordDocument();
target.Body.AddParagraph("Summary");
Paragraph note = target.Body.AddParagraph("Source: Status Report.");

// Copy the heading and the table before "note"
var range = new DocumentRange(source.Body, 0, source.Body.Length);        // the whole body
DocumentRange inserted = target.Body.InsertDocumentContent(
    target.Body.GetRange(note).Start, range, InsertOptions.KeepSourceFormatting);

Console.WriteLine(target.Body.OfType<Table>().Count());                    // 1
Console.WriteLine(target.Bookmarks.Count);                                 // 1: BudgetTable
Console.WriteLine(string.Join(",", target.ParagraphStyles.Select(s => s.Name)));   // Normal,Accent

using var stream = File.Create("Summary.docx");
target.Save(stream, DocumentFormat.Docx);
```

`InsertOptions`, for a source style `Accent` (bold), a destination style `Accent` (italic), and a destination paragraph with 30 pt direct formatting:

| Value | Styles | Formatting of inserted text |
|---|---|---|
| *(no options argument)* | Same as `MatchDestinationFormatting` | |
| `UseDestinationStyles` | Keeps style names. Same-name style: the destination definition wins (italic). Missing styles are copied. | Keeps direct formatting |
| `KeepSourceFormatting` | Keeps style names; missing styles are copied. Same-name style: the source look is applied as direct formatting (bold, not italic). | Looks like the source |
| `MatchDestinationFormatting` | Style names become `Normal` | Takes the formatting at the insert position (30 pt); per the API reference, tables and shapes keep their formatting |
| `KeepTextOnly` | `Normal` | Text only, formatting of the insert position. Tables become tab-separated paragraphs, fields become result text. |

- Insert **at the start of a paragraph** (`GetRange(paragraph).Start`) to get whole paragraphs. A position inside a paragraph splits it.
- `InsertDocumentContent(target.Body.Length, ...)` throws `ArgumentOutOfRangeException`; `Body.Length - 1` glues paragraphs. To append, use the [merge recipe](#merge-several-documents-into-one).
- Inserted ranges are copies: later changes to the source do not affect the target.

## Copy Elements with Clone()

```csharp
using System;
using System.Linq;
using DevExpress.Docs.Word;

using var source = new WordDocument();
ParagraphStyle fancy = source.ParagraphStyles.Add("Fancy");
fancy.CharacterProperties.Bold = true;
Paragraph title = source.Body.AddParagraph("Styled title");
title.StyleName = "Fancy";
source.Body.AddParagraph("Body text");

using var target = new WordDocument();

// Styles are not copied with elements: copy the style first
target.ParagraphStyles.Add(source.ParagraphStyles["Fancy"].Clone());

foreach (Block block in source.Body)
    target.Body.Add((Block)block.Clone());          // independent copies

((Paragraph)target.Body[0]).AddText(" (copy)");
Console.WriteLine(source.Body[0] is Paragraph p ? p.GetText().TrimEnd() : "");   // Styled title (unchanged)
Console.WriteLine(target.Body.GetText());                                         // Styled title (copy)\r\nBody text
```

- `Clone()` returns `OfficeObject`; cast it (`(Paragraph)paragraph.Clone()`, `(Table)table.Clone()`, `(Block)block.Clone()`). A paragraph copy has copies of its inline elements, formatting, style name, and list settings; a table copy has copies of rows, cells, and content.
- A clone keeps its `StyleName` even if the target has no such style; it then looks like the default style until you add the style (`target.ParagraphStyles.Add(sourceStyle.Clone())`). List items bring their numbering list into `target.NumberingLists`.
- Bookmarks, comments, and range permissions are not elements and are not copied by `Clone()`; use `InsertDocumentContent` for them.

**Shared elements trap.** `target.Body.Add(sourceParagraph)` without `Clone()` does not move or copy the paragraph: both documents contain the same object, and `sourceParagraph.AddText(...)` changes both. The shared paragraph stays usable in the target after the source is disposed. Adding an element twice to the same fragment throws `InvalidOperationException`. Always add `Clone()` copies unless you really want shared content.

## Merge Several Documents into One

There is no `AppendDocument` method. `InsertDocumentContent` must insert at the **start of a paragraph**, and a fragment always ends with a paragraph, so append through an empty anchor paragraph and then delete the extra paragraph mark. The result has no glued or empty paragraphs and keeps the formatting, also after save and reload.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

string[] files = { "Part1.docx", "Part2.docx", "Part3.docx" };
for (int i = 0; i < files.Length; i++) {           // sample input files
    using var part = new WordDocument();
    part.Body.AddParagraph($"Chapter {i + 1}").Properties.Alignment = ParagraphAlignment.Center;
    part.Body.AddParagraph($"Text of chapter {i + 1}.");
    using var output = File.Create(files[i]);
    part.Save(output, DocumentFormat.Docx);
}

using var merged = new WordDocument();             // a new document has no blocks
foreach (string file in files) {
    using var part = new WordDocument(File.ReadAllBytes(file));
    int firstBlock = merged.Body.Count;            // index of the first block of this part

    // 1. Insert the whole body of the part before an empty anchor paragraph
    Paragraph anchor = merged.Body.AddParagraph();
    merged.Body.InsertDocumentContent(
        merged.Body.GetRange(anchor).Start,
        new DocumentRange(part.Body, 0, part.Body.Length),
        InsertOptions.KeepSourceFormatting);

    // 2. Delete the mark of the last inserted paragraph: it joins the empty anchor.
    //    If the part ends with a table, keep the anchor as the paragraph after the table.
    if (merged.Body[merged.Body.Count - 2] is Paragraph)
        merged.Body.Delete(merged.Body.Length - 2, 1);

    // 3. Start each part except the first on a new page
    if (firstBlock > 0 && merged.Body[firstBlock] is Paragraph first)
        first.Properties.PageBreakBefore = true;
}
Console.WriteLine(merged.Body.Count);        // 6
Console.WriteLine(merged.Body.GetText());    // Chapter 1, Text of chapter 1., Chapter 2, ... (no empty paragraphs)

using var stream = File.Create("Merged.docx");
merged.Save(stream, DocumentFormat.Docx);
```

Variants and traps:
- **New section per part** (own page setup, page numbering, headers): instead of step 3, before you insert the next part set the mark of the last paragraph: `((Paragraph)merged.Body[merged.Body.Count - 1]).Mark.Type = ParagraphMarkType.SectionBreakNextPage;` (also `SectionBreakContinuous`, `SectionBreakEvenPage`, `SectionBreakOddPage`, `SectionBreakNextColumn`). Three parts give three sections and three PDF pages. A new section has no headers of its own (`Headers.Types` is empty); see [Sections, Headers, and Footers](sections-headers-footers.md).
- **Source headers, footers, and section settings are not copied** by `InsertDocumentContent`. Set them on the target sections yourself.
- **`Body.Remove(anchor)` does not work for this**: `Body.Count` decreases, but `Body.Length` and `GetText()` keep the paragraph mark, and the saved file still contains an empty paragraph after each part.
- `InsertDocumentContent(merged.Body.Length, ...)` throws `ArgumentOutOfRangeException`. `merged.Body.Length - 1` inserts before the final paragraph mark: the first inserted paragraph is glued to the last target paragraph (`IntroChapter 1`) and an empty paragraph remains at the end.

## Gotchas

- **Body text excludes headers, footers, comments, text boxes, and footnotes.** Walk each container. Plain-text export adds footnotes but still skips the others.
- **`DocumentFragment.GetText()` contains field codes and control characters** (`\u0013`, `\u0015`, `\v`, `\b`). Use `Paragraph.GetText()` per paragraph or plain-text export for clean text.
- **The last paragraph of `Body.GetText()` has no `\r\n`**; element `GetText()` always ends with `\r\n`. `TrimEnd()` before comparing.
- **Adding an element from another document shares it.** Use `Clone()`.
- **Clones do not bring styles.** Copy styles with `Style.Clone()` first, or use `InsertDocumentContent` with `UseDestinationStyles`/`KeepSourceFormatting`.
- **The default `InsertOptions` is `MatchDestinationFormatting`**: source styles are dropped. Pass `KeepSourceFormatting` to keep the source look.
- **`InsertDocumentContent` at `Body.Length` throws; at `Body.Length - 1` it glues paragraphs.** Use the anchor-paragraph recipe, and remove the anchor with `Delete(Body.Length - 2, 1)`, not `Body.Remove(anchor)`.
- **A new `WordDocument` has `Body.Count == 0`** (and `Body.Length == 1`).
- Legacy `Document.AppendDocumentContent`, `InsertDocumentContent(position, range, InsertOptions)` on `RichEditDocumentServer`, and `Document.GetText(range)`: see [Migration](migration.md).
