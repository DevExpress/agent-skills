# Interactive Form Fields

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create text boxes, check boxes, radio groups, combo boxes, list boxes, or signature fields
- Fill or read field values, make fields read-only, lock or flatten a filled form
- Find fields by name or predicate, group fields, format values
- Import or export form data (FDF, XFDF, XML, TXT)

## Field Architecture

A form field holds the data; a widget annotation shows it on a page.

**Pattern**: create the field → `document.getFields().add(field)` → create a widget for the field → `page.getAnnotations().add(widget)`.

A field without a widget is dropped on save. Field names must be unique: fields with the same name share one value (see [organize-pages.md](organize-pages.md#form-fields-with-the-same-name) for merged forms).

## Create a Form

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class CreateForm {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);
            page.addTextFragment("Name:", 50, 755);
            page.addTextFragment("Plan:", 50, 705);
            page.addTextFragment("I agree", 75, 655);

            TextBoxField name = new TextBoxField("Name");
            document.getFields().add(name);
            page.getAnnotations().add(new TextBoxWidgetAnnotation(name, new RectangleF(120, 750, 220, 20)));

            ComboBoxField plan = new ComboBoxField("Plan");
            plan.getItems().add(new ChoiceFieldItem("Basic"));
            plan.getItems().add(new ChoiceFieldItem("Pro"));
            plan.setValue("Basic");
            document.getFields().add(plan);
            page.getAnnotations().add(new ComboBoxWidgetAnnotation(plan, new RectangleF(120, 700, 120, 20)));

            CheckBoxField agree = new CheckBoxField("Agree");
            document.getFields().add(agree);
            page.getAnnotations().add(new CheckBoxWidgetAnnotation(agree, new RectangleF(50, 650, 15, 15)));

            RadioGroupField contact = new RadioGroupField("Contact");
            document.getFields().add(contact);
            page.getAnnotations().add(new RadioGroupItemWidgetAnnotation(contact, "Email", new RectangleF(50, 600, 15, 15)));
            page.getAnnotations().add(new RadioGroupItemWidgetAnnotation(contact, "Phone", new RectangleF(150, 600, 15, 15)));
            contact.setValue("Email");

            ListBoxField topics = new ListBoxField("Topics");
            topics.getItems().add(new ChoiceFieldItem("Billing"));
            topics.getItems().add(new ChoiceFieldItem("Support"));
            topics.setMultiSelect(true);
            document.getFields().add(topics);
            page.getAnnotations().add(new ListBoxWidgetAnnotation(topics, new RectangleF(50, 500, 120, 60)));

            SignatureField signature = new SignatureField("Signature1");
            document.getFields().add(signature);
            page.getAnnotations().add(new SignatureWidgetAnnotation(signature, new RectangleF(50, 400, 200, 60)));

            try (OutputStream output = Files.newOutputStream(Path.of("Form.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| Field | Widget | Value |
|---|---|---|
| `TextBoxField` | `TextBoxWidgetAnnotation` | `setValue(String)`; `setMultiline`, `setMaxLength` |
| `CheckBoxField` | `CheckBoxWidgetAnnotation` | `setChecked(boolean)` / `getChecked()` |
| `RadioGroupField` | `RadioGroupItemWidgetAnnotation(field, value, rect)` per button | `setValue(buttonValue)` |
| `ComboBoxField` | `ComboBoxWidgetAnnotation` | `getItems().add(...)`, `setValue(String)`, `setEditable` |
| `ListBoxField` | `ListBoxWidgetAnnotation` | `selectValue(String)`, `setSelected(index, true)`, `getSelectedValues()` |
| `SignatureField` | `SignatureWidgetAnnotation` | signed with `addSignature` ([digital-signatures.md](digital-signatures.md)) |

Widget appearance: `widget.setBackgroundColor(PdfColor)`, `setOutlineColor`, `setForeColor`, `setFont(TextFont)`, `setFontSize`, `setTextAlignment(FormFieldTextAlignment)`.

## Fill an Existing Form

Find fields by name, cast to the concrete type, and set the value:

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FillForm {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            if (document.getFields().findByName("Name") instanceof TextBoxField name)
                name.setValue("Jane Cooper");
            if (document.getFields().findByName("Plan") instanceof ComboBoxField plan)
                plan.setValue("Pro");
            if (document.getFields().findByName("Agree") instanceof CheckBoxField agree)
                agree.setChecked(true);                      // a check box takes setChecked, not setValue
            if (document.getFields().findByName("Contact") instanceof RadioGroupField contact)
                contact.setValue("Phone");

            try (OutputStream output = Files.newOutputStream(Path.of("form-filled.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

- `findByName` returns `null` if no field has that name. Field names are case-sensitive.
- A field inside a group is found by its full name only: `findByName("Person.FirstName")` works, `findByName("FirstName")` returns `null`. `toFlatIterable()` lists every field at every level (`getName()` returns the short name).
- To read values, export the data ([below](#import-and-export-form-data)) or use the typed getters (`CheckBoxField.getChecked()`, `ListBoxField.getSelectedValues()`). A field's widgets are found on the pages: `page.getAnnotations()` items that are `WidgetAnnotation` with `getFormField() == field`.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ListFields {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (FormField field : document.getFields().toFlatIterable())
                System.out.println(field.getName() + " (" + field.getClass().getSimpleName() + ")"
                        + (field.getReadOnly() ? " read-only" : ""));
            FormField first = document.getFields().find(f -> f.getName().startsWith("Na"));
            System.out.println("First match: " + (first == null ? "none" : first.getName()));
        }
    }
}
```

## Lock a Filled Form

Choose one:

| Goal | How |
|---|---|
| Keep the form, block edits in viewers | `field.setReadOnly(true)` for each field |
| Turn fields into plain page content | `document.flattenFormFields()` (cannot be undone; the answers stay visible as text) |
| Block edits with a password | `encrypt` with `ModificationPermissions` and `InteractivityPermissions` set to `NOT_ALLOWED` ([security.md](security.md)) |
| Lock with a signature | `signatureField.setLock(FieldLockInfo.createAll())` ([digital-signatures.md](digital-signatures.md)) |

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FlattenForm {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form-filled.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            document.flattenFormFields();                          // all fields
            // document.flattenFormFields(0);                      // fields on the first page
            // document.flattenFormFields("Name", "Plan");         // fields by name
            // document.flattenFormFields(f -> f.getReadOnly());   // fields that match a predicate

            try (OutputStream output = Files.newOutputStream(Path.of("form-flat.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

`document.flatten()` flattens form fields and annotations in one call. After flattening, `getFields()` is empty and the values are page text that `findText` finds.

## Import and Export Form Data

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FormData {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            try (InputStream data = Files.newInputStream(Path.of("FormData.xfdf"))) {
                document.importFormData(data, ExportDataFormat.XFDF);
            }
            try (OutputStream data = Files.newOutputStream(Path.of("Exported.xml"))) {
                document.exportFormData(data, ExportDataFormat.XML);
            }
            try (OutputStream output = Files.newOutputStream(Path.of("form-imported.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

Formats: `ExportDataFormat.FDF`, `XFDF`, `XML`, `TXT`.

## Group Fields

```java
TextBoxField first = new TextBoxField("FirstName");
TextBoxField last = new TextBoxField("LastName");
GroupField person = new GroupField("Person");
person.getKids().add(first);
person.getKids().add(last);
document.getFields().add(person);
// Add widgets for first and last to a page as usual.
GroupField parent = document.getFields().findParent(first);
```

## Format Values

```java
TextBoxField date = new TextBoxField("Date");
date.setValueFormat(FormFieldValueFormat.createDateTimeFormat("dd.mm.yyyy"));
TextBoxField amount = new TextBoxField("Amount");
amount.setValueFormat(FormFieldValueFormat.createNumberFormat(2, FormFieldNumberSeparatorStyle.COMMA_DOT));
```

Other factories: `createPercentFormat`, `createTimeFormat`, `createSpecialFormat(FormFieldSpecialFormatType)`. Formats are JavaScript actions that PDF viewers run; they do not change the stored value.
