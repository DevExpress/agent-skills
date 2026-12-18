# Formatting, Styles, and Themes

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Set font, size, color, bold/italic, underline, highlight, superscript on text
- Set alignment, indents, spacing, line spacing, borders, shading, tab stops on paragraphs
- Convert inches, points, or centimeters to document units
- Use RGB or theme colors (`OfficeColor`, `SchemeColors`)
- Create or apply paragraph, character, and table styles; add built-in styles such as "Heading 1"
- Set document-wide defaults or change the document theme

## Concept

Formatting sources, highest priority first: direct formatting (`TextFragment.CharacterProperties`, `Paragraph.Properties`) → character style → paragraph style → table style (cells only) → document defaults (`WordDocument.DefaultCharacterProperties`, `DefaultParagraphProperties`). Almost every formatting property is nullable: `null` means "not set here, inherit". In a loaded document, properties that come from styles read as `null` on the element.

`OfficeColor`, `SchemeColors` are in `DevExpress.Docs`; `Theme`, `ThemeFont`, `TextUnderlineType`, `TextSearchOptions` in `DevExpress.Docs.Office`; everything else in `DevExpress.Docs.Word`.

## Measurement Units

| Unit | Properties |
|---|---|
| Points | `CharacterProperties.FontSize`, `Position`, `KerningThreshold` |
| Document units (1/300 inch) | Paragraph indents (`LeftIndent`, `RightIndent`, `FirstLineIndent`), `SpacingBefore`/`SpacingAfter`, `ParagraphLineSpacing.Exactly/AtLeast` height, border `LineWidth`/`Offset`, `TabStop` position, `CharacterProperties.Spacing`, list level indents |
| Percent | `CharacterProperties.Scale` |

Conversions: 1 inch = 300 units, 1 pt = 300/72 ≈ 4.167 units, 1 cm ≈ 118.11 units, 1 twip = 300/1440 units. In a saved DOCX, `SpacingAfter = 300` → `w:after="1440"` twips (1 inch); `LeftIndent = 150` → 0.5 inch; `FontSize = 14` → 14 pt. A negative `FirstLineIndent` is a hanging indent.

## Character Formatting

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Paragraph paragraph = document.Body.AddParagraph();
paragraph.AddText("Project status: ");
TextFragment status = paragraph.AddText("On schedule");
CharacterProperties font = status.CharacterProperties;
font.Font.Name = "Arial";
font.FontSize = 14;                                   // points
font.Bold = true;
font.ForeColor = new OfficeColor(Color.DarkGreen);
font.Underline = TextUnderlineType.Single;
font.HighlightColor = new OfficeColor(Color.Yellow);
TextFragment mark = paragraph.AddText("1");
mark.CharacterProperties.Script = TextScriptType.Superscript;

var warning = new CharacterProperties { Bold = true, ForeColor = new OfficeColor(Color.DarkRed) };
document.Body.AddParagraph().InlineElements.Add(new TextFragment("Warning: ", warning));

Directory.CreateDirectory("output");
using var stream = File.Create(Path.Combine("output", "Formatting.docx"));
document.Save(stream, DocumentFormat.Docx);
```

`CharacterProperties` members: `Font` (`TextFont`), `FontSize`, `Bold`, `Italic`, `Underline` + `UnderlineColor`, `Strikeout`, `AllCaps`, `SmallCaps`, `Script` (`Baseline`/`Subscript`/`Superscript`), `Hidden`, `ForeColor`, `BackColor`, `HighlightColor`, `Spacing`, `Scale`, `Position`, `KerningThreshold`, `Language` (`CultureInfo`), `NoProof`, `SnapToGrid`, `Clone()`.

- `TextFont.Name` sets `Ascii`, `HighAnsi`, `ComplexScript` and clears theme fonts. Set `EastAsia` separately for CJK text. Theme fonts: `ThemeAscii`/`ThemeHighAnsi` = `TextThemeFont.HeadingsAscii`/`HeadingsHighAnsi` (major) or `BodyAscii`/`BodyHighAnsi` (minor). Set `Name` first if you combine both.
- Highlight supports only Word's fixed palette; other colors are saved as the nearest one (orange becomes yellow).
- To format the paragraph mark (affects empty paragraphs and list numbers), use `Paragraph.Mark.CharacterProperties`.

## Paragraph Formatting

```csharp
using System;
using System.Drawing;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using var document = new WordDocument();
const float Inch = 300f;                              // document units per inch
Paragraph heading = document.Body.AddParagraph("Quarterly Report");
heading.Properties.Alignment = ParagraphAlignment.Center;
heading.Properties.SpacingAfter = 12 * Inch / 72;    // 12 pt = 50 units
heading.Properties.KeepWithNext = true;
heading.Properties.Borders.BottomBorder.LineStyle = BorderLineStyle.Single;
heading.Properties.Borders.BottomBorder.LineWidth = 6;
heading.Properties.Borders.BottomBorder.LineColor = new OfficeColor(Color.SteelBlue);

