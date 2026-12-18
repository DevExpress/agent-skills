# Bar In-Place Editors (`TcxBarEditItem`) — DevExpress ExpressBars (VCL)

`TcxBarEditItem` is a bar item that hosts a full ExpressEditors in-place editor (a combo box, spin edit,
date edit, calculator edit, ...) directly on a toolbar or in a Ribbon group — the same editor engine used
for Data Grid/Tree List columns, just wrapped for a bar. The Office Search Box
(see [office-search-box.md](office-search-box.md)) is a special case of exactly this pattern: it is a
`TcxBarEditItem` whose `PropertiesClass` is `TdxOfficeSearchBoxProperties`.

## When You Need This

- An editor on a toolbar or Ribbon (`TcxBarEditItem`)

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxBarEditItem` | `cxBarEditItem` | Bar item that embeds an ExpressEditors in-place editor |
| `TcxCustomBarEditItem` | `cxBarEditItem` | Base class; declares `EditValue`, `CurEditValue`, `Properties`, `PropertiesClass`, `PropertiesClassName`, `RepositoryItem` (`Width`, `Caption`, `ShowCaption` come from `TdxBarItem`) |
| `TcxEditRepository` / `TcxEditRepositoryItem` | `cxEdit` | Optional shared/reusable editor configuration — see [Reusing a Repository Item](#reusing-a-repository-item) |
| *(the editor's own Properties unit, e.g. `cxSpinEdit`, `cxCalendar`, `cxCalc`)* | varies | Declares the `PropertiesClass` you assign — see [Choosing an Editor](#choosing-an-editor) |

## Basic Usage: add a standalone in-place editor to a toolbar

This is the DevExpress-documented pattern for embedding a calculator edit on a toolbar
("How to Add a Standalone Editor to a Toolbar").

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBar, cxCalc, cxBarEditItem;  // cxCalc declares TcxCalcEditProperties

procedure TMyForm.FormCreate(Sender: TObject);
var
  ABarEditItem: TcxBarEditItem;
begin
  dxBarManager1.BeginUpdate;
  try
    ABarEditItem := TcxBarEditItem(dxBarManager1.Bars[0].ItemLinks.AddItem(TcxBarEditItem).Item);
    ABarEditItem.PropertiesClass := TcxCalcEditProperties;
    ABarEditItem.Caption := 'Calc Edit';
    ABarEditItem.ShowCaption := True;
  finally
    dxBarManager1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#include "cxCalc.hpp"          // Declares TcxCalcEditProperties
#include "cxBarEditItem.hpp"
#pragma link "cxCalc"
#pragma link "cxBarEditItem"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TcxBarEditItem *ABarEditItem;
  dxBarManager1->BeginUpdate();
  try {
    ABarEditItem = (TcxBarEditItem*)(dxBarManager1->Bars->Items[0]->ItemLinks->AddItem(__classid(TcxBarEditItem))->Item);
    ABarEditItem->PropertiesClass = __classid(TcxCalcEditProperties);
    ABarEditItem->Caption = "Calc Edit";
    ABarEditItem->ShowCaption = true;
  }
  __finally {
    dxBarManager1->EndUpdate();
  }
}
```

***

### What This Does
Creates a `TcxBarEditItem` on the toolbar's first bar and switches its embedded editor to a calculator
edit by assigning `PropertiesClass`. If `PropertiesClass`/`PropertiesClassName`/`RepositoryItem` are all
left unset, the item defaults to a plain single-line `TcxTextEdit`.

## Choosing an Editor

Assign any ExpressEditors in-place editor's Properties class to `PropertiesClass` — the same catalog used
for Data Grid/Tree List columns. Common choices:

