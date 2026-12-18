# Sections, Page Setup, Headers, and Footers

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Split a document into sections (next page, continuous, odd/even page, column breaks)
- Set page size, orientation, and margins, or put one landscape page into a portrait document
- Create text columns, number lines, or draw page borders
- Restart page numbering or show Roman numerals
- Add a header or footer, show "Page X of Y"
- Use a different header on the first page or on odd and even pages
- Give each section its own header, or stop a header from carrying over to the next section
- Read, change, or remove headers and footers

## Concept

`WordDocument.Sections` lists `Section` objects in document order. A new document has one section. There is no `Sections.Add`: a section ends with a paragraph whose `Mark.Type` is a section break type, and the last section ends at the end of the body.

Each `Section` owns its page layout (`Page`, `Margins`, `Columns`, `PageNumbering`, `LineNumbering`, `PageBorders`, `VerticalAlignment`, `DifferentFirstPage`) and its `Headers` and `Footers` collections. `WordDocument.DifferentOddEvenPages`, `MirrorMargins`, and `GutterAtTop` apply to all sections.

A new section's `Headers` and `Footers` are empty: `Types.Count == 0` and the indexer returns `null`. You create a `Header` or `Footer`, fill it like a document body, and assign it to `section.Headers[HeaderFooterType.Odd]` (or `First`, `Even`).

Units are document units: 1/300 of an inch. New document defaults: Letter, portrait, 2550 x 3300, all margins 300 (1 inch), header and footer offsets 150 (0.5 inch).

## Add Sections and Set Up Pages

Set `Paragraph.Mark.Type` to a break type: `SectionBreakNextPage`, `SectionBreakContinuous`, `SectionBreakEvenPage`, `SectionBreakOddPage`, `SectionBreakNextColumn`. The section before the break and the new section both start with the old section's layout; change the new section after the break exists.

```csharp
using System.IO;
using DevExpress.Docs.Word;
using DevExpress.Drawing.Printing;

using var document = new WordDocument();

Paragraph summary = document.Body.AddParagraph("Quarterly Report Summary");
summary.Mark.Type = ParagraphMarkType.SectionBreakNextPage;   // Sections.Count is still 1
document.Body.AddParagraph("Sales by Region (wide table)");    // now Sections.Count == 2

Section first = document.Sections[0];
first.Page.PaperKind = DXPaperKind.A4;          // 2480.625 x 3508.125; keeps orientation
first.Margins.Left = 225;                       // 0.75 inch
first.Margins.Right = 225;
first.Margins.Gutter = 150;                     // binding space

Section wide = document.Sections[1];
wide.Page.PaperKind = DXPaperKind.A4;
wide.Page.Orientation = PageOrientation.Landscape;   // swaps Width and Height
wide.VerticalAlignment = SectionVerticalAlignment.Top;

// Insert a section break at a position: a new paragraph with a break mark.
var cover = new Paragraph("Cover page");
cover.Mark.Type = ParagraphMarkType.SectionBreakNextPage;
document.Body.Insert(0, cover);                 // Sections.Count == 3

using var output = File.Create("sections.docx");
document.Save(output, DocumentFormat.Docx);
```

- Custom size: set `Page.Width` and `Page.Height` (30-6600 units, otherwise `ArgumentOutOfRangeException`). `PaperKind` becomes `Custom` unless the size matches a known paper.
- Margins (`Left`, `Right`, `Top`, `Bottom`, `Gutter`, `GutterPosition`, `HeaderOffset`, `FooterOffset`) must leave room for text, otherwise the setter throws `ArgumentException`. The API also checks margins when you change page size or orientation.
- `Page.FirstPageTray`, `Page.OtherPagesTray`: printer trays.
- Remove a break: set the paragraph's `Mark.Type = ParagraphMarkType.ParagraphMark` (or remove the paragraph). Content before the break joins the next section and gets its settings.

### Read Sections

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var input = File.OpenRead("sections.docx");
using var document = new WordDocument(input);

for (int i = 0; i < document.Sections.Count; i++) {
    Section section = document.Sections[i];
    string text = document.Body.GetText(section.Range);      // or section.GetText()
    Console.WriteLine($"Section {i + 1}: {section.Page.PaperKind} {section.Page.Orientation}, " +
        $"{section.Page.Width}x{section.Page.Height}, {text.Length} chars, headers: {string.Join(",", section.Headers.Types)}");
}
```

## Columns, Line Numbers, and Page Borders

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using var document = new WordDocument();
for (int i = 1; i <= 30; i++)
    document.Body.AddParagraph($"Paragraph {i}. Newsletter text flows from one column to the next.");
Section section = document.Sections[0];

// Three equal columns, 0.25 inch apart, with a separator line.
section.Columns.SetUniformColumns(3, 75);
section.Columns.ShowSeparator = true;
// Or explicit widths: section.Columns.SetColumns(new SectionColumn(1200, 150), new SectionColumn(600));

// Number every fifth line, restart on each page.
section.LineNumbering.CountBy = 5;              // 0 = no line numbers
section.LineNumbering.Start = 1;
section.LineNumbering.Restart = LineNumberingRestart.NewPage;

// Double blue page border on all pages, 100 units from the page edge.
var border = new PageBorder(BorderLineStyle.Double, 6, new OfficeColor(Color.SteelBlue), 100);
section.PageBorders.Left = border;
section.PageBorders.Top = border;
section.PageBorders.Right = border;
section.PageBorders.Bottom = border;
section.PageBorders.AppliesTo = PageBorderAppliesTo.AllPages;     // FirstPage, AllButFirstPage
section.PageBorders.OffsetFrom = PageBorderOffsetFrom.Page;       // or Text

using var output = File.Create("layout.docx");
document.Save(output, DocumentFormat.Docx);
```

