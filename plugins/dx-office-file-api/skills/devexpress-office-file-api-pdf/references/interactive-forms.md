# Interactive Forms — DevExpress PDF Document API

PDF interactive forms (AcroForms) contain fillable fields that users can complete in a PDF viewer. The PDF Document API supports creating, reading, modifying, and flattening AcroForm fields including text boxes, check boxes, combo boxes, list boxes, radio groups, and signature fields.

## When to Use This Reference

Use this when you need to:
- Create new AcroForm fields in a PDF document
- Read or write field values in an existing form
- Change field appearance (font, color, border, background)
- Flatten a form (bake field content into page content, making it non-editable)
- Check for form field name collisions before adding fields
- Import or export AcroForm data (FDF, XFDF)

## Key Classes and Types

| Class | Purpose |
|-------|---------|
| `PdfAcroFormField` | Base class for all field types; factory methods (`CreateTextBox`, etc.) |
| `PdfAcroFormTextBoxField` | Text input field |
| `PdfAcroFormCheckBoxField` | Single check box |
| `PdfAcroFormComboBoxField` | Drop-down list |
| `PdfAcroFormListBoxField` | Scrollable list |
| `PdfAcroFormRadioGroupField` | Group of radio buttons |
| `PdfAcroFormSignatureField` | Digital signature field |
| `PdfAcroFormGroupField` | Logical group for organizing fields |
| `PdfDocumentFacade` | High-level document accessor — no direct inner-model access |
| `PdfAcroFormFacade` | Obtained via `PdfDocumentFacade.AcroForm` — read/write field properties |
| `PdfTextFormFieldFacade` | Properties of a text form field |
| `PdfGraphicsAcroFormTextBoxField` | Text box field created via the Graphics API |
| `PdfGraphicsAcroFormRadioGroupField` | Radio group field created via the Graphics API |

## Create Form Fields (Document Model API)

Use `PdfAcroFormField` factory methods to build fields, then add them with `PdfDocumentProcessor.AddFormFields`.

```csharp
using DevExpress.Pdf;
using System.Drawing;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("form_template.pdf");

    // Create a text box
    // PdfRectangle(left, bottom, right, top) in the page coordinate system
    PdfAcroFormTextBoxField textBox = PdfAcroFormField.CreateTextBox(
        "FullName", 1, new PdfRectangle(100, 650, 400, 675));
    textBox.Text = "Jane Doe";

    // Create a check box
    PdfAcroFormCheckBoxField checkBox = PdfAcroFormField.CreateCheckBox(
        "Agree", 1, new PdfRectangle(100, 620, 120, 640));
    checkBox.IsChecked = true;

    // Create a combo box: AddValue(displayValue, exportValue)
    PdfAcroFormComboBoxField comboBox = PdfAcroFormField.CreateComboBox(
        "Country", 1, new PdfRectangle(100, 590, 300, 610));
    comboBox.AddValue("United States", "US");
    comboBox.AddValue("United Kingdom", "UK");
    comboBox.SelectValue("US");

    // Create a radio group
    PdfAcroFormRadioGroupField radioGroup = PdfAcroFormField.CreateRadioGroup(
        "Gender", 1);
    radioGroup.AddButton("Male",   new PdfRectangle(100, 560, 120, 580));
    radioGroup.AddButton("Female", new PdfRectangle(180, 560, 200, 580));
    radioGroup.SelectedIndex = 0;

    // Add all fields
    processor.AddFormFields(new PdfAcroFormField[]
        { textBox, checkBox, comboBox, radioGroup });
    processor.SaveDocument("filled_form.pdf");
}
```

## Create Form Fields (Graphics API)

Use the Graphics API to create fields as part of a new document workflow.

```csharp
using DevExpress.Pdf;
using System.Drawing;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.CreateEmptyDocument("form.pdf");

    using (PdfGraphics graphics = processor.CreateGraphicsPageSystem())
    {
        // Text box
        var textBox = new PdfGraphicsAcroFormTextBoxField("CustomerName",
            new RectangleF(50, 50, 300, 30));
        textBox.Text = "Enter name here";
        textBox.Appearance.FontSize = 12;
        textBox.Appearance.BackgroundColor = Color.AliceBlue;
        graphics.AddFormField(textBox);

        // Radio group
        var radioGroup = new PdfGraphicsAcroFormRadioGroupField("Priority");
        radioGroup.AddButton("Low",    new RectangleF(50, 100, 20, 20));
        radioGroup.AddButton("Medium", new RectangleF(50, 130, 20, 20));
        radioGroup.AddButton("High",   new RectangleF(50, 160, 20, 20));
        radioGroup.SelectedIndex = 1;
        graphics.AddFormField(radioGroup);

        processor.RenderNewPage(PdfPaperSize.Letter, graphics);
    }
}
```

## Read and Modify Existing Field Values

Use `PdfDocumentFacade` and `PdfAcroFormFacade` to access field properties without accessing the inner document model.

