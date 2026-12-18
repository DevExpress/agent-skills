# Text, Paragraphs, Ranges, and Find/Replace

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add, insert, read, copy, or remove paragraphs and text
- Insert line, page, or column breaks
- Walk all paragraphs, including paragraphs in table cells
- Work with positions and ranges (`DocumentPosition`, `DocumentRange`)
- Delete text or merge paragraphs
- Find and replace text (plain string or `Regex`), in the body, headers, footers, and text boxes

## Concept

`WordDocument.Body` is a `DocumentFragment`: an ordered collection of blocks (`Paragraph`, `Table`). A `Paragraph` holds `InlineElements`: `TextFragment`, `LineBreak`, `PageBreak`, `ColumnBreak`, `Field`, `Hyperlink`, shapes (`ShapeBase` descendants), and `UnsupportedInline` (content the API keeps but does not model; `DisplayText` gives its text).

```
WordDocument
├── Body (DocumentFragment): Paragraph, Table
│   ├── Paragraph → InlineElements: TextFragment, breaks, Field, Hyperlink, shapes
│   │                              Shape.Content (ShapeTextBoxContent : DocumentFragment)
│   └── Table → Rows → Cells → Content (BlockCollection): Paragraph, Table
├── Sections → Headers / Footers (SectionHeaderFooterBase): Paragraph, Table
└── Comments → Content (DocumentFragment)
```

`Header`, `Footer`, `ShapeTextBoxContent`, and comment content have the same editing members as the body (`AddParagraph`, `AddText`, `InsertText`, `Delete`, `GetText`, `FindText`, `ReplaceText`). Formatting is covered in [formatting-and-styles.md](formatting-and-styles.md), lists in [lists.md](lists.md), tables in [tables.md](tables.md), headers and footers in [sections-headers-footers.md](sections-headers-footers.md).

## Add and Insert Paragraphs, Text, and Breaks

A new `WordDocument` has no paragraphs: `Body.Count` is `0`.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
DocumentFragment body = document.Body;
Console.WriteLine(body.Count); // 0: a new document has no paragraphs

body.AddParagraph("Quarterly Report");
Paragraph summary = body.AddParagraph("Sales grew by ");
TextFragment growth = summary.AddText("12%");
growth.CharacterProperties.Bold = true;
summary.AddText(" in the third quarter.");

summary.InlineElements.Insert(0, new TextFragment("Summary: "));   // at the paragraph start
body.Insert(0, new Paragraph("Confidential"));                      // first block

Paragraph signature = body.AddParagraph("John Smith");
signature.InlineElements.Add(new LineBreak());                      // same paragraph, new line
signature.AddText("Sales Manager");
signature.InlineElements.Add(new PageBreak());                      // next content on a new page
signature.AddText("Appendix");

