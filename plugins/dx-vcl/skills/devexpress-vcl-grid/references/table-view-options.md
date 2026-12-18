# Table View Options — DevExpress ExpressQuantumGrid (VCL)

Catalog of the Table View (and Banded Table View) option sets, column alignment/edit-button options, grid border and
level tab styles, with a verified `.dfm` block. All members below are published (they may appear in a `.dfm`).

When you need to: hide the selection or focus rectangle when the grid loses focus, remove the grid border, align
header/footer/group-summary text, show header filter buttons as smart tags, keep grouped columns visible, turn off
odd/even row styles, row separators, multi-line headers, hide a column's edit button, style detail tabs.

## Option Sets

The named option-set properties on a Table View (`TcxGridTableView`; `FilterRow`, `NewItemRow`, `Preview`
are Table/Banded-only, the rest are inherited from `TcxCustomGridTableView`):

| Property | Governs |
|---|---|
| `OptionsBehavior` | Response to mouse/keyboard actions |
| `OptionsCustomize` | Runtime move/group/sort/resize/hide of columns (and bands, for Banded Table View) |
| `OptionsData` | Editing, inserting, deleting records |
| `OptionsSelection` | Selection bar, multi-row selection, cell-vs-row focus |
| `OptionsView` | View appearance (visibility/color/width of elements) |
| `FilterBox` / `Filtering` / `FilterRow` | Filter Panel, filter-dropdown behavior, and Filter Row (three separate option sets — there is no single "OptionsFilter") |
| `Navigator` | View Navigator behavior/appearance |
| `NewItemRow` | New-item-row appearance |
| `Preview` | Preview Section visibility, source column, and text position |

