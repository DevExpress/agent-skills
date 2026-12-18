# Key API — DevExpress ExpressEditors (VCL)

Members that every editor inherits from `TcxCustomEdit` (unit `cxEdit`).

## When You Need This

- Read or set an editor's value, or react to a value change
- Batch `Properties` changes, share settings through a repository item, or bind an editor to a field

## Members Shared by All Editors

| Member | Description |
|---|---|
| `Properties` | Editor-specific settings object (same class for standalone, `TcxDB*`, and in-place use) |
| `EditValue` (`Variant`) | Current value; some editors add typed shortcuts (`Checked`, `Date`, `Lines`) |
| `Properties.OnChange` / `OnEditValueChanged` / `OnValidate` | Value-change and validation events |
| `Properties.BeginUpdate` / `EndUpdate` | Batch property/item changes |
| `RepositoryItem` | Use a repository item's `Properties` instead of the editor's own |
| `Style`, `StyleHot`/`StyleFocused`/`StyleDisabled`, `Style.StyleController` | Appearance |
| `DataBinding.DataSource` / `DataField` (`TcxDB*` only) | Dataset field binding |

Per-editor members: the editor's reference in the [SKILL.md navigation guide](../SKILL.md#documentation--navigation-guide);
`Properties` classes and units: [in-place-editor-catalog.md](in-place-editor-catalog.md).