Console.WriteLine(body.GetText());
Directory.CreateDirectory("output");
using var stream = File.Create(Path.Combine("output", "Report.docx"));
document.Save(stream, DocumentFormat.Docx);
```

| Member | Result |
|---|---|
| `DocumentFragment.AddParagraph()` / `AddParagraph(text)` | Appends a paragraph, returns it |
| `DocumentFragment.AddText(text)` | Appends text to the last paragraph; adds a paragraph if the fragment is empty or ends with a table. Returns the `TextFragment` |
| `DocumentFragment.Add(block)` / `Insert(index, block)` / `IndexOf(block)` | Append / insert a `Paragraph` or `Table` at a block index |
| `DocumentFragment.Insert(position, inline)` | Inserts an inline element at a `DocumentPosition`, splits a text fragment if needed |
| `Paragraph.AddText(text)` / `InlineElements.AddText(text)` | Appends a `TextFragment` to the paragraph |
| `Paragraph.InlineElements.Add/Insert/Remove/RemoveAt`, indexer set | Edit inline elements; assigning `InlineElements[i]` replaces an element |
| `DocumentFragment.InsertText(position, text)` | Inserts text at a position (int or `DocumentPosition`); joins the adjacent text fragment and takes its formatting; returns the inserted `DocumentRange` |
| `InsertText(position, text, insertParagraphs: false)` | `\r`, `\n`, `\r\n` become line breaks instead of new paragraphs (default `true` starts new paragraphs) |
| `LineBreak`, `PageBreak`, `ColumnBreak` | Break inline elements; a column break needs a multi-column section |
| `Paragraph.Mark.Type = ParagraphMarkType.SectionBreakNextPage` | Section break after the paragraph (see [sections-headers-footers.md](sections-headers-footers.md)) |

`\r`, `\n`, and `\r\n` inside `new Paragraph(text)`, `AddParagraph(text)`, `AddText(text)`, or `TextFragment.Text` become line breaks (`\v`), not new paragraphs. Use `InsertText` (default) or several `AddParagraph` calls for real paragraphs. Tabs (`\t`) stay as text.

## Read Paragraphs and Text

`document.Body` contains only top-level blocks. Paragraphs inside table cells are in `TableCell.Content`, not in the body, so recurse to visit all of them:

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph("Intro");
var table = new Table(1, 2);
table.Rows[0].Cells[0].Content.Add(new Paragraph("In a cell"));
document.Body.Add(table);
document.Body.AddParagraph("End");

Console.WriteLine(document.Body.OfType<Paragraph>().Count());      // 2: cell paragraphs are not body blocks
foreach (Paragraph paragraph in GetParagraphs(document.Body))
    Console.WriteLine(paragraph.GetText().TrimEnd());               // Intro, In a cell, End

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
```

### Every Paragraph of the Document