- Up to 45 columns; total widths plus spacing must fit the text width. `SetUniformColumns` widths follow page/margin changes; `SetColumns` widths do not. Read the layout with `Columns.Count`, `Columns.IsUniform`, `Columns[i].Width`, `Columns[i].SpacingAfter`.
- Force text to the next column: add a `ColumnBreak` inline to a paragraph.
- Exclude a paragraph from line numbering: `paragraph.Properties.SuppressLineNumbers = true`.
- `PageBorders.Reset()` removes all page borders; set one side to `null` to remove it. Art borders are not supported (they load as `null`).

## Headers, Footers, and "Page X of Y"

`Header` and `Footer` work like a small document body: `AddParagraph(text)`, `AddText(text)`, `Add(block)`, `Insert(index, block)`, `InsertText`, `ReplaceText`, `FindText`, `Delete`, `Clear`, `GetText()`. Add tables and pictures the same way as in the body.

Page numbers are fields: add `new Field("PAGE")` and `new Field("NUMPAGES")` to a paragraph's `InlineElements`. They render correctly in PDF export without `UpdateAllFields()`. `Field.Result` of these fields stays empty in the object model. More on fields: [Fields and Mail Merge](fields-mail-merge.md).

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
for (int i = 1; i <= 3; i++) {
    Paragraph paragraph = document.Body.AddParagraph($"Page {i} content.");
    if (i < 3)
        paragraph.InlineElements.Add(new PageBreak());
}
Section section = document.Sections[0];

var header = new Header();
header.AddParagraph("Quarterly Sales Report").Properties.Alignment = ParagraphAlignment.Right;
section.Headers[HeaderFooterType.Odd] = header;     // Odd = the primary header: every page

var footer = new Footer();
Paragraph pageInfo = footer.AddParagraph("Page ");
pageInfo.Properties.Alignment = ParagraphAlignment.Center;
pageInfo.InlineElements.Add(new Field("PAGE"));
pageInfo.AddText(" of ");
pageInfo.InlineElements.Add(new Field("NUMPAGES"));
section.Footers[HeaderFooterType.Odd] = footer;

using (var docx = File.Create("header-footer.docx"))
    document.Save(docx, DocumentFormat.Docx);
using (var pdf = File.Create("header-footer.pdf"))
    document.ExportToPdf(pdf);                      // footers read "Page 1 of 3" ... "Page 3 of 3"
```

Header and footer distance from the page edge: `section.Margins.HeaderOffset` and `FooterOffset`. Page number style: `section.PageNumbering.Format` (`NumberingFormat.LowerRoman`, `UpperRoman`, `UpperLetter`, ...) and `StartNumber` (`null` = continue from the previous section).

## First, Odd, and Even Page Headers

| Setting | Page | Shows |
|---|---|---|
| `section.DifferentFirstPage = true` | First page of the section | `First` header/footer. None assigned: the first page has no header/footer. |
| `document.DifferentOddEvenPages = true` | Even pages (all sections) | `Even` header/footer. None assigned: even pages have no header/footer. |
| otherwise | Every other page | `Odd` header/footer |

With both flags `false` (the default), the `Odd` header appears on every page of the section.

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
for (int i = 1; i <= 4; i++) {
    Paragraph paragraph = document.Body.AddParagraph($"Page {i} content.");
    if (i < 4)
        paragraph.InlineElements.Add(new PageBreak());
}

Section section = document.Sections[0];
section.DifferentFirstPage = true;
document.DifferentOddEvenPages = true;

var firstHeader = new Header();
firstHeader.AddParagraph("Confidential");
section.Headers[HeaderFooterType.First] = firstHeader;

var oddHeader = new Header();
oddHeader.AddParagraph("Annual Report").Properties.Alignment = ParagraphAlignment.Right;
section.Headers[HeaderFooterType.Odd] = oddHeader;

var evenHeader = new Header();
evenHeader.AddParagraph("Contoso Ltd.").Properties.Alignment = ParagraphAlignment.Left;
section.Headers[HeaderFooterType.Even] = evenHeader;

using var pdf = File.Create("first-odd-even.pdf");
document.ExportToPdf(pdf);     // p1 Confidential, p2 Contoso Ltd., p3 Annual Report, p4 Contoso Ltd.
```

## Headers Across Sections

