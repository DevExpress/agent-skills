# In-Place Editor Catalog — DevExpress ExpressEditors (VCL)

This is the complete map of DevExpress ExpressEditors **in-place editors** (editors you can host inside
container controls such as the Data Grid, Tree List, and Vertical Grid). For each editor it lists the
**unit** to add to the `uses` clause (or `#include`), the editor class, the **PropertiesClass**
you assign to a column/row to use it as an in-place editor, and the **repository item** class and unit
for a `TcxEditRepository`.

> `TcxRichEdit` (`cxRichEdit`, `TcxRichEditProperties`; repository item `TcxEditRepositoryRichItem` in
> `cxExtEditRepositoryItems`) is also usable in place — see
> [rich-edit.md](rich-edit.md).

## When to Use This Reference

Use this when you need to:
- Find the exact **unit** and **class** for any ExpressEditors in-place editor
- Assign a specific editor to a Data Grid / Tree List / Vertical Grid column
- Pick the right repository item type (`TcxEditRepositoryItem` descendant) for shared settings

## How to Assign an In-Place Editor

Set the column's `PropertiesClass` to the editor's properties class, then configure the returned
`Properties` object.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxSpinEdit;  // the unit that declares the chosen editor / its Properties class

var
  AProperties: TcxSpinEditProperties;
begin
  cxGrid1DBTableView1Quantity.PropertiesClass := TcxSpinEditProperties;
  AProperties := cxGrid1DBTableView1Quantity.Properties as TcxSpinEditProperties;
  // ... configure AProperties ...
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"  // the unit that declares the chosen editor / its Properties class