| Editor | `PropertiesClass` | Unit |
|---|---|---|
| Text / mask / button edit | `TcxTextEditProperties` / `TcxMaskEditProperties` / `TcxButtonEditProperties` | `cxTextEdit` / `cxMaskEdit` / `cxButtonEdit` |
| Combo box / popup edit | `TcxComboBoxProperties` / `TcxPopupEditProperties` | `cxDropDownEdit` |
| Spin / currency / calculator | `TcxSpinEditProperties` / `TcxCurrencyEditProperties` / `TcxCalcEditProperties` | `cxSpinEdit` / `cxCurrencyEdit` / `cxCalc` |
| Date / time | `TcxDateEditProperties` / `TcxTimeEditProperties` | `cxCalendar` / `cxTimeEdit` |
| Check box / check combo | `TcxCheckBoxProperties` / `TcxCheckComboBoxProperties` | `cxCheckBox` / `cxCheckComboBox` |
| Image / color / font-name combo | `TcxImageComboBoxProperties` / `TcxColorComboBoxProperties` / `TcxFontNameComboBoxProperties` | `cxImageComboBox` / `cxColorComboBox` / `cxFontNameComboBox` |
| Lookup combo | `TcxLookupComboBoxProperties` | `cxDBLookupComboBox` |
| Track bar / zoom track bar / progress bar | `TcxTrackBarProperties` / `TdxZoomTrackBarProperties` / `TcxProgressBarProperties` | `cxTrackBar` / `dxZoomTrackBar` / `cxProgressBar` |
| Toggle switch / rating | `TdxToggleSwitchProperties` / `TdxRatingControlProperties` | `dxToggleSwitch` / `dxRatingControl` |

