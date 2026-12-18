# Speaker Notes and Document Properties

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add speaker notes to a slide, read them, change their text or format, or remove them
- Set up the notes master (header, footer, background, text format shared by all notes pages)
- Read or write built-in metadata (title, author, company, keywords, ...)
- Add, read, or remove custom document properties (string, number, date, boolean)

## Speaker Notes Model
| Object | Get / set | Content |
|---|---|---|
| `NotesSlide` | `slide.getNotes()` / `slide.setNotes(NotesSlide)` | Notes of one slide; text in `getTextArea()` (`com.devexpress.docs.office.TextArea`) |
| `NotesMaster` | `presentation.getNotesMaster()` / `setNotesMaster(NotesMaster)` | Shared layout, placeholders, background, and text style of all notes pages |

- `slide.getNotes()` is `null` when the slide has no notes.
- **A `new Presentation()` has no notes master** (`getNotesMaster()` returns `null`). The API creates a default one when you assign the first `NotesSlide`; its placeholders are header, date, slide image, notes body, footer, and slide number.
- A new `NotesSlide` contains three shapes: slide image, notes body (`PlaceholderType.BODY`), and slide number placeholders. `notes.getTextArea()` is the body text; `notes.getActualNotesPlaceholder()` returns the body shape.

## Add, Read, Change, and Remove Notes
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class SpeakerNotes {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            // Add notes to every slide that has none.
            int number = 1;
            for (Slide slide : presentation.getSlides()) {
                if (slide.getNotes() == null) {
                    NotesSlide notes = new NotesSlide("notes-" + number);
                    notes.getTextArea().setText("Talking points for slide " + number + ".\rKeep it under two minutes.");
                    slide.setNotes(notes);
                }
                number++;
            }

            // Read notes.
            for (Slide slide : presentation.getSlides()) {
                NotesSlide notes = slide.getNotes();
                System.out.println(notes == null ? "(no notes)" : notes.getTextArea().getText().replace('\r', '\n'));
            }

            // Change the notes of the first slide.
            presentation.getSlides().get(0).getNotes().getTextArea().setText("Updated talking points.");

            // Remove the notes of the last slide.
            presentation.getSlides().get(presentation.getSlides().size() - 1).setNotes(null);

            try (OutputStream output = Files.newOutputStream(Path.of("with-notes.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```
- **Paragraph separator in `setText`/`getText` is `"\r"`**. `"\n"` does not start a paragraph (it stays inside the run), and `"\r\n"` leaves a stray `\n` at the start of the next paragraph. Split read text with `split("\r")`.
- `setNotes(...)` on a slide that already has notes replaces them. `setNotes(null)` removes them.
- Remove notes from all slides:
```java
for (Slide s : presentation.getSlides()) {
    if (s.getNotes() != null) s.setNotes(null);
}
```
- `presentation.findText(...)`/`replaceText(...)` also search speaker notes; see [merge-extract.md](merge-extract.md#search-and-replace-text).

## Format One Notes Page
Changes to a `NotesSlide` affect only that slide.
```java
NotesSlide notes = new NotesSlide("slide1-notes");
notes.getTextArea().setText("Key points and additional context for the presenter.");
slide.setNotes(notes);

TextParagraphProperties paragraphProperties = new TextParagraphProperties();
paragraphProperties.getTextProperties().setBold(true);
paragraphProperties.getTextProperties().setFontSize(14f);   // points

notes.getTextArea().setLevel1ParagraphProperties(paragraphProperties); // all level-1 paragraphs
notes.getTextArea().getParagraphs().add("A second paragraph.");
```
`TextArea` members for notes: `getText`/`setText`, `getParagraphs()` (each `TextParagraph` has `getRuns()`, `getProperties()`), `setLevel1ParagraphProperties` ... `setLevel9ParagraphProperties`. PowerPoint ignores `setParagraphProperties`. Viewers interpret default character formatting differently; set font and size explicitly when the look matters.

## Notes Master
Create the notes master before the first notes if you want shared settings, or edit the one the API created.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;
import java.io.*;
import java.nio.file.*;

public class NotesMasterSetup {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            if (presentation.getNotesMaster() == null)
                presentation.setNotesMaster(new NotesMaster("notesMaster"));
            NotesMaster notesMaster = presentation.getNotesMaster();

            notesMaster.getActualHeaderPlaceholder().getTextArea().setText("Generated by DevExpress Presentation API for Java");
            notesMaster.getActualFooterPlaceholder().getTextArea().setText("2026");

            TextParagraphProperties pp = new TextParagraphProperties();
            pp.getTextProperties().setFontSize(12f);
            pp.getTextProperties().setFill(new SolidFill(Color.getGray()));
            notesMaster.getActualHeaderPlaceholder().getTextArea().setLevel1ParagraphProperties(pp);
            notesMaster.getActualNotesPlaceholder().getTextArea().setLevel1ParagraphProperties(pp);

            notesMaster.setBackground(new CustomSlideBackground(new SolidFill(Color.getLightCyan())));

            NotesSlide notes = new NotesSlide("notes-slide-1");
            notes.getTextArea().setText("Key points and additional context for the presenter.");
            presentation.getSlides().get(0).setNotes(notes);   // inherits the master settings

            try (OutputStream output = Files.newOutputStream(Path.of("notes-master.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

| Placeholder getter | Available on | Returns |
|---|---|---|
| `getActualNotesPlaceholder()` | `SlideBase` (master and notes slide) | Notes body shape |
| `getActualHeaderPlaceholder()` | `NotesMaster`, `NotesSlide` | Header shape |
| `getActualFooterPlaceholder()` | `SlideBase` | Footer shape |
| `getActualDateTimePlaceholder()` | `SlideBase` | Date and time shape |
| `getActualSlideNumberPlaceholder()` | `SlideBase` | Slide number shape |

Each returns a `com.devexpress.docs.presentation.Shape` (or `null` if the placeholder does not exist). Other `NotesMaster` members: `get/setTextStyle(TextStyle)` (default text style of notes), `getTheme`/`setTheme`, `getColorMap`/`setColorMap`, `getShapes()`. Whether the header, footer, date, and slide number show on notes pages is controlled by the presentation's header/footer settings (see [slides.md](slides.md#headers-and-footers)).

## Built-In Document Properties
`presentation.getDocumentProperties()` returns `DocumentProperties`. Getters and setters are Java-style (`getTitle()`/`setTitle(...)`).
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class BuiltInProperties {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            DocumentProperties properties = presentation.getDocumentProperties();
            properties.setAuthor("Jane Doe");
            properties.setTitle("Innovating for the Future: Trends in Sustainable Technology");
            properties.setSubject("Sustainability");
            properties.setCompany("GreenTech Solutions Inc.");
            properties.setManager("John Smith");
            properties.setKeywords("Sustainability, Green Technology, Innovation");
            properties.setCategory("Strategy");
            properties.setContentStatus("Draft");

            System.out.println("Slides: " + properties.getSlides()
                    + ", hidden: " + properties.getHiddenSlides()
                    + ", notes: " + properties.getNotes()
                    + ", format: " + properties.getPresentationFormat()
                    + ", created: " + properties.getCreated());

            try (OutputStream output = Files.newOutputStream(Path.of("with-properties.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

| Property | Type | Notes |
|---|---|---|
| `Title`, `Subject`, `Author`, `Keywords`, `Description`, `Category`, `ContentStatus`, `DocumentRevision`, `DocumentVersion` | `String` | Read/write; empty string (not `null`) when not set |
| `Company`, `Manager` | `String` | Read/write (app properties) |
| `Application`, `Version` | `String` | Set by the API for a new presentation (`DevExpress Office File API/26.2.0.0`, `26.2`); writable |
| `LastModifiedBy` | `String` | Read/write; the API keeps the value on save |
| `Created` | `java.time.Instant` | New presentation: today's date at 00:00 local time; writable and kept on save |
| `Modified` | `Instant` | **Overwritten with the current time on every save**; a value you set is lost |
| `Printed` | `Instant` | `0001-01-01T00:00:00Z` when never printed (not `null`) |
| `Security` | `DocumentSecurityType` | Read-only: `NONE`, `PASSWORD`, `READONLY_RECOMMENDED`, `READONLY_ENFORCED`, `LOCKED` |
| `Slides`, `HiddenSlides`, `Notes` | `int` | Read-only; calculated from the current slides (`HiddenSlides` counts `slide.setVisible(false)`) |
| `PresentationFormat` | `String` | Read-only, from the slide size (for example `Widescreen`) |

## Custom Document Properties
`getCustomProperties()` returns `IDocumentCustomPropertyDictionary`, a `java.util.Map<String, DocumentCustomProperty>`. Wrap each value in `DocumentCustomProperty`; constructors take `String`, `boolean`, `int`, `double`, `java.math.BigDecimal`, or `java.time.Instant`.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.math.BigDecimal;
import java.nio.file.*;
import java.time.Instant;
import java.util.Map;

public class CustomProperties {
    public static void main(String[] args) throws Exception {
        byte[] saved;
        try (Presentation presentation = new Presentation()) {
            IDocumentCustomPropertyDictionary custom = presentation.getDocumentProperties().getCustomProperties();
            custom.put("Project", new DocumentCustomProperty("Apollo"));
            custom.put("Approved", new DocumentCustomProperty(true));
            custom.put("Review Date", new DocumentCustomProperty(Instant.parse("2026-03-15T10:00:00Z")));
            custom.put("Revision Count", new DocumentCustomProperty(5));
            custom.put("Completion", new DocumentCustomProperty(0.75));
            custom.put("Budget", new DocumentCustomProperty(new BigDecimal("12500.50")));
            custom.remove("Completion");
            saved = presentation.save();
        }

        try (Presentation presentation = new Presentation(saved)) {
            for (Map.Entry<String, DocumentCustomProperty> e : presentation.getDocumentProperties().getCustomProperties().entrySet()) {
                DocumentCustomProperty p = e.getValue();
                System.out.println(e.getKey() + " (" + p.getType() + ") = " + p.getValue());
            }
            DocumentCustomProperty revisions = presentation.getDocumentProperties().getCustomProperties().get("Revision Count");
            if (revisions != null && revisions.getType() == DocumentCustomPropertyValueType.INTEGER)
                System.out.println("Revisions: " + revisions.toIntValue());
        }
    }
}
```
- `getType()` returns `DocumentCustomPropertyValueType`: `STRING`, `BOOLEAN`, `INTEGER`, `DOUBLE`, `DECIMAL`, `DATE_TIME`.
- Typed readers: `toStringValue()`, `toBooleanValue()`, `toIntValue()`, `toDoubleValue()`, `toDecimalValue()`, `toDateTimeValue()` (returns `Instant`). `getValue()` returns the boxed value (`String`, `Boolean`, `Integer`, `Double`, `BigDecimal`, `Instant`).
- `get(name)` returns `null` for a missing property. Use `remove(name)` to delete one and `clear()` to delete all.

## API Reference
| Type | Key members |
|---|---|
| `Slide` | `getNotes()`, `setNotes(NotesSlide)` |
| `NotesSlide` | `NotesSlide()`, `NotesSlide(String name)`, `getTextArea()`, `getActualNotesPlaceholder()`, `getActualHeaderPlaceholder()`, `getShapes()`, `setThemeOverride`, `setColorMapOverride` |
| `NotesMaster` | `NotesMaster()`, `NotesMaster(String name)`, `getActualHeaderPlaceholder()`, `getActualNotesPlaceholder()`, `getActualFooterPlaceholder()`, `getActualDateTimePlaceholder()`, `getActualSlideNumberPlaceholder()`, `setBackground(SlideBackground)`, `get/setTextStyle` |
| `Presentation` | `getNotesMaster()`, `setNotesMaster(NotesMaster)`, `getDocumentProperties()` |
| `DocumentProperties` | built-in getters/setters above, `getCustomProperties()` |
| `DocumentCustomProperty` | constructors per type, `getType()`, `getValue()`, `toXxxValue()` |