Paragraph body = document.Body.AddParagraph("The team delivered all planned milestones.");
ParagraphProperties format = body.Properties;
format.Alignment = ParagraphAlignment.Justify;
format.LeftIndent = 0.5f * Inch;                     // 150
format.FirstLineIndent = -0.25f * Inch;              // hanging indent
format.LineSpacing = ParagraphLineSpacing.OneAndHalf;
format.BackColor = new OfficeColor(Color.AliceBlue);

Paragraph budget = document.Body.AddParagraph("Budget\t$120,000");
budget.Properties.TabStops.Add(new TabStop(6 * Inch, TabAlignment.Right, TabLeader.Dots));

Paragraph next = document.Body.AddParagraph("Same layout");
next.Properties = body.Properties.Clone();
Console.WriteLine(next.Properties.LeftIndent);        // 150
next.Properties = null;                               // clear all direct paragraph formatting
Console.WriteLine(next.Properties.LeftIndent == null); // True: a new empty object
```

`ParagraphProperties` members: `Alignment`, `LeftIndent`, `RightIndent`, `FirstLineIndent`, `SpacingBefore`, `SpacingAfter`, `ContextualSpacing`, `LineSpacing` (`ParagraphLineSpacing.Single`/`OneAndHalf`/`Double`/`Multiple(x)`/`Exactly(h)`/`AtLeast(h)`), `Borders` (`Left/Top/Right/Bottom/HorizontalBorder`, each `LineStyle`, `LineWidth`, `LineColor`, `Offset`, `Reset()`), `BackColor`, `TabStops` (`Add`, `Contains`, `TryGet`, `Remove`, `RemoveAtPosition`, `Clear`), `PageBreakBefore`, `KeepWithNext`, `KeepLinesTogether`, `WidowOrphanControl`, `OutlineLevel` (0 = body text, 1–9 = levels), `RightToLeft`, `SuppressHyphenation`, `SuppressLineNumbers`, `Clone()`.

Clear direct formatting: set one property to `null`, or set `TextFragment.CharacterProperties`/`Paragraph.Properties` to `null` (the property then returns a new empty object, never `null`).

## Colors

`new OfficeColor(Color.SteelBlue)` (RGB), `new OfficeColor(SchemeColors.Accent1)` (theme color), plus constructors for `SystemColors`, preset name string, `HslColor`, `ScRgbColor`. Theme colors (`Text1`, `Background1`, `Text2`, `Background2`, `Accent1`–`Accent6`, `Hyperlink`, `FollowedHyperlink`) follow the document theme: a saved run gets `w:color w:val="4F81BD" w:themeColor="accent1"`. Use theme colors in text, paragraph shading/borders, table/cell shading and borders, and in styles.

## Styles

A new document contains: paragraph style **Normal** only; character styles *Default Paragraph Font*, *Line Number*, *Hyperlink*; table styles *Normal Table*, *Table Simple 1*. There is no "Heading 1" until you add it. Style names are case-sensitive, and the name indexer returns `null` for a missing style (it does not throw).

`ParagraphStyles.Add(BuiltInParagraphStyle.X)` / `CharacterStyles.Add(BuiltInCharacterStyle.X)` creates a style with Word's standard name and formatting. If the document already has that name (for example, a loaded file), `Add` throws `InvalidOperationException` ("A paragraph style named 'Heading 1' already exists."). Get it first:

```csharp
using System;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument();
Console.WriteLine(string.Join(", ", document.ParagraphStyles.Select(s => s.Name)));   // Normal

ParagraphStyle heading1 = document.ParagraphStyles["Heading 1"]
    ?? document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1);
Console.WriteLine(heading1.Name);                                   // Heading 1
Console.WriteLine(document.ParagraphStyles["heading 1"] == null);   // True: names are case-sensitive
CharacterStyle strong = document.CharacterStyles["Strong"]
    ?? document.CharacterStyles.Add(BuiltInCharacterStyle.Strong);