Each typed getter (`GetTextFormField`, `GetComboBoxFormField`, `GetCheckBoxFormField`, ...) returns `null` when the field has another type, so a wrong guess silently leaves the field empty (all getters throw `KeyNotFoundException` when no field has that name). Check the field types first, or get the field with `GetFormField` and switch on its facade type:

```csharp
PdfAcroFormFacade acroForm = processor.DocumentFacade.AcroForm;

// List the fields and their types
foreach (PdfFormFieldFacade field in acroForm.GetFields())
    Console.WriteLine($"{field.FullName}: {field.Type}");   // Text, ComboBox, CheckBox, RadioGroup, ...

// Set a value whatever the field type is
void SetValue(string name, string value)
{
    switch (acroForm.GetFormField(name))
    {
        case PdfTextFormFieldFacade text: text.Value = value; break;
        case PdfComboBoxFormFieldFacade combo: combo.Value = value; break;
        case PdfFormFieldFacade other: throw new NotSupportedException($"'{name}' is a {other.Type} field.");
    }
}
```

```csharp
using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("FormDemo.pdf");
    PdfDocumentFacade facade = processor.DocumentFacade;
    PdfAcroFormFacade acroForm = facade.AcroForm;

    // Get all field names
    IEnumerable<string> names = acroForm.GetNames();

    // A typed getter returns null when the field has another type: fail instead of skipping the value
    // Set a text field
    PdfTextFormFieldFacade visaField = acroForm.GetTextFormField("VisaNo")
        ?? throw new InvalidOperationException("'VisaNo' is not a text field.");
    visaField.Value = "A1234567";
    visaField.MaxLength = 8;
    visaField.InputType = PdfTextFieldInputType.Comb;  // equal-spaced characters

    // Set a check box
    PdfCheckBoxFormFieldFacade agreeBox = acroForm.GetCheckBoxFormField("AgreeToTerms")
        ?? throw new InvalidOperationException("'AgreeToTerms' is not a check box.");
    agreeBox.IsChecked = true;

    // Set a combo box: Value is the export value of the selected item
    PdfComboBoxFormFieldFacade countryField = acroForm.GetComboBoxFormField("Country")
        ?? throw new InvalidOperationException("'Country' is not a combo box.");
    countryField.Value = countryField.Items[1].Value;

    processor.SaveDocument("filled.pdf");
}
```

## Flatten a Form

Flattening converts all form fields into static page content (non-editable).

```csharp
using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("form.pdf");

    // Flatten all form fields (converts fields to static content)
    processor.FlattenForm();

    processor.SaveDocument("flattened.pdf");
}
```

## Check for Name Collisions

Before adding fields to an existing document, verify name uniqueness:

```csharp
var newFields = new List<PdfAcroFormField> { textBox, radioGroup };

IList<PdfAcroFormFieldNameCollision> collisions =
    processor.CheckFormFieldNameCollisions(newFields);

foreach (var collision in collisions)
{
    // Rename the conflicting field to a GUID
    while (collision.ForbiddenNames.Contains(collision.Field.Name))
        collision.Field.Name = Guid.NewGuid().ToString();
}

processor.AddFormFields(newFields);
processor.SaveDocument("Result.pdf");
```

## Configuration Options

| Property | Description |
|----------|-------------|
| `PdfAcroFormTextBoxField.Text` | Current text value |
| `PdfAcroFormTextBoxField.MaxLength` | Maximum number of characters |
| `PdfAcroFormCheckBoxField.IsChecked` | Checked state |
| `PdfAcroFormComboBoxField.AddValue(display, export)` / `SelectValue(export)` | Add items / select an item by its export value |
| `PdfAcroFormRadioGroupField.SelectedIndex` | Selected button (0-based) |
| `PdfGraphicsAcroFormField.Appearance.FontSize` | Field text font size |
| `PdfGraphicsAcroFormField.Appearance.BackgroundColor` | Field background fill color |
| `PdfGraphicsAcroFormBorderAppearance.Color` | Border stroke color |
| `PdfGraphicsAcroFormBorderAppearance.Width` | Border width |
| `PdfTextFieldInputType.Comb` | Equal-spaced character boxes (like a postal code field) |

## Troubleshooting

- **Field does not appear in viewer**: Ensure `AddFormFields` is called and `SaveDocument` is called after. Verify page number (1-based) is correct.
- **Field name collision exception**: Use `CheckFormFieldNameCollisions` before `AddFormFields`, and rename conflicting fields.
- **Combo box has no items**: Add items with `comboBox.AddValue(...)` before you call `AddFormFields`. For an existing field, read the items from `PdfComboBoxFormFieldFacade.Items`.
- **Flattened document still shows fields**: Ensure `processor.FlattenForm()` is called on the `PdfDocumentProcessor` instance, not on individual field facades.
- **Signature field not visible**: Signature fields require a visual bounds rectangle (`SignatureBounds`). See [document-security.md](document-security.md) for digital signature field setup.