`document.Body` does not contain headers, footers, comments, replies, or text boxes. To process "every picture", "every field", or "every placeholder", walk all parts. `GetAllParts` returns each part once: sections can share one `Header`/`Footer` object (a loaded section without its own header returns the previous section's object), and processing a shared header twice replaces text twice when the new text contains the old one.

```csharp
using System;
using System.Collections.Generic;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph("Body text");
var box = new Shape(ShapeType.Rectangle) { Content = new ShapeTextBoxContent() };
box.Content.AddParagraph("Text box text");
document.Body.AddParagraph().InlineElements.Add(box);
var header = new Header();
header.AddParagraph("Header text");
document.Sections[0].Headers[HeaderFooterType.Odd] = header;

foreach (Paragraph paragraph in GetAllParagraphs(document))
    Console.WriteLine(paragraph.GetText().TrimEnd());   // Body text, (empty: the text box anchor), Header text, Text box text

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
```

`Header` and `Footer` (`SectionHeaderFooterBase`) are not `DocumentFragment` objects, so the parts are typed as `IEnumerable<Block>`; both kinds have `FindText`, `ReplaceText`, and `GetText`. Use these helpers for every whole-document walk: pictures ([extract-and-copy.md](extract-and-copy.md#extract-images)), fields and merge fields in a template ([fields-mail-merge.md](fields-mail-merge.md#inspect-a-template-before-filling-it)), hyperlinks, and text replacement ([Replace in the Whole Document](#replace-in-the-whole-document)).

| Member | Returns |
|---|---|
| `DocumentFragment.GetText()` | Fragment text: paragraphs joined with `\r\n` (no trailing `\r\n`), table cell text included, list numbers included, text box (shape) text **not** included |
| `DocumentFragment.GetText(range)` | Text of a range; includes the list number or bullet of list items (with no separator character) |
| `Paragraph.GetText()` | Paragraph text that ends with `\r\n`; does not include the list number |
| `Table.GetText()`, `TableRow.GetText()`, `TableCell.GetText()`, `Section.GetText()` | Element text |
| `TextFragment.Text` | Get or set fragment text; an empty fragment stays in the paragraph but is not saved |

Special characters in returned text: paragraph mark `\r\n`, `LineBreak` `\v`, `PageBreak` `\f`, `ColumnBreak` `\u000e`, tab `\t`. A paragraph mark is one position in a range but two characters in the string: never use string indexes as document positions.

## Positions and Ranges

A `DocumentPosition` is an offset in one fragment (body, header, footer, text box). A `DocumentRange` is a start position plus a length (`Length` must be non-negative). `End` is exclusive. Ranges and positions returned by the API move when content is inserted before them; call `Freeze()` to keep fixed offsets.

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
DocumentFragment body = document.Body;
Paragraph first = body.AddParagraph("Payment is due after delivery.");
Paragraph second = body.AddParagraph("Late fees apply.");

DocumentRange firstRange = body.GetRange(first);          // includes the paragraph mark
DocumentRange secondRange = body.GetRange(second);
Console.WriteLine($"{firstRange.Start}..{firstRange.End}, length {firstRange.Length}"); // 0..31, length 31
Console.WriteLine(firstRange.End == secondRange.Start);   // True: End is exclusive
Console.WriteLine(firstRange.Contains(new DocumentPosition(body, 3))); // True

var range = new DocumentRange(body, 0, 7);                // "Payment"
var frozen = new DocumentRange(body, 0, 7);
frozen.Freeze();
body.InsertText(range.Start, "Note: ");
Console.WriteLine(body.GetText(range));                   // Payment (the range moved)
Console.WriteLine(body.GetText(frozen));                  // Note: P (offsets kept)

body.InsertText(0, "Terms\r\n");                          // \r\n starts a new paragraph
body.InsertText(secondRange.Start, "A\r\nB", insertParagraphs: false); // \r\n becomes a line break
Console.WriteLine(body.Count);                            // 3
```

- `GetRange(element)` works for a paragraph, table, text fragment, field, hyperlink, and other elements of that fragment.
- `DocumentPosition` supports `==`, `<`, `>`, `CompareTo`, and `ToInt()` (the offset in its fragment). Compare positions of the same fragment only: `<`, `>`, and `CompareTo` throw `InvalidOperationException` for positions in different fragments, and `==` returns `false`.
- `Contains(position)` is `true` for `Start <= position < End`.
- `NormalizedStart`/`NormalizedEnd`: the range start and end in document order.
- Body `Length` includes the final paragraph mark; the last valid insert position is `body.Length - 1` (`InsertText(body.Length, ...)` throws `ArgumentOutOfRangeException`).

## Delete Text and Remove Paragraphs

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
DocumentFragment body = document.Body;
body.AddParagraph("DRAFT: Quarterly Report");
Paragraph note = body.AddParagraph("Internal use only.");
Paragraph paragraph = body.AddParagraph("Sales grew by ");
TextFragment estimate = paragraph.AddText("approximately ");
paragraph.AddText("12%.");

body.Delete(0, 7);                            // "DRAFT: "
body.Delete(body.GetRange(note));             // whole paragraph with its mark
paragraph.InlineElements.Remove(estimate);    // one inline element
Console.WriteLine(body.GetText());            // Quarterly Report\r\nSales grew by 12%.

for (int i = body.Count - 1; i >= 0; i--)     // remove blocks backward
    if (body[i] is Paragraph p && p.InlineElements.Count == 0)
        body.RemoveAt(i);
```

- `Delete(range)` / `Delete(start, length)` trims partly covered text fragments, removes covered inline elements, and removes a paragraph only if its mark is covered.
- Deleting a paragraph mark between two paragraphs merges them; the merged paragraph keeps the first paragraph's settings (alignment, style, list).
- A field or hyperlink is removed when the range covers its boundary.
- The final paragraph mark stays: `Delete(0, body.Length)` leaves one empty paragraph.
- `Remove(block)`, `RemoveAt(index)`, `Clear()` remove whole blocks. With `document.TrackChanges = true`, `Delete` creates deleted revisions (see [comments-revisions.md](comments-revisions.md)).

## Find and Replace

`FindText` returns `IList<DocumentRange>`; `ReplaceText` returns the number of replacements. `TextSearchOptions` is in `DevExpress.Docs.Office`.

**Defaults: case-insensitive, and matches inside words** (`report` finds `Report` and the start of `Reporting`). Set `MatchCase` and `WholeWordOnly` to change that.

```csharp
using System;
using System.Text.RegularExpressions;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
DocumentFragment body = document.Body;
body.AddParagraph("The Report is ready. Reporting continues.");
body.AddParagraph("Contract signed: 2026-03-15");

Console.WriteLine(body.FindText("report").Count);                 // 2: "Report" and "Report" in "Reporting"
var exact = new TextSearchOptions { MatchCase = true, WholeWordOnly = true };
Console.WriteLine(body.FindText("Report", exact).Count);          // 1
foreach (DocumentRange found in body.FindText(new Regex(@"\b\d{4}-\d{2}-\d{2}\b")))
    Console.WriteLine(body.GetText(found));                       // 2026-03-15

int count = body.ReplaceText("report", "summary", exact);         // 0: "report" is not in lowercase
count = body.ReplaceText("Report", "Summary", exact);             // 1
count += body.ReplaceText(new Regex(@"(\d{4})-(\d{2})-(\d{2})"), "$3.$2.$1");
Console.WriteLine($"{count}: {body.GetText()}");

DocumentRange secondParagraph = body.GetRange((Paragraph)body[1]);
body.ReplaceText("signed", "approved", new TextSearchOptions(), secondParagraph); // search in a range only
body.ReplaceText(body.FindText("ready")[0], "final");             // replace one found range
Console.WriteLine(body.GetText());
```

| Overload | Notes |
|---|---|
| `FindText(string[, TextSearchOptions[, DocumentRange]])` | Matches can span fragments, paragraphs (`\r\n` in the search string), fields; can overlap (`aa` in `aaa` = 2) |
| `FindText(Regex[, DocumentRange])` | Case follows `RegexOptions` (`IgnoreCase`), not `TextSearchOptions` |
| `ReplaceText(string, string[, TextSearchOptions[, DocumentRange]])` | Inserted text is not searched again; empty `replaceWith` deletes matches |
| `ReplaceText(Regex, string[, DocumentRange])` | Supports `$1`, `${name}` substitutions |
| `ReplaceText(DocumentRange, string)` | Replaces one range (from `FindText` or `GetRange`) |

- The new text takes the formatting of the last replaced character. `\r\n` in the new text starts new paragraphs.
- Hidden text and tracked deletions are skipped. For a field, the displayed result is searched, not the code; a new field that was never updated shows its code (see [fields-mail-merge.md](fields-mail-merge.md)).
- To format found text, there is no "format range" member: delete the range and insert a formatted `TextFragment` at `range.Start` with `body.Insert(range.Start, fragment)`.

### Replace in the Whole Document

`document.Body.ReplaceText` covers body paragraphs and **table cells**, but **not** headers, footers, comments, replies, or text boxes (`Shape.Content`). Each of those parts has its own `ReplaceText`. Call it once per part from `GetAllParts`:

```csharp
using System;
using System.Collections.Generic;
using System.Drawing;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph("ACME Corp report");
var table = new Table(1, 1);
table.Rows[0].Cells[0].Content.Add(new Paragraph("ACME Corp in a cell"));
document.Body.Add(table);
var box = new Shape(ShapeType.Rectangle) { Content = new ShapeTextBoxContent() };
box.Content.AddParagraph("ACME Corp in a text box");
var group = new GroupShape();
group.Shapes.Add(box, new RectangleF(0, 0, 600, 300));
group.Shapes.Add(new Shape(ShapeType.Oval), new RectangleF(700, 0, 300, 300));
Paragraph anchor = document.Body.AddParagraph();
anchor.InlineElements.Add(group);
var header = new Header();
header.AddParagraph("ACME Corp header");
document.Sections[0].Headers[HeaderFooterType.Odd] = header;
Comment comment = document.Comments.Create(document.Body.GetRange(anchor), new CommentDefinition { Author = "Ann" });
comment.Content.AddText("Check the ACME Corp logo");
comment.CreateReply(new CommentDefinition { Author = "Bob" }).Content.AddText("ACME Corp approved it");

var options = new TextSearchOptions { MatchCase = true };
int total = 0;
foreach (IEnumerable<Block> part in GetAllParts(document))
    total += ReplaceText(part, "ACME Corp", "Contoso Ltd", options);
Console.WriteLine(total);   // 6: body, table cell, text box in a group, header, comment, reply

// Headers and footers are not DocumentFragment objects, but have the same ReplaceText method
static int ReplaceText(IEnumerable<Block> part, string find, string replaceWith, TextSearchOptions options) {
    if (part is DocumentFragment fragment)
        return fragment.ReplaceText(find, replaceWith, options);
    if (part is SectionHeaderFooterBase headerOrFooter)
        return headerOrFooter.ReplaceText(find, replaceWith, options);
    return 0;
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
```

`section.Headers`/`Footers` enumerate only headers and footers that exist (a new document has none; `Headers[HeaderFooterType.Odd]` returns `null`).

## Shared Elements and Copies

Adding a paragraph or table that already belongs to a fragment does **not** copy it. The same object then appears in both places (for example, in two documents), and edits show in both. The same element cannot occur twice in one fragment: a second `Add` throws `InvalidOperationException` ("A document element can occur only once in a document fragment. To repeat an element, insert its clone."). Call `Clone()` for an independent copy:

```csharp
using System;
using DevExpress.Docs.Word;

using var source = new WordDocument();
Paragraph shared = source.Body.AddParagraph("Disclaimer");
using var target = new WordDocument();
target.Body.Add(shared);                       // the same object, not a copy
shared.AddText(" (updated)");
Console.WriteLine(source.Body.GetText());      // Disclaimer (updated)
try { target.Body.Add(shared); }
catch (InvalidOperationException e) { Console.WriteLine(e.Message); }
target.Body.Add((Paragraph)shared.Clone());    // independent copy
```

A clone keeps inline elements, formatting, style name, and list. To copy a range with formatting options (`InsertOptions.KeepSourceFormatting`, `KeepTextOnly`, ...), use `DocumentFragment.InsertDocumentContent(position, sourceRange, options)`. See [extract-and-copy.md](extract-and-copy.md).

## Gotchas

- A new document has no paragraphs (`Body.Count == 0`, `Body.Length == 1`). `body[0]` throws until you add content.
- `FindText`/`ReplaceText` are case-insensitive and match parts of words by default. Use `new TextSearchOptions { MatchCase = true, WholeWordOnly = true }`.
- `Body.ReplaceText` covers table cells but skips headers, footers, and text boxes. Use the loop above.
- `Body` enumeration and `Body.Count` skip paragraphs in table cells. Recurse through `TableCell.Content`.
- `\n` in `AddParagraph`/`AddText`/`TextFragment.Text` makes a line break, not a paragraph. `InsertText` (default) makes paragraphs.
- `Paragraph.GetText()` ends with `\r\n` and has no list number; `Body.GetText(range)` includes the number.
- Do not use string indexes from `GetText()` as positions (the paragraph mark is 2 chars in the string, 1 position).
- If the document ends with a table, saving adds an empty paragraph after it, and that paragraph takes the style of the last paragraph before the table (for example "Heading 1"). Add your own closing paragraph after a final table.
- Adding an element that is already in another document shares it. Add `Clone()` instead.
- Iterate backward when you remove blocks or inline elements in a loop.
- Porting legacy `RichEditDocumentServer` code: see [migration.md](migration.md).
