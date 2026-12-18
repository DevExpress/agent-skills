# Lists

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create bulleted, numbered, or multilevel (1., 1.1., 1.1.1.) lists
- Nest list items (list levels)
- Customize number format, number text, bullets, indents
- Restart numbering or continue it across lists
- Number paragraphs through a paragraph style ("List Bullet", "List Number", numbered headings)
- Read list items or remove numbering

## Concept

```
WordDocument
├── NumberingLists: NumberingList ── Template (ListTemplate) ── Levels[0..8]: ListLevel
├── ParagraphStyles: ParagraphStyle (NumberingList, ListLevelIndex, NumberingDisabled)
└── Body → Paragraph (NumberingList, ListLevelIndex, NumberingDisabled)
```

A `ListTemplate` defines nine levels (format, number text, start, indents, font). A `NumberingList` is one numbering sequence built from a template. A paragraph becomes a list item when you set `Paragraph.NumberingList`; `Paragraph.ListLevelIndex` (0–8, `null` = level 0) sets its level. A new document has no lists (`NumberingLists.Count == 0`).

## Create Bulleted, Numbered, and Multilevel Lists

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
NumberingList steps = document.NumberingLists.Add(ListTemplate.CreateNumbered());
document.Body.AddParagraph("Open the project.").NumberingList = steps;
document.Body.AddParagraph("Build the solution.").NumberingList = steps;

NumberingList bullets = document.NumberingLists.Add(ListTemplate.CreateBulleted());
document.Body.AddParagraph("Windows").NumberingList = bullets;
Paragraph nested = document.Body.AddParagraph("Windows 11");
nested.NumberingList = bullets;
nested.ListLevelIndex = 1;                            // 0..8

NumberingList outline = document.NumberingLists.Add(ListTemplate.CreateMultilevel());
foreach (var (text, level) in new[] { ("Introduction", 0), ("Purpose", 1), ("Scope", 1), ("Formats", 2), ("Installation", 0) }) {
    Paragraph item = document.Body.AddParagraph(text);
    item.NumberingList = outline;
    item.ListLevelIndex = level;
}
Console.WriteLine(document.Body.GetText());
// 1.Open the project. / 2.Build the solution. / ·Windows / oWindows 11
// 1.Introduction / 1.1.Purpose / 1.2.Scope / 1.2.1.Formats / 2.Installation

Directory.CreateDirectory("output");
using var stream = File.Create(Path.Combine("output", "Lists.docx"));
document.Save(stream, DocumentFormat.Docx);
```

Built-in templates (level values; indents in 1/300 inch):

| Factory | Level 0 | Level 1 | Level 2 |
|---|---|---|---|
| `ListTemplate.CreateNumbered()` | `%1.` Decimal, left 150 | `%2.` | `%3.` |
| `ListTemplate.CreateBulleted()` | `·` Symbol font, left 150 | `o` Courier New | `§` Wingdings |
| `ListTemplate.CreateMultilevel()` | `%1.`, left 75 | `%1.%2.` | `%1.%2.%3.` |
| `new ListTemplate()` | `%1.` … `%9.` Decimal, no indents | | |

All factories use a hanging indent (`FirstLineIndent` -75 or more) and a tab after the number. If you assign a `NumberingList` that is not in `document.NumberingLists` (for example `new NumberingList(template)`, or a paragraph from another document), the API adds it automatically.

## Customize List Levels

| `ListLevel` member | Meaning |
|---|---|
| `Format` | `NumberingFormat` (`Decimal`, `LowerLetter`, `UpperLetter`, `LowerRoman`, `UpperRoman`, `Bullet`, `DecimalZero`, `None`, ...) |
| `DisplayFormat` | Number text; `%1`…`%9` insert level numbers (`"Step %1:"`, `"%1.%2."`); for bullets, the bullet character |
| `Start` | First number |
| `Separator` | `ListNumberSeparator.Tab`, `Space`, `None` |
| `Alignment` | `ListNumberAlignment` of the number |
| `RestartAfterLevel` | Restart this level after a given higher level |
| `LegalNumbering` | Show higher levels as Arabic numbers |
| `ParagraphProperties` | `LeftIndent`, `FirstLineIndent` (negative = hanging) in 1/300 inch |
| `CharacterProperties` | Number/bullet font, bold, color |
| `ParagraphStyleName` | Linked paragraph style |

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
var template = new ListTemplate();
ListLevel step = template.Levels[0];
step.DisplayFormat = "Step %1:";
step.Separator = ListNumberSeparator.Space;
step.CharacterProperties.Bold = true;
ListLevel option = template.Levels[1];
option.Format = NumberingFormat.LowerLetter;
option.DisplayFormat = "%2)";
option.ParagraphProperties.LeftIndent = 300;
option.ParagraphProperties.FirstLineIndent = -75;
ListLevel dash = template.Levels[2];
dash.Format = NumberingFormat.Bullet;
dash.DisplayFormat = "–";
dash.CharacterProperties.Font.Name = "Arial";

NumberingList list = document.NumberingLists.Add(template);
document.Body.AddParagraph("Select a target.").NumberingList = list;
Paragraph choice = document.Body.AddParagraph("A local server");
choice.NumberingList = list;
choice.ListLevelIndex = 1;
Paragraph detail = document.Body.AddParagraph("Windows Server");
detail.NumberingList = list;
detail.ListLevelIndex = 2;
document.Body.AddParagraph("Publish.").NumberingList = list;
Console.WriteLine(document.Body.GetText()); // Step 1:Select a target. / a)A local server / –Windows Server / Step 2:Publish.
```