Other editors: use MCP. Add the exact unit to `uses`/`#include` — the editor class must be linked into the
project even though only its class *name* is referenced through `PropertiesClassName` in the `.dfm` (see
[generating-components-in-dfm.md](generating-components-in-dfm.md#pitfall-propertiesclassname-and-panelstyleclassname-need-the-class-linked-in)).

### `TcxBarEditItem` vs. the native `dxBarExtItems` editor bar items

`dxBarExtItems` (unit) also declares several editor-flavored bar items that predate/parallel
`TcxBarEditItem`: `TdxBarSpinEdit`, `TdxBarDateCombo`, `TdxBarColorCombo`, `TdxBarFontNameCombo`,
`TdxBarImageCombo`, `TdxBarTreeViewCombo`, `TdxBarProgressItem` (see the item type catalog in
[bar-item-types-and-customization.md](bar-item-types-and-customization.md#bar-item-type-catalog)).

- Prefer **`TcxBarEditItem`** by default: it gives you the *entire* ExpressEditors catalog (30+ editor
  types), lets you reuse a `TcxEditRepositoryItem` shared with grid/standalone editors elsewhere in the
  app, and is the type the Office Search Box itself is built on.
- Reach for a `dxBarExtItems` editor bar item only when you specifically need its narrower, purpose-built
  API for that one editor kind, or when matching an existing codebase that already uses them — they are
  not more capable than the equivalent `TcxBarEditItem` + `PropertiesClass` combination.

## Reading and Reacting to the Value

| Member | Type | Description |
|---|---|---|
| `EditValue` | `Variant` | The item's **committed** value — get or set it; updated from the editor only when the editor posts its value (`OnEditValueChanged`) |
| `CurEditValue` | `Variant` (read-only) | The **live** value of the editor control that is being edited; equals `EditValue` when no editor is active |
| `Properties` | the assigned `PropertiesClass` | Cast to the concrete type to configure/read editor-specific settings |
| `Width` | `Integer` | The item's width in pixels — in-place editors do not auto-size to their content the way a button caption does, so set this explicitly |

React to value changes the same way as any other ExpressEditors in-place editor: assign
`Properties.OnChange` (or the editor-specific equivalent) after casting `Properties` to its concrete type.

**Which value to read — decide this when writing the handler, not after a bug report:**

| Where you read it | Read | Why |
|---|---|---|
| `Properties.OnChange` (every keystroke / list selection) | **`Item.CurEditValue`** | `Item.EditValue` is not updated yet — it still holds the *previous* value ("lags one step behind") |
| `Properties.OnEditValueChanged` (value posted) | `Item.EditValue` (or `CurEditValue`) | The item copies the editor's value into `EditValue` before your handler runs |
| Anywhere else (button `OnClick`, timer, form code) | `Item.EditValue` | The edit is committed by then |

When one handler both reacts to the change and reads the value (e.g. "selecting a state fills the capital
field"), use `CurEditValue`.

**Assigning `EditValue` in code** (e.g. a "Reset zoom" button) fires **neither** `Properties.OnChange` nor
`Properties.OnEditValueChanged` — only the item's own `OnChange` (`TNotifyEvent`, `TcxBarEditItem.OnChange`;
verified). If dependent UI must follow both user edits and code assignments, handle the item's `OnChange`
too, or update that UI right after the assignment. (`TcxBarEditItem` has no item-level `OnEditValueChanged`.)
The item's `OnChange` also fires for the **initial** `EditValue :=` in `FormCreate` — assign the handler after
that line (or after creating every control the handler touches), otherwise it hits a `nil` field.

# [Delphi](#tab/tabid-delphi)
```delphi
ABarEditItem.EditValue := 100;                // initial value first
ABarEditItem.OnChange := ZoomItemChange;      // TNotifyEvent; fires on later EditValue := in code
// procedure TForm1.ZoomItemChange(Sender: TObject);  -> read cxBarEditItem1.EditValue
```

# [C++](#tab/tabid-cpp)
```cpp
ABarEditItem->EditValue = 100;                 // initial value first
ABarEditItem->OnChange = ZoomItemChange;       // void __fastcall ZoomItemChange(TObject *Sender)
```

***

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSpinEdit;
var
  AProperties: TcxSpinEditProperties;
begin
  ABarEditItem.PropertiesClass := TcxSpinEditProperties;
  AProperties := ABarEditItem.Properties as TcxSpinEditProperties;
  AProperties.MinValue := 0;
  AProperties.MaxValue := 100;
  AProperties.OnChange := SpinEditChange;  // TNotifyEvent
  ABarEditItem.EditValue := 10;            // Set the initial value
end;

// cxBarEditItem1: the form's TcxBarEditItem (ABarEditItem above)
procedure TForm1.SpinEditChange(Sender: TObject);
begin
  // OnChange: read the LIVE value; cxBarEditItem1.EditValue would still hold the previous one
  Caption := VarToStr(cxBarEditItem1.CurEditValue);   // VarToStr: System.Variants
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"
ABarEditItem->PropertiesClass = __classid(TcxSpinEditProperties);
TcxSpinEditProperties *AProperties = (TcxSpinEditProperties*)ABarEditItem->Properties;
AProperties->MinValue = 0;
AProperties->MaxValue = 100;
AProperties->OnChange = SpinEditChange;   // TNotifyEvent
ABarEditItem->EditValue = 10;             // Set the initial value

// cxBarEditItem1: the form's TcxBarEditItem (ABarEditItem above)
void __fastcall TForm1::SpinEditChange(TObject *Sender)
{
  // OnChange: read the LIVE value; cxBarEditItem1->EditValue would still hold the previous one
  Caption = VarToStr(cxBarEditItem1->CurEditValue);
}
```

***

## Reusing a Repository Item

Instead of `PropertiesClass`, assign a pre-configured `TcxEditRepositoryItem` (from a `TcxEditRepository`)
to `RepositoryItem` so the bar editor shares its exact settings — mask, items list, min/max, format — with
editors elsewhere in the app (a grid column, a standalone editor, another bar). On a `TcxEditRepository`
(unit `cxEdit`), call `CreateItem(TcxEditRepositorySpinItem)` in code and configure the item's `Properties`. Do not also set `PropertiesClass`/`PropertiesClassName` on the same bar item.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxBarEditItem, cxEditRepositoryItems;  // cxEditRepositoryItems declares TcxEditRepositorySpinItem
begin
  // cxEditRepository1SpinItem: a TcxEditRepositorySpinItem already configured on cxEditRepository1
  ABarEditItem.RepositoryItem := cxEditRepository1SpinItem;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxBarEditItem.hpp"
#include "cxEditRepositoryItems.hpp"
#pragma link "cxEditRepositoryItems"
// cxEditRepository1SpinItem: a TcxEditRepositorySpinItem already configured on cxEditRepository1
ABarEditItem->RepositoryItem = cxEditRepository1SpinItem;
```

***

## In a Ribbon Group

A `TcxBarEditItem` works in a Ribbon group exactly like any other bar item: create it on a `TdxBar`, then
dock that bar to a `RibbonTab.Groups.Add.Toolbar` (see [ribbon.md](ribbon.md)). Set `ShowCaption := True`
if the editor should show its `Caption` as a label next to it in the group (the Office Search Box
typically leaves this `False` and relies on `Properties.Nullstring` (with `UseNullString := True`) as a placeholder instead — see
[office-search-box.md](office-search-box.md)). Give the item an explicit `Width`, since a Ribbon group does
not stretch an in-place editor to fill available space.

## Configuration Options

| Property | Description |
|---|---|
| `PropertiesClass` | Editor type, assigned as a class reference in code (e.g., `TcxSpinEditProperties`) |
| `PropertiesClassName` | Same, as a string — this is the property the `.dfm` actually persists (see [generating-components-in-dfm.md](generating-components-in-dfm.md)) |
| `RepositoryItem` | A shared `TcxEditRepositoryItem` instead of `PropertiesClass`/`PropertiesClassName` |
| `EditValue` / `CurEditValue` | Current value / value while actively being edited |
| `Caption` / `ShowCaption` | Optional label shown alongside the editor |
| `Width` | Explicit pixel width — in-place editors do not auto-size |
| `Hint` | Tooltip text (same as any other bar item — see [bar-item-types-and-customization.md](bar-item-types-and-customization.md#common-bar-item-properties)) |

## Troubleshooting

| Symptom | Cause | Solution |
|---|---|---|
| Editor renders as a plain text box regardless of the editor you picked | `PropertiesClass`/`PropertiesClassName`/`RepositoryItem` all unset | Set exactly one of them before use |
| Editor missing, `EAccessViolation` on `Properties`, or `Error reading … Properties.X: Invalid property path.` when the form loads | The unit declaring that `PropertiesClass` isn't linked into the project (common when only `PropertiesClassName` was set, e.g. after loading a `.dfm`) | Add the exact unit from [Choosing an Editor](#choosing-an-editor) to `uses`/`#include` |
| Editor too narrow/too wide for its content | `Width` is still the default 100 px — in-place editors do not auto-size | Set `ABarEditItem.Width` explicitly |
| Dependent field shows the *previous* selection ("lags one step behind"); value entered by the user seems lost | `Item.EditValue` read inside `Properties.OnChange` — it is updated only when the editor posts its value | Read `Item.CurEditValue` in `OnChange` (or handle `Properties.OnEditValueChanged`); keep `EditValue` for code outside the editor's events |
| Dependent field not updated after code sets `Item.EditValue := ...` | `Properties.OnChange`/`OnEditValueChanged` fire only for editor input | Handle the item's `OnChange`, or update the dependent UI after the assignment |
| Grid column and toolbar editor drift out of sync after changing one's settings | Each was configured with its own separate `PropertiesClass` instead of a shared repository item | Point both at the same `TcxEditRepositoryItem` via `RepositoryItem` |
| Office Search Box specific issues | — | See [office-search-box.md](office-search-box.md#troubleshooting) — it is a `TcxBarEditItem` under the hood, so the troubleshooting above also applies to it |
