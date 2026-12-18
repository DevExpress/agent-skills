# Troubleshooting — DevExpress ExpressPivotGrid (VCL)

Symptoms, causes, and fixes for pivot grid field, summary, OLAP, and form-load problems.

## When You Need This

- Fix a field that does not appear, empty or blank data cells, or a custom summary that never fires
- Fix OLAP limitations, `GetFieldByName` returning `nil`, Null cells, a Null error from custom grouping, layout restore, or an access violation after `.dfm` styles
- Fix a missing focus rectangle on custom-drawn cells, colors unreadable in a dark palette or stale after a skin change, or an access violation on close from a skin listener

| Symptom | Cause | Solution |
|---|---|---|
| Field created in code doesn't appear | `Visible` not set, or field left in the filter area | Set `Visible := True` and `Area` |
| Unbound field: no data / index or variant error ("RowIndex out of range") | `DataController.RecordCount` not set or set inside `BeginUpdate`, `ValueType` empty, or `Values` not populated | Set `RecordCount` **before** `BeginUpdate` (unbound mode only), `DataBinding.ValueType`, then fill `Values[0..RecordCount-1]` |
| `OnCalculateCustomSummary` never fires | `SummaryType` isn't `stCustom` | Set `SummaryType := stCustom` |
| Data cells blank | Summary unsupported for the value type (e.g., `stSum` on strings) | Strings: Count, Count Distinct, Min, Max only; other non-numeric: Count, Count Distinct |
| Custom summary/sorting/grouping/prefilter/Top N ignored | OLAP mode doesn't support them | See [olap-mode.md](olap-mode.md#olap-mode-limitations) |
| "Could not convert variant of type (Null) into type (Date)" at startup with `giCustom` | `OnGetGroupValue`/`OnGetGroupValueDisplayText` also receive `Null` (records whose value is not set yet) | Exit when `VarIsNull`/`VarIsEmpty` before converting ([grouping-sorting-filtering.md](grouping-sorting-filtering.md#custom-grouping-month--year)) |
| `GetFieldByName` returns `nil` | Name passed is the component `Name` | Pass the field's `Caption` |
| `ViewData.Cells[R, C].Sum`/`.Count` is Null (`''` as text), not 0 | Empty cross cell (no records for that row/column pair) | Test `VarIsNull`, or read `CellsAsText` |
| A color set in `OnCustomDrawCell` is ignored | Assigned to `AViewInfo.Color`/`TextColor`, which the grid overwrites from the canvas after the event | Set `ACanvas.Brush.Color`/`ACanvas.Font.Color` ([appearance-and-editors.md](custom-draw-and-highlighting.md#custom-draw)) |
| Header caption invisible with a skin (white text on a light header) | The skin paints header backgrounds and ignores the header style's `Color` | Give header styles a dark text color; keep backgrounds for data cell styles |
| Data bars / custom-drawn colors missing in the exported file | Export takes each cell's `ViewParams`; `OnCustomDraw*` output is not exported | Use styles (`Styles.*`, `OnGetContentStyle`) for formatting that must be exported |
| `RestoreFromIniFile` silently changes nothing | Grid created in code without a `Name` | Set `PivotGrid.Name` right after creating the grid, before creating fields |
| After a restore the data field header column ("Data" in the row area) has its old width, or data field headers return to their old area | The stored layout covers fields and the prefilter; `OptionsDataField` (`Area`, `AreaIndex`, `Width`) is a view setting outside it | Add it to the stored layout through the grid's `OnGetStoredProperties`/`OnGetStoredPropertyValue`/`OnSetStoredPropertyValue` ([customization-and-ui.md](save-restore-layout.md#saverestore-layout)) |
| Custom-drawn cells (data bars) show no dotted focus rectangle and no selection text color | The handler paints the whole cell and sets `ADone := True`; the grid draws the focus rectangle last, in its own painting | Paint only the background and the bar, set `AViewInfo.Transparent := True`, keep `ADone = False` ([appearance-and-editors.md](custom-draw-and-highlighting.md#highlight-values-maxmin-rule-colors-data-bars)) |
| A rule color from `Styles.OnGetContentStyle` should also show in the selected/focused cell | Selected cells use the `Styles.Selected`/`Inactive` text color | Set `ACanvas.Font.Color` in `OnCustomDrawCell` for `AViewInfo.Selected` cells on a light selection background ([appearance-and-editors.md](colors-and-palettes.md)) |
| Style colors are unreadable in a dark palette (light background, light text) | A style sets a fixed `Color` but takes its text color from the skin | Derive `Color` and `TextColor` from the active skin and palette ([appearance-and-editors.md](colors-and-palettes.md)) |
| After a run-time skin/palette change some cells keep the old style colors until hovered or focused | The grid recalculated its cells before the styles were recolored | Call `PivotGrid.LayoutChanged` after recoloring the styles |
| Access violation in `dxCoreGraphics.TdxColorData.IsEqual` when the form closes | A skin-change listener reads palette colors while the form (and the skin objects) are destroyed | Free the listener in `FormDestroy`; ignore notifications while `csDestroying in ComponentState` |
| Access violation when the form loads (also in the Form Designer) after adding styles | A `TcxStyle` block outside a `TcxStyleRepository` block in the `.dfm` | Nest every style in a repository block; in code use `Repository.CreateItem(TcxStyle)` ([design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)) |
