# Design Time: Data-Aware Grid with Filtering, Search, Calculated Rows — DevExpress ExpressVerticalGrid (VCL)

A verified `.dfm` for `TcxDBVerticalGrid` with filtering, search, and calculated rows. The minimal form and the vertical grid `.dfm` rules are in [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Write a dataset-bound `TcxDBVerticalGrid` into a `.dfm`
- Add row filtering, the Find Panel, incremental search, scrollbar annotations, or calculated rows in a `.dfm`

## Data-Aware Grid with Filtering, Search, and Calculated Rows (verified)

A `TcxDBVerticalGrid` on a `TdxMemData` (`dxmdaset`) with Excel-style row filtering, a search-mode Find
Panel, incremental search, scrollbar annotations, an embedded `TcxFilterControl`, a standalone
`TcxNavigator`, a repository-item row, and an expression row. Only the blocks that differ from the minimal form:

```dfm
  object cxFilterControl1: TcxFilterControl
    Left = 0
    Top = 0
    Width = 800
    Height = 120
    Align = alTop
    LinkComponent = cxDBVerticalGrid1
    TabOrder = 0
  end
  object cxNavigator1: TcxNavigator
    Left = 8
    Top = 128
    Width = 270
    Height = 25
    Control = cxDBVerticalGrid1
    Buttons.CustomButtons = <>
    TabOrder = 1
  end
  object cxDBVerticalGrid1: TcxDBVerticalGrid
    Left = 0
    Top = 160
    Width = 800
    Height = 440
    Align = alBottom
    FilterBox.CriteriaDisplayStyle = fcdsTokens
    FilterBox.Visible = fvNonEmpty
    Filtering.ExpressionEditing = True
    Filtering.RowExcelPopup.ApplyChanges = efacImmediately
    Filtering.RowExcelPopup.DateTimeValuesPageType = dvptTree
    Filtering.RowExcelPopup.FilteredItemsList = True
    Filtering.RowExcelPopup.NumericValuesPageType = nvptRange
    Filtering.RowPopup.MRUItemsListCount = 5
    Filtering.RowPopupMode = fpmExcel
    FindPanel.ApplyInputDelay = 500
    FindPanel.Behavior = fcbSearch
    FindPanel.DisplayMode = fpdmAlways
    FindPanel.Layout = fplCompact
    FindPanel.UseExtendedSyntax = True
    LayoutStyle = lsMultiRecordView
    OptionsView.CellAutoHeight = True
    OptionsView.CellTextMaxLineCount = 3
    OptionsView.GridLineColor = clGray
    OptionsView.RowHeaderMinWidth = 0
    OptionsView.RowHeaderWidth = 140
    OptionsView.RowHeight = 22
    OptionsView.ShowRowHeaderFilterButtons = sfbAlways
    OptionsView.ValueWidth = 160
    OptionsView.RecordsInterval = 2
    OptionsBehavior.IncSearch = True
    OptionsBehavior.IncSearchItem = cxDBVerticalGrid1Name
    OptionsBehavior.RowFiltering = bTrue
    Navigator.Buttons.CustomButtons = <>
    ScrollbarAnnotations.Active = True
    ScrollbarAnnotations.CustomAnnotations = <>
    TabOrder = 2
    OnGetScrollbarAnnotationHint = cxDBVerticalGrid1GetScrollbarAnnotationHint
    OnKeyDown = cxDBVerticalGrid1KeyDown
    DataController.DataSource = DataSource1
    Version = 1
    object cxDBVerticalGrid1Name: TcxDBEditorRow
      Properties.Caption = 'Product'
      Properties.DataBinding.FieldName = 'Name'
      Properties.Options.FilterPopup.IncrementalFiltering.Enabled = True
      ID = 0
      ParentID = -1
      Index = 0
      Version = 1
    end
    object cxDBVerticalGrid1Quantity: TcxDBEditorRow
      Properties.Caption = 'Quantity'
      Properties.RepositoryItem = cxEditRepository1SpinItem1
      Properties.DataBinding.FieldName = 'Quantity'
      Properties.Options.FilteringWithFindPanel = False
      ID = 1
      ParentID = -1
      Index = 1
      Version = 1
    end
    object cxDBVerticalGrid1Big: TcxDBEditorRow
      Properties.Caption = 'Big Order'
      Properties.DataBinding.Expression = #1'[Quantity]>10'
      Properties.DataBinding.ValueType = 'Boolean'
      Properties.Options.Editing = False
      Properties.Options.Filtering = False
      ID = 2
      ParentID = -1
      Index = 2
      Version = 1
    end
  end
  object dxMemData1: TdxMemData
    Indexes = <>
    SortOptions = []
    Left = 400
    Top = 128
    object dxMemData1Name: TStringField
      FieldName = 'Name'
      Size = 40
    end
    object dxMemData1Quantity: TIntegerField
      FieldName = 'Quantity'
    end
  end
  object DataSource1: TDataSource
    DataSet = dxMemData1
    Left = 440
    Top = 128
  end
  object cxEditRepository1: TcxEditRepository
    Left = 480
    Top = 128
    PixelsPerInch = 96
    object cxEditRepository1SpinItem1: TcxEditRepositorySpinItem
      Properties.MaxValue = 1000.000000000000000000
    end
  end
```

Units for these classes: `cxFilterControl`, `cxNavigator`, `cxDBVGrid`, `dxmdaset`, `cxEditRepositoryItems`,
`cxSpinEdit`, `dxScrollbarAnnotations` (handler types); field classes (`TStringField`, ...) need `Data.DB`.
Expression rows referencing other rows by caption: [data-binding.md](data-binding.md#calculated-expression-rows);
validation events: [inplace-editors.md](inplace-editors.md#validation); RTTI Inspector with
`InspectedObject = <component>`: [rtti-inspector.md](rtti-inspector.md). **`ConditionalFormatting = { … }`** in
an IDE-written grid block is a binary rule blob — keep it when editing, never hand-write it (add rules in code).
