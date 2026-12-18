# Troubleshooting — DevExpress ExpressQuantumTreeList (VCL)

Symptoms, causes, and fixes for tree list build, run-time, and form-load problems.

## When You Need This

- Fix a compile error (missing unit, undeclared identifier) or a run-time problem with a tree list
- Diagnose an access violation after editing columns or styles in the `.dfm`

| Symptom | Cause | Solution |
|---|---|---|
| `TcxDBTreeList` shows a flat list or no rows | Not a self-referenced dataset, or `KeyField`/`ParentField` unset | Key and parent fields of the same type; set both, then `CreateAllItems` |
| `AddChild` not found | Called on `TcxCustomTreeList`/`TcxDBTreeList` | Only `TcxTreeList` (unbound) adds nodes; for DB mode edit the dataset |
| `Undeclared identifier: skSum` / `soAscending` / `foLess` | Enum unit missing (Delphi) | Add `cxCustomData` (skSum) / `dxCore` (soAscending) / `cxFilter` (foLess) to `uses` |
| Filter active but every `Node.Visible` is still `True` | Filtering does not change `Visible`; ancestors of matches stay shown | Enumerate with `Root.GetNextVisible` … `GetNextVisible` (after `FullExpand`) |
| `Undeclared identifier: Nodes` | Old samples use a `Nodes` property | Use `Items`/`Count` (root) or `AbsoluteItems`/`AbsoluteCount` (all) |
| Export/print unit not found | Missing `cxTLExportLink` / `dxPScxTLLnk` (old docs say `dxPScxTL5Lnk`) | Add the correct unit (printing needs the ExpressPrinting System) |
| Access violation (`Read of address 000003E4`-like, small address) on the first use of a `.dfm` column; the tree list shows no columns; no form-load error | Column `object` block outside the tree list block (cxGrid-style) — the column is orphaned (`TreeList = nil`) | Nest every column block inside the tree list block ([Columns at Design Time](../SKILL.md#columns-at-design-time-the-dfm)) |
| Access violation at startup after moving columns to the `.dfm`; the tree list block is correct | Startup code still runs `DeleteAllColumns`/`CreateColumn`, freeing the `.dfm` columns behind the form's fields | Delete the column-building code ([design-time-dfm-columns.md](design-time-dfm-columns.md#move-code-created-columns-into-the-dfm-verified)) |
| `RestoreFromIniFile`/`RestoreFromStream` restores nothing | Tree list created in code has no `Name` (the layout is keyed by it) | Set `TreeList.Name` before `StoreTo*`; columns need no name |
| Access violation when the form loads (also in the Form Designer) after adding styles | A `TcxStyle` block outside a `TcxStyleRepository` block in the `.dfm` | Nest every style in a repository block; in code use `Repository.CreateItem(TcxStyle)` ([design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)) |