TcxSpinEditProperties *AProperties;
cxGrid1DBTableView1Quantity->PropertiesClass = __classid(TcxSpinEditProperties);
AProperties = static_cast<TcxSpinEditProperties*>(cxGrid1DBTableView1Quantity->Properties);
// ... configure AProperties ...
```

***

## Complete In-Place Editor Table

| In-Place Editor | Unit | PropertiesClass | Repository item | Repository item unit | Description |
|---|---|---|---|---|---|
| `TdxBarCode` | `dxBarCode` | `TdxBarCodeProperties` | `TcxEditRepositoryBarCodeItem` | `cxEditRepositoryItems` | A barcode control without user input functionality. |
| `TcxBlobEdit` | `cxBlobEdit` | `TcxBlobEditProperties` | `TcxEditRepositoryBlobItem` | `cxEditRepositoryItems` | A Binary Large Object (BLOB) editor. |
| `TcxButtonEdit` † | `cxButtonEdit` | `TcxButtonEditProperties` | `TcxEditRepositoryButtonItem` | `cxEditRepositoryItems` | A single-line text editor with embedded buttons. |
| `TcxCalcEdit` | `cxCalc` | `TcxCalcEditProperties` | `TcxEditRepositoryCalcItem` | `cxEditRepositoryItems` | A single-line editor with a drop-down calculator window. |
| `TcxCheckBox` † | `cxCheckBox` | `TcxCheckBoxProperties` | `TcxEditRepositoryCheckBoxItem` | `cxEditRepositoryItems` | A check box editor with support for three states. |
| `TcxCheckComboBox` † | `cxCheckComboBox` | `TcxCheckComboBoxProperties` | `TcxEditRepositoryCheckComboBox` | `cxExtEditRepositoryItems` | A combo box editor that can display items with check boxes. |
| `TcxCheckGroup` | `cxCheckGroup` | `TcxCheckGroupProperties` | `TcxEditRepositoryCheckGroupItem` | `cxExtEditRepositoryItems` | An editor designed to display a set of check boxes. |
| `TcxColorComboBox` | `cxColorComboBox` | `TcxColorComboBoxProperties` | `TcxEditRepositoryColorComboBox` | `cxExtEditRepositoryItems` | A color combo box editor. |
| `TdxColorEdit` | `dxColorEdit` | `TdxColorEditProperties` | `TcxEditRepositoryColorEdit` | `cxExtEditRepositoryItems` | Selects a color in a color gallery embedded into a drop-down window. |
| `TcxComboBox` † | `cxDropDownEdit` | `TcxComboBoxProperties` | `TcxEditRepositoryComboBoxItem` | `cxEditRepositoryItems` | A general-purpose combo box editor. |
| `TcxCurrencyEdit` † | `cxCurrencyEdit` | `TcxCurrencyEditProperties` | `TcxEditRepositoryCurrencyItem` | `cxEditRepositoryItems` | A numeric editor for currency values. |
| `TcxDateEdit` † | `cxCalendar` | `TcxDateEditProperties` | `TcxEditRepositoryDateItem` | `cxEditRepositoryItems` | A date editor with a drop-down calendar. |
| `TdxDateTimeWheelPicker` | `dxDateTimeWheelPicker` | `TdxDateTimeWheelPickerProperties` | `TcxEditRepositoryDateTimeWheelPickerItem` | `cxEditRepositoryItems` | A date/time wheel picker editor. |
| `TcxExtLookupComboBox` § | `cxDBExtLookupComboBox` | `TcxExtLookupComboBoxProperties` | `TcxEditRepositoryExtLookupComboBoxItem` | `cxDBExtLookupComboBox` | A lookup editor that displays a Data Grid View in a drop-down window. |
| `TcxFontNameComboBox` | `cxFontNameComboBox` | `TcxFontNameComboBoxProperties` | `TcxEditRepositoryFontNameComboBox` | `cxExtEditRepositoryItems` | A combo box that allows users to switch between font typefaces. |
| `TdxFormattedLabel` | `dxFormattedLabel` | `TdxFormattedLabelProperties` | `TcxEditRepositoryFormattedLabel` | `cxEditRepositoryItems` | A formatted label editor without user input functionality. |
| `TcxHyperLinkEdit` | `cxHyperLinkEdit` | `TcxHyperLinkEditProperties` | `TcxEditRepositoryHyperLinkItem` | `cxEditRepositoryItems` | A hyperlink editor that can execute custom commands. |
| `TcxImage` | `cxImage` | `TcxImageProperties` | `TcxEditRepositoryImageItem` | `cxEditRepositoryItems` | An editor designed to display images. |
| `TcxImageComboBox` † | `cxImageComboBox` | `TcxImageComboBoxProperties` | `TcxEditRepositoryImageComboBoxItem` | `cxEditRepositoryItems` | A combo box whose items can display text and images. |
| `TcxLabel` | `cxLabel` | `TcxLabelProperties` | `TcxEditRepositoryLabel` | `cxExtEditRepositoryItems` | An unformatted label editor without user input functionality. |
| `TcxLookupComboBox` | `cxDBLookupComboBox` | `TcxLookupComboBoxProperties` | `TcxEditRepositoryLookupComboBoxItem` | `cxDBEditRepository` | A lookup combo box populated with values from a data source. |
| `TdxLookupSparklineEdit` | `dxDBSparkline` | `TdxLookupSparklineProperties` | `TcxEditRepositoryLookupSparklineItem` | `dxDBSparkline` | A lookup sparkline editor. |
| `TcxMaskEdit` | `cxMaskEdit` | `TcxMaskEditProperties` | `TcxEditRepositoryMaskItem` | `cxEditRepositoryItems` | A single-line text editor with support for input masks. |
| `TcxMemo` | `cxMemo` | `TcxMemoProperties` | `TcxEditRepositoryMemoItem` | `cxEditRepositoryItems` | A multi-line editor for plain text. |
| `TcxMRUEdit` | `cxMRUEdit` | `TcxMRUEditProperties` | `TcxEditRepositoryMRUItem` | `cxEditRepositoryItems` | A single-line text editor with a drop-down of most recently used (MRU) items. |
| `TdxNumericWheelPicker` | `dxNumericWheelPicker` | `TdxNumericWheelPickerProperties` | `TcxEditRepositoryNumericWheelPickerItem` | `cxEditRepositoryItems` | A numeric value wheel picker editor. |
| `TdxOfficeSearchBox` ‡ | `dxOfficeSearchBox` | `TdxOfficeSearchBoxProperties` | — ¶ | — | A search box that suggests Ribbon/Toolbar UI elements based on user input. |
| `TcxPopupEdit` | `cxDropDownEdit` | `TcxPopupEditProperties` | `TcxEditRepositoryPopupItem` | `cxEditRepositoryItems` | A text editor that can embed a control in a drop-down window. |
| `TcxProgressBar` | `cxProgressBar` | `TcxProgressBarProperties` | `TcxEditRepositoryProgressBar` | `cxExtEditRepositoryItems` | A progress bar. |
| `TcxRadioGroup` | `cxRadioGroup` | `TcxRadioGroupProperties` | `TcxEditRepositoryRadioGroupItem` | `cxEditRepositoryItems` | A container for radio buttons. |
| `TdxRangeTrackBar` | `dxRangeTrackBar` | `TdxRangeTrackBarProperties` | `TcxEditRepositoryRangeTrackBar` | `cxExtEditRepositoryItems` | A track bar editor with two sliders for value-range selection. |
| `TdxRatingControl` | `dxRatingControl` | `TdxRatingControlProperties` | `TcxEditRepositoryRatingControl` | `cxExtEditRepositoryItems` | A rating control. |
| `TcxShellComboBox` | `cxShellComboBox` | `TcxShellComboBoxProperties` | `TcxEditRepositoryShellComboBoxItem` | `cxShellEditRepositoryItems` | Combines a combo box and a Shell Tree View control. |
| `TdxSparklineEdit` | `dxSparkline` | `TdxSparklineProperties` | `TcxEditRepositorySparklineItem` | `cxEditRepositoryItems` | Visualizes data as lightweight charts without axes and labels. |
| `TcxSpinEdit` † | `cxSpinEdit` | `TcxSpinEditProperties` | `TcxEditRepositorySpinItem` | `cxEditRepositoryItems` | A general-purpose numeric spin editor. |
| `TcxTextEdit` † | `cxTextEdit` | `TcxTextEditProperties` | `TcxEditRepositoryTextItem` | `cxEditRepositoryItems` | A simple single-line text editor. |
| `TcxTimeEdit` | `cxTimeEdit` | `TcxTimeEditProperties` | `TcxEditRepositoryTimeItem` | `cxEditRepositoryItems` | A spin editor for time values. |
| `TdxTokenEdit` | `dxTokenEdit` | `TdxTokenEditProperties` | `TcxEditRepositoryTokenItem` | `cxEditRepositoryItems` | A token (tag) editor. |
| `TdxToggleSwitch` | `dxToggleSwitch` | `TdxToggleSwitchProperties` | `TcxEditRepositoryToggleSwitchItem` | `cxEditRepositoryItems` | A toggle switch editor. |
| `TcxTrackBar` | `cxTrackBar` | `TcxTrackBarProperties` | `TcxEditRepositoryTrackBar` | `cxExtEditRepositoryItems` | A track bar editor with one slider. |

Per-editor members and examples:
† `TcxTextEdit`, `TcxComboBox`, `TcxSpinEdit`, `TcxDateEdit`, `TcxCurrencyEdit`, `TcxCheckBox` → [core-editors.md](core-editors.md)
(`TcxButton` → [buttons.md](buttons.md)); `TcxImageComboBox`, `TcxCheckComboBox`, `TcxButtonEdit`
→ [editors-and-properties.md](editors-and-properties.md). Mask, memo, MRU, popup, BLOB, hyperlink, token →
[text-and-label-editors.md](text-and-label-editors.md); labels → [labels.md](labels.md); rich edit →
[rich-edit.md](rich-edit.md). Track bars (incl. zoom) and progress bar → [track-and-progress-bars.md](track-and-progress-bars.md);
calc, time, rating, wheel pickers → [numeric-and-value-editors.md](numeric-and-value-editors.md). Image →
[image-editor.md](image-editor.md). Color/font/shell pickers and color edit →
[color-font-and-shell-pickers.md](color-font-and-shell-pickers.md); lookups → [lookup-editors.md](lookup-editors.md);
check/radio groups, toggle switch → [check-radio-and-toggle.md](check-radio-and-toggle.md).
Sparklines, barcode → [visual-editors.md](visual-editors.md). Non-editor controls → [dialogs-and-alerts.md](dialogs-and-alerts.md),
[navigation-and-list-controls.md](navigation-and-list-controls.md), [galleries-and-visual-utilities.md](galleries-and-visual-utilities.md),
[callout-and-hints.md](callout-and-hints.md), [group-box-panel-splitter.md](group-box-panel-splitter.md).
‡ `TdxOfficeSearchBox` (ships with ExpressBars) works standalone or in-place: set `Properties.SearchSource` to a
`TdxRibbon` or `TdxBarManager` to list matching UI commands (auto-associated with the form's ribbon/bar manager when
added); tune with `Properties.MaxResultCount`, `RecursiveSearch`, `ShowResultPaths`.
§ `TcxExtLookupComboBox` depends on the Data Grid engine — see
[lookup-editors.md](lookup-editors.md#tcxextlookupcombobox-unit-cxdbextlookupcombobox)
for verified members (`Properties.View`, `Properties.ListFieldItem`, `Properties.FocusPopup`).

¶ No repository item class exists for `TdxOfficeSearchBox`. Configure the editor's own `Properties` (or the
column's `PropertiesClass`). Do not invent an item class.

## Repository Items (shared settings)

Each in-place editor's **repository item** (a `TcxEditRepositoryItem` descendant stored in a `TcxEditRepository`)
holds reusable settings and defines the in-place editor type. Its class and unit are the
**Repository item** / **Repository item unit** columns of the [table above](#complete-in-place-editor-table).
How to create, assign, and unassign items: [repository-and-styles.md](repository-and-styles.md#repository-items).

- **Names are irregular — copy them from the table, never derive them.** Some end in `Item`
  (`TcxEditRepositoryDateItem`, `TcxEditRepositoryCheckBoxItem`), others do not (`TcxEditRepositoryCheckComboBox`,
  `TcxEditRepositoryLabel`, `TcxEditRepositoryTrackBar`), and some are shortened (`TcxEditRepositoryButtonItem` for
  `TcxButtonEdit`, `TcxEditRepositorySpinItem` for `TcxSpinEdit`, `TcxEditRepositoryRichItem` for `TcxRichEdit`).
- **Units**: add the item's unit (`cxEditRepositoryItems`, `cxExtEditRepositoryItems`, `cxDBEditRepository`, …)
  *and* the editor's unit when code uses its enums/constants or declares a variable of its `*Properties` type
  (for example, `TcxEditRepositoryDateItem` + `cxCalendar` for `Properties.DateButtons := [btnClear]`).
- Assign each editor the item from its own row. An item of another editor kind raises
  `EcxEditError: The repository item is not acceptable.`

> **Lookup warning**: Do not share a single repository item between multiple **lookup** editors
> (`TcxLookupComboBox`, `TcxExtLookupComboBox`). Their settings include data-binding options, so a shared
> item binds them to the same dataset and can cause hard-to-detect synchronization issues.

## Troubleshooting

- **Editor class not found**: add the exact **unit** from the table above to `uses` (Delphi) or `#include` (C++).
- **`PropertiesClass` mismatch**: assign the `*Properties` class (not the editor class) to the column's `PropertiesClass`, then cast `Properties` to that type.
- **Unit for a rare editor uncertain**: confirm via the DevExpress Docs MCP (`technologies: ["VCL"]`).