To change an existing list, edit `paragraph.NumberingList.Template.Levels[i]`. In a loaded document, lists that share a template share the same `ListTemplate` object, so the edit affects all of them. To change one list only, `Clone()` the template, create a new list from the copy, and assign it to that list's paragraphs.

## Restart or Continue Numbering

Paragraphs that use the same `NumberingList` form one sequence, even with other paragraphs in between. Lists created from the **same `ListTemplate` object** continue each other's numbering. A list from a different template starts its own sequence.

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
ListTemplate template = ListTemplate.CreateNumbered();
NumberingList setup = document.NumberingLists.Add(template);
document.Body.AddParagraph("Install the package.").NumberingList = setup;
document.Body.AddParagraph("Register the license.").NumberingList = setup;
document.Body.AddParagraph("Deploy the application:");
NumberingList deploy = document.NumberingLists.Add(template);
deploy.SetStartOverride(0, 1);                         // without it: 3, 4
document.Body.AddParagraph("Publish the project.").NumberingList = deploy;
document.Body.AddParagraph("Copy files.").NumberingList = deploy;
NumberingList separate = document.NumberingLists.Add(ListTemplate.CreateNumbered());
document.Body.AddParagraph("Own sequence.").NumberingList = separate;
Console.WriteLine(document.Body.GetText());
// 1.Install the package. / 2.Register the license. / Deploy the application: / 1.Publish the project. / 2.Copy files. / 1.Own sequence.
```

`SetStartOverride(levelIndex, value)` overrides `ListLevel.Start` for one list; pass `null` to clear. `GetStartOverride(levelIndex)` returns the override or `null`.

## Lists Through Paragraph Styles

`ParagraphStyles.Add(BuiltInParagraphStyle.ListBullet)` and `Add(BuiltInParagraphStyle.ListNumber)` create "List Bullet" and "List Number" styles. Each adds its own `NumberingList` to the document (bullet `·` / `%1.`, level 0 left indent 75). Apply them with `StyleName`. You can also attach any list to your own style with `ParagraphStyle.NumberingList` and `ListLevelIndex` (numbered headings):

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();
ParagraphStyle listBullet = document.ParagraphStyles["List Bullet"]
    ?? document.ParagraphStyles.Add(BuiltInParagraphStyle.ListBullet);
ParagraphStyle listNumber = document.ParagraphStyles["List Number"]
    ?? document.ParagraphStyles.Add(BuiltInParagraphStyle.ListNumber);
Console.WriteLine(document.NumberingLists.Count);      // 2: each style brought its own list
document.Body.AddParagraph("Milk").StyleName = listBullet.Name;
document.Body.AddParagraph("Bread").StyleName = listBullet.Name;
Paragraph first = document.Body.AddParagraph("Preheat the oven.");
first.StyleName = listNumber.Name;
Console.WriteLine(first.NumberingList == null);        // True: numbering comes from the style
document.Body.AddParagraph("Bake.").StyleName = listNumber.Name;
Paragraph tip = document.Body.AddParagraph("Tip: use a timer.");
tip.StyleName = listNumber.Name;
tip.NumberingDisabled = true;                          // keep the style, drop the number

NumberingList headingList = document.NumberingLists.Add(ListTemplate.CreateMultilevel());
ParagraphStyle h1 = document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1);
h1.NumberingList = headingList;
h1.ListLevelIndex = 0;
ParagraphStyle h2 = document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading2);
h2.NumberingList = headingList;
h2.ListLevelIndex = 1;
document.Body.AddParagraph("Overview").StyleName = h1.Name;
document.Body.AddParagraph("Features").StyleName = h2.Name;
document.Body.AddParagraph("Setup").StyleName = h1.Name;
Console.WriteLine(document.Body.GetText());
// ·Milk / ·Bread / 1.Preheat the oven. / 2.Bake. / Tip: use a timer. / 1.Overview / 1.1.Features / 2.Setup
```

