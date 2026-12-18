# Troubleshooting — DevExpress ExpressEditors (VCL)

Symptoms, causes, and fixes for editor build and run-time problems.

## When You Need This

- Fix an editor that ignores its style, shows no images or data, or loses a value
- Fix an undeclared identifier or a C++ linker error for an editor

| Symptom | Cause | Solution |
|---|---|---|
| Editor ignores skin/style | Not associated with the controller | `Editor.Style.StyleController := cxEditStyleController1` |
| Combo/image combo shows no images | Image list not assigned | Assign `Properties.Images` |
| `E2003 Undeclared identifier` for an editor/enum | Unit missing | Add the unit from the catalog (enums such as `cbsChecked` may live in another unit) |
| C++ linker error (unresolved external) | Missing `#pragma link` | Add `#pragma link "<Unit>"` |
| Data-aware editor shows nothing | `DataSource` or `DataField` not set, dataset inactive | Set both `DataBinding` properties; open the dataset |
| Value set on a `TcxDB*` editor in code is lost on `Post` | Editor value is not reliably written to the field | Write the field: `DataSet.FieldByName('X').Value := ...` |
| `OnValidate` does not fire | Runs only for user edits on exit/Enter, not for code assignments | Call `Editor.ValidateEdit(False)` (e.g. on Save) |
