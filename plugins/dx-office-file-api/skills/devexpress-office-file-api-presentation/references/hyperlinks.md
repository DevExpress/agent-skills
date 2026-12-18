# Hyperlinks and Action Buttons — DevExpress Presentation API

Add, read, and remove hyperlinks on shapes and text runs: links to web pages and email addresses, jumps to another slide, and slide show navigation (next, previous, first, last slide, end show).

## When to Use This Reference

Use this when you need to:
- Make a shape clickable (open a web page, send an email, go to another slide)
- Add a hyperlink to part of the text in a shape (a text run)
- Add navigation buttons (Home / Previous / Next) or a "Back to agenda" link to slides
- Read existing hyperlinks and their targets from a loaded presentation
- Remove hyperlinks from shapes or text

## Key Classes and Types

| Class/Member | Namespace | Purpose |
|---|---|---|
| `OfficeHyperlink` | `DevExpress.Docs.Office` | Hyperlink object: `Action` (what happens on click) and `ToolTip` |
| `ShapeBase.Hyperlink` | `DevExpress.Docs.Presentation` | Hyperlink of a shape (any shape on a slide, including pictures and charts) |
| `TextProperties.Hyperlink` | `DevExpress.Docs.Office` | Hyperlink of a text run |
| `HyperlinkAction` | `DevExpress.Docs.Presentation` | Static factory: `CreateUri`, `CreateEmail`, `CreateSlideJump`, and the `NextSlide`, `PreviousSlide`, `FirstSlide`, `LastSlide`, `LastViewedSlide`, `EndShow` fields |
| `HyperlinkTargetFrame` | `DevExpress.Docs.Office` | Target frame constants for URI links: `Blank`, `Self`, `Parent`, `Top` |
| `UriHyperlinkAction` | `DevExpress.Docs.Office` | Read-side action type for web and email links: `Uri`, `TargetFrame` |
| `SlideHyperlinkAction` | `DevExpress.Docs.Presentation` | Read-side action type for a jump to a slide: `TargetSlide` |
| `SlideShowHyperlinkAction` | `DevExpress.Docs.Presentation` | Read-side action type for slide show navigation: `Jump` (`SlideShowJump` enum: `Next`, `Previous`, `First`, `Last`, `LastViewed`, `EndShow`) |
| `UnsupportedHyperlinkAction` | `DevExpress.Docs.Office` | An action the API does not recognize (for example, run a macro or program): `RawAction`, `RawTarget`. Kept on save. |

**Rules:**
- Create actions only through the `HyperlinkAction` factory members. The action classes (`UriHyperlinkAction`, `SlideHyperlinkAction`, `SlideShowHyperlinkAction`) have no public constructors — use them only to read existing hyperlinks.
- Wrap the action in `new OfficeHyperlink(action)` and assign it to `ShapeBase.Hyperlink` (shape) or `TextProperties.Hyperlink` (text run).
- Set the `Hyperlink` property to `null` to remove a hyperlink.
- Hyperlinks act when a user clicks the shape or text in slide show mode.

## Add a Hyperlink to a Shape

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

using Presentation presentation = new Presentation(File.ReadAllBytes("Document.pptx"));
Slide slide = presentation.Slides[0];

// Open a web page in a new browser window
Shape webLink = new Shape(ShapeType.Rectangle, 300, 1500, 1800, 600) {
    TextArea = new TextArea("DevExpress website"),
    Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateUri("https://www.devexpress.com/", HyperlinkTargetFrame.Blank)) {
        ToolTip = "Open the DevExpress website"
    }
};
slide.Shapes.Add(webLink);

// Compose an email (address and optional subject)
Shape emailLink = new Shape(ShapeType.Rectangle, 2400, 1500, 1800, 600) {
    TextArea = new TextArea("Send feedback"),
    Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateEmail("support@example.com", "Presentation feedback"))
};
slide.Shapes.Add(emailLink);

using FileStream outputStream = File.Create("output.pptx");
presentation.Save(outputStream);
```

## Link to Another Slide

`HyperlinkAction.CreateSlideJump(slide)` jumps to a specific slide. Pass a `Slide` that belongs to the same presentation.

```csharp
// Add a "Back to agenda" link to every slide except the agenda slide itself
Slide agendaSlide = presentation.Slides[1];
foreach (Slide s in presentation.Slides) {
    if (s == agendaSlide)
        continue;
    s.Shapes.Add(new Shape(ShapeType.Rectangle, 100, 100, 1200, 250) {
        TextArea = new TextArea("Back to agenda"),
        Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateSlideJump(agendaSlide))
    });
}
```

## Add Slide Show Navigation Buttons

Use the `ActionButton*` shape types together with the slide show navigation actions:

```csharp
Slide firstSlide = presentation.Slides[0];
const float size = 300, gap = 50;
float top = presentation.SlideSize.Height - size - gap;
float left = presentation.SlideSize.Width - 3 * (size + gap);