Each section has its own collections. A new section created by a break starts with **no** headers or footers.

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Paragraph cover = document.Body.AddParagraph("Cover");
cover.Mark.Type = ParagraphMarkType.SectionBreakNextPage;
Paragraph intro = document.Body.AddParagraph("Introduction");
intro.Mark.Type = ParagraphMarkType.SectionBreakNextPage;
document.Body.AddParagraph("Main content");

Section coverSection = document.Sections[0];
Section introSection = document.Sections[1];
Section mainSection = document.Sections[2];

// Cover: no header. Assign an EMPTY header, not null (see Gotchas).
coverSection.Headers[HeaderFooterType.Odd] = new Header();
coverSection.Footers[HeaderFooterType.Odd] = new Footer();

// Introduction: Roman page numbers starting at i.
introSection.PageNumbering.StartNumber = 1;
introSection.PageNumbering.Format = NumberingFormat.LowerRoman;
var romanFooter = new Footer();
romanFooter.AddParagraph().InlineElements.Add(new Field("PAGE"));
introSection.Footers[HeaderFooterType.Odd] = romanFooter;

// Main: restart at 1 with Arabic numbers, and a header.
mainSection.PageNumbering.StartNumber = 1;
mainSection.PageNumbering.Format = NumberingFormat.Decimal;
var mainHeader = new Header();
mainHeader.AddParagraph("Product Guide");
mainSection.Headers[HeaderFooterType.Odd] = mainHeader;
var mainFooter = new Footer();
mainFooter.AddParagraph().InlineElements.Add(new Field("PAGE"));
mainSection.Footers[HeaderFooterType.Odd] = mainFooter;
// To reuse a header in another section, assign the same object (edits apply to both)
// or assign mainHeader.Clone() for an independent copy.

using (var docx = File.Create("multi-section.docx"))
    document.Save(docx, DocumentFormat.Docx);
using (var pdf = File.Create("multi-section.pdf"))
    document.ExportToPdf(pdf);
```

When the API loads a DOCX where a section uses "Link to Previous", both sections' collections return the same `Header`/`Footer` object, so an edit changes both. Assign a new object (or `Clone()`) to the later section to unlink it.

## Read, Edit, and Remove Headers and Footers

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

using var input = File.OpenRead("multi-section.docx");
using var document = new WordDocument(input);

for (int i = 0; i < document.Sections.Count; i++) {
    Section section = document.Sections[i];
    foreach (HeaderFooterType type in section.Headers.Types)
        Console.WriteLine($"Section {i + 1} {type} header: '{section.Headers[type].GetText().Trim()}'");
    foreach (HeaderFooterType type in section.Footers.Types)
        Console.WriteLine($"Section {i + 1} {type} footer: '{section.Footers[type].GetText().Trim()}'");
}

// Edit text in every header, once per header object: sections linked to the previous
// header return the same object, and a second ReplaceText would replace again
// (for example "ACME" -> "ACME Ltd" -> "ACME Ltd Ltd").
var edited = new HashSet<Header>();
foreach (Section section in document.Sections)
    foreach (Header header in section.Headers)
        if (edited.Add(header))
            header.ReplaceText("Product Guide", "User Guide");

// Remove all footers of the last section. Assign an empty footer, not null:
// with null, the saved DOCX gives the section the previous section's footer.
Section last = document.Sections[document.Sections.Count - 1];
foreach (HeaderFooterType type in last.Footers.Types)
    last.Footers[type] = new Footer();

using var output = File.Create("headers-edited.docx");
document.Save(output, DocumentFormat.Docx);
```

## Gotchas

- **`null` is not "no header" after saving to DOCX.** In memory, a section whose `Headers[type]` is `null` shows no header in PDF export. Saved to DOCX, the same section inherits the previous section's header (Word's "Link to Previous"), and a reloaded document returns the previous section's object. To keep a section without a header in the file, assign an empty `new Header()` / `new Footer()`.
- **Set only `Odd` for "the header on every page".** `Odd` is the primary header. `First` and `Even` are used only when `DifferentFirstPage` / `DifferentOddEvenPages` is `true`; when a flag is on and the matching header is missing, those pages show no header.
- **`DifferentOddEvenPages` is on `WordDocument`, `DifferentFirstPage` is on `Section`.**
- **A break on the last paragraph does nothing yet.** Setting `Mark.Type` on the last body paragraph creates the section only when you add another block after it. Until then `Sections.Count` is unchanged and `document.Sections[1]` throws `ArgumentException`.
- **PAGE and NUMPAGES need no update call.** Do not expect text in `Field.Result` for them; it stays empty even after `UpdateAllFields()`.
- **`GetText()` returns field codes, not results.** A footer with PAGE/NUMPAGES fields reads `"Page PAGE of NUMPAGES"`.
- **`GetText()` on a header that is not assigned to a section throws `InvalidOperationException`** ("This content does not belong to a document yet"). Assign it first, or read its paragraphs.
- **Units are 1/300 inch.** 1 inch = 300, 1 cm ≈ 118.11. Margins that leave no room for text throw `ArgumentException`.
- `DXPaperKind` lives in `DevExpress.Drawing.Printing`.
