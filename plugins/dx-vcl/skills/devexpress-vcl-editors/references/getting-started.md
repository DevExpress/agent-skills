# Getting Started with DevExpress ExpressEditors (Delphi & C++Builder)

Complete compilable units: [examples/quickstart.pas](../examples/quickstart.pas) /
[examples/quickstart.cpp](../examples/quickstart.cpp) (create and populate a `TcxImageComboBox` in code).

## When You Need This

- Design-time vs. code setup
- An editor created in code
- C++ `#pragma link`

## Setup

1. **Design time (the `.dfm`)**: declare the editor's `object` block with its settings as dotted `Properties.*`
   lines ([design-time-dfm.md](design-time-dfm.md)), and add its unit to `uses` (Delphi) or the
   `#include`/`#pragma link` lines (C++Builder), as the IDE does for a dropped editor.
2. **Code only**: add the editor's unit yourself (exact units: [Required Units](../SKILL.md#required-units) and
   the [in-place editor catalog](in-place-editor-catalog.md#complete-in-place-editor-table)), create the editor
   with the form as owner, and set `Parent`.
3. **C++Builder**: for every unit used only from code, add both `#include "<Unit>.hpp"` and
   `#pragma link "<Unit>"` to the `.cpp` file — a missing `#pragma link` produces unresolved-external linker errors.

## Create an Editor in Code

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTextEdit;

procedure TMyForm.FormCreate(Sender: TObject);
var
  AEdit: TcxTextEdit;
begin
  AEdit := TcxTextEdit.Create(Self);   // the form owns and frees it
  AEdit.Parent := Self;
  AEdit.SetBounds(16, 16, 200, 21);
  AEdit.Properties.MaxLength := 40;    // behavior lives in Properties
  AEdit.EditValue := 'Jane Doe';       // the value is a Variant
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxTextEdit.hpp"
#pragma link "cxTextEdit"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TcxTextEdit *AEdit = new TcxTextEdit(this);
  AEdit->Parent = this;
  AEdit->SetBounds(16, 16, 200, 21);
  AEdit->Properties->MaxLength = 40;
  AEdit->EditValue = "Jane Doe";
}
```
***

## See Also

- Per-editor members and examples: see the navigation guide in [SKILL.md](../SKILL.md#documentation--navigation-guide).
- Bind an editor to a dataset field (`TcxDB*` editors): [core-editors.md](core-editors.md#data-binding).
- Shared settings and skins: [repository-and-styles.md](repository-and-styles.md).