- For a style-numbered paragraph, `Paragraph.NumberingList` is `null`; check `document.ParagraphStyles[paragraph.StyleName]?.NumberingList`.
- A paragraph's own `NumberingList` wins over the style list. Setting `Paragraph.ListLevelIndex` on a style-numbered paragraph moves it to that level of the style list.
- A child style (`ParentName`) inherits the parent's list; set its `ListLevelIndex` for another level. `ParagraphStyle.NumberingDisabled = true` removes inherited numbering.
- See [formatting-and-styles.md](formatting-and-styles.md) for styles.

## Read List Items and Remove Numbering

```csharp
using System;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument();
NumberingList list = document.NumberingLists.Add(ListTemplate.CreateNumbered());
for (int i = 0; i < 3; i++) document.Body.AddParagraph($"Item {i}").NumberingList = list;
DocumentFragment body = document.Body;
foreach (Paragraph paragraph in body.OfType<Paragraph>().Where(p => p.NumberingList != null)) {
    int levelIndex = paragraph.ListLevelIndex ?? 0;
    ListLevel level = paragraph.NumberingList.Template.Levels[levelIndex];
    Console.WriteLine($"Level {levelIndex} ({level.Format}): {paragraph.GetText().TrimEnd()}");
}
((Paragraph)body[1]).NumberingList = null;              // one paragraph leaves the list
Console.WriteLine(body.GetText());                      // 1.Item 0 / Item 1 / 2.Item 2
document.NumberingLists.Remove(list);                   // paragraphs lose numbering but keep the link
Console.WriteLine(((Paragraph)body[0]).NumberingList == list); // True
document.NumberingLists.Add(list);                      // numbering is back
```

- `Paragraph.GetText()` returns the text without the number; `body.GetText(body.GetRange(paragraph))` and `body.GetText()` include it (with no separator character).
- `NumberingList = null` removes the paragraph's own list; style numbering (if any) then applies. `NumberingDisabled = true` removes all numbering. The two are synchronized: assigning a list sets `NumberingDisabled` to `false`; `NumberingDisabled = true` sets `NumberingList` to `null`.
- `NumberingLists.Remove(list)`, `RemoveAt(index)`, `Clear()` remove lists; paragraphs and styles keep the reference but show no number until the list is added again.

## Gotchas

- Two lists from the **same** `ListTemplate` instance continue one numbering (3, 4, ...). Use `SetStartOverride(0, 1)` or a separate template to restart.
- `ListLevelIndex` is zero-based (0–8); `null` means level 0.
- "List Bullet"/"List Number" do not exist in a new document: add them with `BuiltInParagraphStyle.ListBullet`/`ListNumber`, and check the name first because `Add` throws if the style exists.
- Style-numbered paragraphs report `NumberingList == null`; check the style to detect them.
- Bullets need a symbol font matching the character (`·` with Symbol, `§` with Wingdings). For a plain Unicode bullet, set `DisplayFormat` and a regular font such as Arial.
- Editing `NumberingList.Template` in a loaded document can change several lists that share it; clone the template for a single list.
- Legacy `RichEditDocumentServer` list code: see [migration.md](migration.md).
