# Layouts & Paint Styles — DevExpress ExpressVerticalGrid (VCL)

## When You Need This

- `LayoutStyle` values, band/record sizing, row height, grid lines, paint styles

## Layouts (`LayoutStyle`)

| Layout | `TcxVerticalGrid` (`TcxvgUnboundLayoutStyle`) | `TcxDBVerticalGrid`/`TcxVirtualVerticalGrid` (`TcxvgLayoutStyle`) | Behavior |
|---|---|---|---|
| Single Record View (default) | `ulsSingleRecordView` | `lsSingleRecordView` | One record; rows that do not fit are clipped, vertical scrollbar shown. For records with few fields |
| Bands View | `ulsBandsView` | `lsBandsView` | One record; rows that do not fit wrap into additional bands to the right, so the whole record stays visible |
| Multiple Records View | — | `lsMultiRecordView` | Several records side by side, one data column each; faster navigation through small records |

Set `LayoutStyle` (in the `.dfm` or code):

# [Delphi](#tab/tabid-delphi)
```delphi
cxDBVerticalGrid1.LayoutStyle := lsMultiRecordView;  // lsBandsView, lsSingleRecordView
cxVerticalGrid1.LayoutStyle := ulsBandsView;         // unbound grid: ulsBandsView, ulsSingleRecordView
```

# [C++](#tab/tabid-cpp)
```cpp
cxDBVerticalGrid1->LayoutStyle = lsMultiRecordView;  // lsBandsView, lsSingleRecordView
cxVerticalGrid1->LayoutStyle = ulsBandsView;         // unbound grid: ulsBandsView, ulsSingleRecordView
```

***

| Property | Default | Applies to |
|---|---|---|
| `OptionsView.AutoScaleBands` | `True` | Bands View: band stretches to the control width |
| `OptionsView.BandsInterval` | `2` | Bands View: pixels between bands |
| `OptionsBehavior.BandSizing` | `True` | Bands View: users drag a band's right edge to resize it — works only when `AutoScaleBands` is `False` |
| `OptionsView.RecordsInterval` (`TcxvgMultiRecordsOptionsView`) | `0` | Multiple Records View: pixels between record columns |
| `OptionsView.RowHeaderWidth` / `ValueWidth` | `100` | Header column / value column width (pixels) |

## Cell and Row Sizing, Grid Lines (`OptionsView`)

| Property | Default | Description |
|---|---|---|
| `RowHeaderMinWidth` / `ValueMinWidth` | `24` / `40` | Minimum header / value width when users resize |
| `RowHeight` | `-1` (auto) | Fixed height of every row; a row's own `Height` overrides it |
| `CellAutoHeight` | `False` | Rows grow to fit wrapped cell text (memo, long strings, conditional-formatting icons) |
| `CellTextMaxLineCount` | `0` (no limit) | Line limit for `CellAutoHeight` |
| `CellEndEllipsis` | `False` | `...` for clipped text |
| `GridLines` / `GridLineColor` | `vglBoth` / theme | `vglNone`, `vglHorizontal`, `vglVertical`, `vglBoth`; line color |
| `ShowHeaders` / `ShowButtons` | `True` | Header column; expand buttons |
| `ShowEditButtons` | — | Editor buttons in cells: `ecsbNever`, `ecsbFocused`, `ecsbAlways` |
| `MultiRecordEvenOddContentStyle` (DB/virtual) | `mrcsByRow` | With `Styles.UseOddEvenStyles`: alternate by row or `mrcsByRecord` |

Related: `OptionsBehavior.RowSizing` (users drag row borders), `HeaderSizing`, `CellHints` (hint for
clipped values), `BorderStyle = cxcbsNone` (no control border). Category text alignment:
`Properties.HeaderAlignmentHorz`/`HeaderAlignmentVert` (`vaTop`, `vaCenter`, `vaBottom`).

## Paint Styles

`OptionsView.PaintStyle` (`TcxvgPaintStyle`): `psdotNet` (.NET style) or `psDelphi` (Delphi style). In
the .NET style, a category row's style also paints the indents before its child rows.

# [Delphi](#tab/tabid-delphi)
```delphi
cxDBVerticalGrid1.OptionsView.PaintStyle := psdotNet;  // or psDelphi
```

# [C++](#tab/tabid-cpp)
```cpp
cxDBVerticalGrid1->OptionsView->PaintStyle = psdotNet;  // or psDelphi
```

***