Item-level option sets (for example, a column's `Options`) override the View-level
`OptionsCustomize` settings for that specific item.

## Option Reference

| Where | Property (values) | Effect |
|---|---|---|
| `TcxGrid` | `BorderStyle` (`cxcbsDefault`/`cxcbsNone`; unit `cxControls`) | `cxcbsNone` removes the grid border |
| Level (`TcxGridLevel`) | `Styles.Tab`, `Styles.TabsBackground` (`TcxStyle`); `Styles.OnGetTabStyle` | Detail/root tab text style and tab-strip background (set on the level that owns the tabs) |
| `OptionsSelection` | `HideSelection` | Selection is not highlighted while the grid is not focused |
| | `HideFocusRect` / `HideFocusRectOnExit` / `UnselectFocusedRecordOnExit` / `InvertSelect` | Focus rectangle never / when unfocused; unselect on exit; selected-row coloring |
| | `CellSelect` / `MultiSelect` / `CellMultiSelect` | Cell focus vs. whole row; multi-row; cell-range selection |
| `OptionsView` | `FocusRect` | `False` never draws the focus rectangle |
| | `HeaderFilterButtonShowMode` (`fbmDefault`/`fbmButton`/`fbmSmartTag`; unit `cxLookAndFeelPainters`) | Filter buttons as classic buttons or smart tags (combine with `ShowColumnFilterButtons` = `sfbDefault`/`sfbWhenSelected`/`sfbAlways`) |
| | `HeaderAutoHeight` / `FooterAutoHeight` / `CellAutoHeight` | Grow headers / footer / cells to multi-line text (`FooterAutoHeight` shows `#13#10` in footer text) |
| | `HeaderHeight` / `DataRowHeight` / `GroupRowHeight` / `HeaderEndEllipsis` / `CellEndEllipsis` | Fixed heights; ellipsis |
| | `RowSeparatorColor` / `RowSeparatorWidth` | Gap between data rows |
| | `GridLines` (`glBoth`/`glNone`/`glVertical`/`glHorizontal`; unit `cxGraphics`) / `GridLineColor` | Cell grid lines |
| | `GroupSummaryLayout` (`gslStandard`/`gslAlignWithColumns`/`gslAlignWithColumnsAndDistribute`) | Group-row summaries in one text vs. under their columns |
| | `ShowEditButtons` (`gsebNever`/`gsebForFocusedRecord`/`gsebAlways`) | When in-place editor buttons are painted |
| | `ColumnAutoWidth`, `GroupByBox`, `Header`, `Footer`, `Indicator`, `NavigatorOffset`, `NoDataToDisplayInfoText` | Layout basics |
| `OptionsCustomize` | `ColumnHidingOnGrouping` (default `True`) | `False` keeps grouped columns visible as columns |
| | `ColumnMoving` / `ColumnGrouping` / `ColumnSorting` / `ColumnFiltering` / `ColumnHiding` / `ColumnHorzSizing` / `ColumnsQuickCustomization` / `DataRowSizing` | End-user column operations |
| `OptionsData` | `Editing` / `Inserting` / `Appending` / `Deleting` / `DeletingConfirmation` / `CancelOnExit` | Data modification |
| `Styles` | `UseOddEvenStyles` (`bDefault`/`bTrue`/`bFalse`) + `ContentOdd`/`ContentEven` | `bFalse` disables the skin's alternating row colors |
| Column | `HeaderAlignmentHorz` (`taLeftJustify`/`taRightJustify`/`taCenter`), `HeaderAlignmentVert` (`vaTop`/`vaCenter`/`vaBottom`) | Header text |
| | `FooterAlignmentHorz`, `GroupSummaryAlignment` (`TAlignment`) | Footer summary / group-row summary text |
| | `Options.ShowEditButtons` (`isebDefault`/`isebNever`/`isebAlways`) | Per-column override of `OptionsView.ShowEditButtons` (for example, no drop-down button on a lookup column) |
| | `Options.FilteringPopupIncrementalFiltering` + `Options.FilteringPopupIncrementalFilteringOptions` (`[ifoHighlightSearchText, ifoUseContainsOperator]`; unit `cxTextEdit`) | Search box in the column's filter drop-down |

Draw-time alignment of one footer cell (for example, only the first summary): `OnCustomDrawFooterCell`
([events.md](events.md#custom-draw-events)).

## Table View Options in the `.dfm` (verified)

```dfm
  object grSales: TcxGrid
    Left = 0
    Top = 0
    Width = 550
    Height = 350
    BorderStyle = cxcbsNone
    TabOrder = 0
    object tvSales: TcxGridDBTableView
      DataController.DataSource = dsSales
      DataController.KeyFieldNames = 'ID'
      DataController.Summary.FooterSummaryItems = <
        item
          Kind = skCount
          OnGetText = tvSalesFooterCountGetText
          FieldName = 'ID'
          Column = tvSalesRegion
        end>
      DataController.Summary.SummaryGroups = <>
      OptionsCustomize.ColumnHidingOnGrouping = False
      OptionsCustomize.ColumnMoving = False
      OptionsSelection.HideFocusRectOnExit = True
      OptionsSelection.HideSelection = True
      OptionsView.FocusRect = False
      OptionsView.Footer = True
      OptionsView.FooterAutoHeight = True
      OptionsView.GroupSummaryLayout = gslAlignWithColumns
      OptionsView.HeaderAutoHeight = True
      OptionsView.HeaderFilterButtonShowMode = fbmSmartTag
      OptionsView.RowSeparatorColor = clSilver
      OptionsView.RowSeparatorWidth = 1
      OptionsView.ShowEditButtons = gsebForFocusedRecord
      Styles.UseOddEvenStyles = bFalse
      OnCustomDrawFooterCell = tvSalesCustomDrawFooterCell
      object tvSalesRegion: TcxGridDBColumn
        DataBinding.FieldName = 'Region'
        FooterAlignmentHorz = taRightJustify
        GroupSummaryAlignment = taRightJustify
        HeaderAlignmentHorz = taCenter
        HeaderAlignmentVert = vaCenter
        Options.FilteringPopupIncrementalFiltering = True
        Options.FilteringPopupIncrementalFilteringOptions = [ifoHighlightSearchText, ifoUseContainsOperator]
      end
    end
    object grSalesLevel1: TcxGridLevel
      GridView = tvSales
      Options.DetailTabsPosition = dtpTop
      Styles.Tab = stBold
      Styles.TabsBackground = stWhite
    end
  end
```

`stBold`/`stWhite` are `TcxStyle` blocks in a `TcxStyleRepository`. The summary item's `OnGetText` handler
(`TcxDataSummaryItem`, signature in [events.md](events.md))
can prepend a caption: `AText := 'TOTAL' + #13#10 + AText`.

**Startup state in code**: `tvSales.ViewData.Expand(True)` (expand all groups; not stored in the `.dfm`) and
`tvSales.Controller.FocusedRowIndex := 0` (focus the first visible row) — run them in `OnShow` or after the data opens.