Paragraph title = document.Body.AddParagraph("Overview");
title.StyleName = heading1.Name;
Paragraph text = document.Body.AddParagraph("The ");
text.AddText("critical path").CharacterStyleName = strong.Name;
text.AddText(" drives the release date.");
```

| Built-in enum value | Style name |
|---|---|
| `BuiltInParagraphStyle.Heading1`…`Heading9` | "Heading 1"…"Heading 9" (bold for 1–4, `OutlineLevel` 1–9, parent "Normal") |
| `Title`, `Subtitle`, `Quote`, `IntenseQuote`, `ListParagraph`, `NoSpacing`, `Caption` | "Title", "Subtitle", "Quote", "Intense Quote", "List Paragraph", "No Spacing", "Caption" |
| `Header`, `Footer`, `FootnoteText` | "Header", "Footer", "Footnote Text" |
| `Toc1`…`Toc9`, `TocHeading` | "TOC 1"…"TOC 9", "TOC Heading" (parent "Heading 1") |
| `ListBullet`, `ListNumber` | "List Bullet", "List Number" (each adds its own `NumberingList`, see [lists.md](lists.md)) |
| `BuiltInCharacterStyle.Strong`, `Emphasis`, `SubtleEmphasis`, `IntenseEmphasis`, `SubtleReference`, `IntenseReference`, `BookTitle`, `FootnoteReference`, `PageNumber` | "Strong", "Emphasis", "Subtle Emphasis", "Intense Emphasis", "Subtle Reference", "Intense Reference", "Book Title", "Footnote Reference", "Page Number" |
| `BuiltInCharacterStyle.FollowedHyperlink` | "FollowedHyperlink" (no space) |

### Custom, Inherited, and Table Styles

```csharp
using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using var document = new WordDocument();
ParagraphStyle quote = document.ParagraphStyles.Add("Report Quote");
quote.ParentName = "Normal";
quote.Primary = true;                                 // show in the Word Styles gallery
quote.ParagraphProperties.LeftIndent = 300;
quote.ParagraphProperties.RightIndent = 300;
quote.CharacterProperties.Italic = true;
quote.CharacterProperties.ForeColor = new OfficeColor(SchemeColors.Accent1);

ParagraphStyle source = document.ParagraphStyles.Add("Source Quote");
source.ParentName = quote.Name;                       // inherits indents and italic
source.ParagraphProperties.Alignment = ParagraphAlignment.Right;

CharacterStyle term = document.CharacterStyles.Add("Term");
term.CharacterProperties.Bold = true;

document.Body.AddParagraph("Cogito, ergo sum.").StyleName = quote.Name;
document.Body.AddParagraph("Descartes").StyleName = source.Name;

Paragraph p = document.Body.AddParagraph("Missing style");
p.StyleName = "Not Added Yet";
Console.WriteLine(p.StyleName);                        // Not Added Yet (formatted as Normal)
using var ms = new MemoryStream();
document.Save(ms, DocumentFormat.Docx);
ms.Position = 0;
using var reloaded = new WordDocument(ms);
Console.WriteLine(((Paragraph)reloaded.Body[2]).StyleName); // Normal: the missing name is not saved

