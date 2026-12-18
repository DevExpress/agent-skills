# Design Time: Move Code-Created Columns into the `.dfm` — DevExpress ExpressQuantumTreeList (VCL)

Converting columns created in code into `.dfm` blocks. The minimal form and the tree list `.dfm` rules are in [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Store columns that are now created at startup in the `.dfm` instead

## Move Code-Created Columns into the `.dfm` (verified)

Use this when columns created at startup must instead be stored in the `.dfm` (and appear in the Form Designer).

1. Write one `TcxTreeListColumn` block per `CreateColumn` call **inside the tree list's `object` block** (after
   its property lines, before its closing `end`), in creation order (block order = `ItemIndex` =
   `AssignValues` order): `Caption.Text`, `Width`, `DataBinding.ValueType` with the short name of the code's
   `ValueTypeClass` (`TcxCurrencyValueType` → `'Currency'`; `TcxStringValueType` → omit), and all three
   `Position.*` lines.
2. Write a `Bands = < item … end >` entry per band — at least one, even if the code never created a band.
   Without it the columns load but none is visible.
3. Declare a published field per column block (same name and class), and replace every reference to the former
   local/private column variables with these fields.
4. Delete from the startup code everything that built columns: `CreateColumn`, `DeleteAllColumns`,
   `Bands.Clear`/`Bands.Add`, and column property assignments now in the `.dfm`. A leftover `DeleteAllColumns`
   frees the `.dfm` columns while the fields still point at them — the next access is an access violation.
5. Keep node creation (`AddChild`, `AssignValues`) in code — nodes are not text in a `.dfm`.
6. Build and run `check-form-load.ps1` (see Verify below).

**Not like cxGrid.** A grid `.dfm` nests columns in a View block (`TcxGridTableView`) and links it through a
`TcxGridLevel`. A tree list has neither: never write View, Level, or `GridView` lines for it, and never copy grid
column lines (`Caption = '…'`, `DataController.Summary…`). Do not use a grid `.dfm` (in the project, a demo, or
sources) as the template for a tree list; use the blocks in this file.

**Column outside the tree list block (verified).** A `TcxTreeListColumn` block written directly under the form,
or under any block other than its tree list, builds and loads with **no error**. It is orphaned: the tree list
has `ColumnCount = 0` and shows no columns, and the column's `TreeList` is `nil`. The first code access then
raises `Access violation … Read of address 000003E4` (`Values[Column.ItemIndex]`, `SortOrder`,
`Position.BandIndex`, `Focused`, `DataBinding.ValueType`; `Caption.Text`, `Width`, and `Visible` do not fail).
The fix is the nesting, never a `nil` check or code that recreates the column.
