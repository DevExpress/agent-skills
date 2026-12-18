# Troubleshooting — DevExpress ExpressLayoutControl (VCL)

Symptoms, causes, and fixes for layout build and run-time problems.

## When You Need This

- Fix a control or item that is not arranged or not shown, or content that does not stretch
- Fix startup errors, undeclared enum identifiers, flicker, or a form that does not auto-size

| Symptom | Cause | Solution |
|---|---|---|
| Control is not arranged by the layout | Control was parented directly | Use `Group.CreateItemForControl(AControl)` |
| Item created in code is not displayed | Created via `LayoutControl.CreateItem` without a parent (stays in `AvailableItems`) | Set `Item.Parent := AGroup` |
| Content stays at the top-left of an `alClient` layout; `ahClient` items do not stretch | Root group of a code-created control is `ahLeft`/`avTop` | `LayoutControl.Items.AlignHorz := ahClient; LayoutControl.Items.AlignVert := avClient` |
| An item is drawn on top of its siblings in a vertical group | The item has `AlignVert = avCenter`: it is centered in the whole group height | Leave `AlignVert` at its default in vertical groups; use `avCenter` only in horizontal rows ([element options](element-options-and-captions.md#element-options-groups-and-items)) |
| `Control '…' has no parent window` at startup | Handle-dependent call (for example, `TcxListBox.Items.Add`) before `CreateItemForControl` parented the control | Wrap the control first, then fill it |
| An editor created in code shows its component name as text | `Name` was assigned while `Text` was empty (VCL copies the new name into `Text`) | Leave `Name` unset, or assign it first and then `Text`/`EditValue` (`Text := ''` for an empty editor) |
| `A component named '…' already exists` at startup | Two elements or controls created in code got the same `Name` (for example, a counter reused across loops) | Names must be unique within the owner: build each from a unique prefix plus a running counter; elements that are not saved/restored need no `Name` |
| `LoadFromIniFile` raises `EClassNotFound: Class Main not found` | The layout control was created in code and has no `Name` (the INI section has no control name) | Give the layout control a `Name` |
| `bTrue` / `tpBottom` / `cbaToggleChildrenEnabledState` / `epEndEllipsis` undeclared | Enum lives in another unit | See the enum-unit list under [Required Units](../SKILL.md#required-units) |
| Flicker/slow rebuild | Changes not batched | `BeginUpdate`/`EndUpdate` |
| Form does not auto-size | Layout control `Align = alClient`, or the root group is `ahClient`/`avClient` | Remove `Align`; root group `ahLeft`/`avTop` ([auto-sized-forms.md](auto-sized-forms.md)) |