TableStyle priceList = document.TableStyles.Add("Price List");
priceList.ParentName = "Table Simple 1";
var header = new TableConditionalStyle();
header.CharacterProperties.Bold = true;
header.TableCellProperties.BackColor = new OfficeColor(Color.SteelBlue);
priceList.ConditionalStyles.Add(TableConditionalStyleType.FirstRow, header);
var table = new Table(3, 2) { StyleName = priceList.Name, Look = TableLookTypes.ApplyFirstRow };
document.Body.Add(table);
document.Body.AddParagraph();
```

- `StyleName` set to a name that does not exist: no exception; the getter returns that name, the content is formatted with the default style, and if you add a style with that name later it applies. If the style is still missing at save time, the saved file uses "Normal". `StyleName = null` resets to "Normal".
- `ParentName` to a missing style: no inheritance until the parent is added. Inheritance cycles throw `InvalidOperationException`.
- `Add(name)` with an existing name throws `InvalidOperationException`.
- `Remove(style)`/`RemoveAt(index)`: content falls back to the default style. Removing *Normal*, *Default Paragraph Font*, or *Normal Table* throws `InvalidOperationException`.
- Copy a style to another document: `target.ParagraphStyles.Add(style.Clone())`; rename copy: `style.Clone("New Name")`. The copy keeps `ParentName`, so the parent must exist in the target to inherit.
- There is no linked (paragraph + character) style member: `StyleBase` has only `Name`, `ParentName`, `Primary`.
- Table style parts: `TableProperties`, `TableRowProperties`, `TableCellProperties`, `ParagraphProperties`, `CharacterProperties`, `ConditionalStyles` (`TableConditionalStyleType.FirstRow`, `OddRowBanding`, ...); turn parts on with `Table.Look`. See [tables.md](tables.md).

## Document Defaults

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
DocumentDefaultCharacterProperties characterDefaults = document.DefaultCharacterProperties;
Console.WriteLine($"{characterDefaults.FontSize} pt, spacing after {document.DefaultParagraphProperties.SpacingAfter}"); // 11 pt, spacing after 0
characterDefaults.Font.Name = "Arial";
characterDefaults.FontSize = 12;
DocumentDefaultParagraphProperties paragraphDefaults = document.DefaultParagraphProperties;
paragraphDefaults.SpacingAfter = 50;
paragraphDefaults.LineSpacing = ParagraphLineSpacing.Multiple(1.15f);
try { paragraphDefaults.SpacingAfter = null; }
catch (InvalidOperationException) { Console.WriteLine("Paragraph defaults cannot be null"); }
Paragraph p = document.Body.AddParagraph("Uses defaults.");
p.Properties = document.DefaultParagraphProperties.Clone();   // copy defaults as direct formatting
```

A new document: 11 pt body theme font, single line spacing, no spacing after, and the *Normal* style sets nothing. Paragraph defaults must define every setting except `BackColor`: setting one to `null` throws `InvalidOperationException`. Changing defaults updates existing content that has no direct or style setting.

## Themes

```csharp
using System;
using System.Drawing;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;

using var document = new WordDocument();
CharacterProperties heading = document.Body.AddParagraph().AddText("Quarterly Report").CharacterProperties;
heading.Font.ThemeAscii = TextThemeFont.HeadingsAscii;
heading.Font.ThemeHighAnsi = TextThemeFont.HeadingsHighAnsi;
heading.ForeColor = new OfficeColor(SchemeColors.Accent1);
heading.FontSize = 20;

Theme theme = document.Theme;
theme.Name = "Corporate";
theme.ColorScheme.Accent1 = new OfficeColor(Color.FromArgb(0x1F, 0x4E, 0x79));
theme.FontScheme.MajorFont = new ThemeFont("Georgia");
theme.FontScheme.MinorFont = new ThemeFont("Segoe UI");
try { theme.ColorScheme.Accent2 = new OfficeColor(SchemeColors.Accent1); }
catch (ArgumentException) { Console.WriteLine("Theme colors need a real color"); }

using var other = new WordDocument();                 // copy the whole theme
other.Theme.Name = theme.Name;
other.Theme.ColorScheme = theme.ColorScheme.Clone();
other.Theme.FontScheme = theme.FontScheme.Clone();
other.Theme.FormatScheme = theme.FormatScheme.Clone();
```

New documents use the *Office Theme* (Office 2007–2010 colors and fonts). DOCX, DOCM, DOTX, DOTM, Flat OPC, and RTF store the theme; DOC does not. PDF/HTML export resolves theme colors and fonts to actual values.

## Gotchas

- Indents and spacing are in 1/300 inch, not points or twips: `SpacingAfter = 12` is about 3 pt. Multiply points by 300/72.
- A new document has only the *Normal* paragraph style. Setting `StyleName = "Heading 1"` without adding the style formats as *Normal* and saves as *Normal*. Use `ParagraphStyles["Heading 1"] ?? ParagraphStyles.Add(BuiltInParagraphStyle.Heading1)`.
- `Add(BuiltInParagraphStyle.Heading1)` throws if "Heading 1" already exists (common in loaded documents).
- Style names are case-sensitive: "heading 1" is not "Heading 1".
- Assigning an `OfficeColor` that refers to a scheme color to a `ThemeColorScheme` property throws `ArgumentException`.
- Setting `TextFont.Name` clears theme fonts; set `Name` first, theme fonts second.
- Legacy `RichEditDocumentServer` formatting code: see [migration.md](migration.md).