foreach (Slide s in presentation.Slides) {
    // Go to the first slide
    s.Shapes.Add(new Shape(ShapeType.ActionButtonHome, left, top, size, size) {
        Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateSlideJump(firstSlide))
    });
    // Go to the previous / next slide during a slide show
    s.Shapes.Add(new Shape(ShapeType.ActionButtonBackPrevious, left + size + gap, top, size, size) {
        Hyperlink = new OfficeHyperlink(HyperlinkAction.PreviousSlide)
    });
    s.Shapes.Add(new Shape(ShapeType.ActionButtonForwardNext, left + 2 * (size + gap), top, size, size) {
        Hyperlink = new OfficeHyperlink(HyperlinkAction.NextSlide)
    });
}
```

Other navigation actions: `HyperlinkAction.FirstSlide`, `HyperlinkAction.LastSlide`, `HyperlinkAction.LastViewedSlide`, `HyperlinkAction.EndShow`.

## Add a Hyperlink to Text

Set `TextProperties.Hyperlink` on the run that should be clickable. Other runs in the paragraph stay plain text.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

Slide lastSlide = presentation.Slides[presentation.Slides.Count - 1];

TextParagraph paragraph = new TextParagraph();
paragraph.Runs.Add(new TextRun("Read the "));
// Open a web page
paragraph.Runs.Add(new TextRun("documentation", new TextProperties {
    Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateUri("https://docs.devexpress.com/")) {
        ToolTip = "Open the DevExpress documentation"
    }
}));
paragraph.Runs.Add(new TextRun(" or go to the "));
// Jump to the last slide
paragraph.Runs.Add(new TextRun("summary slide", new TextProperties {
    Hyperlink = new OfficeHyperlink(HyperlinkAction.CreateSlideJump(lastSlide))
}));
paragraph.Runs.Add(new TextRun("."));

TextArea textArea = new TextArea();
textArea.Paragraphs.Clear();
textArea.Paragraphs.Add(paragraph);
presentation.Slides[0].Shapes.Add(new Shape(ShapeType.Rectangle, 300, 1500, 4800, 600) {
    TextArea = textArea
});
```

## Read Hyperlinks

When the API loads a presentation, `OfficeHyperlink.Action` gets an object of the matching action type. Use pattern matching to find out what a hyperlink does:

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

using FileStream inputStream = File.OpenRead("Document.pptx");
using Presentation presentation = new Presentation(inputStream);

foreach (Slide slide in presentation.Slides) {
    foreach (ShapeBase shape in slide.Shapes) {
        if (shape.Hyperlink == null)
            continue;
        string description = shape.Hyperlink.Action switch {
            UriHyperlinkAction uri => $"Open {uri.Uri}",          // web page or mailto: link
            SlideHyperlinkAction jump => $"Go to slide {presentation.Slides.IndexOf(jump.TargetSlide) + 1}",
            SlideShowHyperlinkAction show => $"Slide show navigation: {show.Jump}",
            UnsupportedHyperlinkAction other => $"Unsupported action: {other.RawAction} {other.RawTarget}",
            _ => "Unknown action"
        };
        Console.WriteLine($"Slide {presentation.Slides.IndexOf(slide) + 1}, {shape.Name}: {description}");
    }
}
```

Text run hyperlinks are on `TextRun.TextProperties.Hyperlink`:

```csharp
foreach (ShapeBase item in slide.Shapes) {
    if (item is not Shape shape || shape.TextArea == null)
        continue;
    foreach (TextParagraph paragraph in shape.TextArea.Paragraphs)
        foreach (TextRun run in paragraph.Runs.OfType<TextRun>())
            if (run.TextProperties?.Hyperlink?.Action is UriHyperlinkAction uri)
                Console.WriteLine($"'{run.Text}' -> {uri.Uri}");
}
```

## Remove Hyperlinks

Set `Hyperlink = null` on a shape (`ShapeBase.Hyperlink`) or a text run (`TextProperties.Hyperlink`). To remove every hyperlink in a presentation, walk all shape collections recursively: slide shapes, group shape children, table cells, and the shapes of slide masters and layouts.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

foreach (Slide s in presentation.Slides)
    HyperlinkCleaner.Clear(s.Shapes);
foreach (SlideMaster m in presentation.SlideMasters) {
    HyperlinkCleaner.Clear(m.Shapes);
    foreach (SlideLayout layout in m.Layouts)
        HyperlinkCleaner.Clear(layout.Shapes);
}

static class HyperlinkCleaner {
    public static void Clear(IEnumerable<ShapeBase> shapes) {
        foreach (ShapeBase item in shapes) {
            item.Hyperlink = null;                       // shape click action
            switch (item) {
                case GroupShape group:
                    Clear(group.Shapes);                 // shapes inside a group
                    break;
                case Table table:
                    for (int r = 0; r < table.Rows.Count; r++)
                        for (int c = 0; c < table.Columns.Count; c++)
                            Clear(table[r, c].TextArea);
                    break;
                case Shape shape:
                    Clear(shape.TextArea);
                    break;
            }
        }
    }
    // OfficeTextArea is the base of shape TextArea and table CellTextArea
    static void Clear(OfficeTextArea textArea) {
        if (textArea == null)
            return;
        foreach (TextParagraph paragraph in textArea.Paragraphs)
            foreach (TextRun run in paragraph.Runs.OfType<TextRun>())
                if (run.TextProperties?.Hyperlink != null)
                    run.TextProperties.Hyperlink = null;   // text run hyperlink
    }
}
```

To drop restricted hyperlinks while loading an untrusted file, use `PresentationSecurityLoadingOptions.RestrictedHyperlinkRemovalMode` — see [secure-processing.md](secure-processing.md).

## Troubleshooting

| Symptom | Cause | Solution |
|---------|-------|----------|
| Compile error: no constructor for `UriHyperlinkAction` / `SlideHyperlinkAction` / `SlideShowHyperlinkAction` | These action classes have no public constructors | Create actions with `HyperlinkAction.CreateUri`, `CreateEmail`, `CreateSlideJump`, or the `HyperlinkAction.NextSlide`-style fields |
| `CS0246`: `OfficeHyperlink` / `HyperlinkTargetFrame` / `UriHyperlinkAction` not found | Missing namespace | Add `using DevExpress.Docs.Office;` (`HyperlinkAction`, `SlideHyperlinkAction`, and `SlideShowHyperlinkAction` are in `DevExpress.Docs.Presentation`) |
| Clicking the shape in the PowerPoint editor does nothing | Hyperlinks act in slide show mode | Start the slide show to test the link |
