# Core API — DevExpress ExpressLayoutControl (VCL)

The main members of the layout control, its groups, and its items.

## When You Need This

- Look up a member of `TdxLayoutControl`, `TdxLayoutGroup`, or `TdxLayoutItem` before using it
- Choose between `CreateGroup`, `CreateItemForControl`, and `CreateItem`

| Member | Description |
|---|---|
| `LayoutControl.Items` | The root group (`TdxLayoutGroup`); `Items.CreateGroup` adds a child group to it. In code it starts as `ahLeft`/`avTop` — set `Items.AlignHorz := ahClient` / `AlignVert := avClient` to stretch content in an `alClient` control |
| `LayoutControl.BeginUpdate` / `EndUpdate` | Batch changes (always in `try..finally`) |
| `LayoutControl.LayoutDirection` | Root group arrangement |
| `Group.CreateGroup` | Nested group; returns `TdxLayoutGroup`, so no cast is needed. Use the `CreateGroup(AGroupClass)` overload (returns `TdxCustomLayoutGroup`; cast it) only for another group class |
| `Group.CreateItemForControl(AControl)` | Wraps a control in a captioned `TdxLayoutItem` and sets the control's `Parent` to the layout control |
| `Group.CreateItem(TdxLayoutSeparatorItem \| TdxLayoutEmptySpaceItem \| TdxLayoutSplitterItem \| TdxLayoutLabeledItem)` | Auxiliary item |
| `Group.LayoutDirection` | `ldVertical` (default) / `ldHorizontal` / `ldTabbed` |
| `Element.CaptionOptions.Text` / `.Visible` / `.Layout` / `.Glyph` | Caption text, visibility, position (`clLeft` / `clTop` / `clRight` / `clBottom`; default `clLeft` for items, `clTop` for groups), image (`TdxSmartGlyph`). `Caption` is deprecated |
| `Element.AlignHorz` / `AlignVert` | `ahLeft`/`ahCenter`/`ahRight`/`ahClient`/`ahParentManaged` (and `av*`) |
| `Element.Visible` / `Enabled` / `Parent` / `Index` | Show/hide, enable, move between groups, reorder |
| `LayoutControl.AutoSize` (VCL) | Size to content; pair with `TForm.AutoSize` |
