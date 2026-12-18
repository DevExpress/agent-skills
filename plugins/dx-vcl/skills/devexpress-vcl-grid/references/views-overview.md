# Views Overview — DevExpress ExpressQuantumGrid (VCL)

`TcxGrid` renders data through a **View** assigned to a `TcxGridLevel.GridView`. Banded Table and Card
Views: [banded-and-card-views.md](banded-and-card-views.md).

## When You Need This

- Pick a View class/unit
- Chart View series and diagrams
- WinExplorer View
- Pattern vs. clone Views

## View Types

| View | Unbound class | Data-aware class | Unit (unbound / data-aware) | Renders |
|---|---|---|---|---|
| Table | `TcxGridTableView` | `TcxGridDBTableView` | `cxGridTableView` / `cxGridDBTableView` | Rows and columns |
| Banded Table | `TcxGridBandedTableView` | `TcxGridDBBandedTableView` | `cxGridBandedTableView` / `cxGridDBBandedTableView` | Columns grouped under `TcxGridBand` headers (fixed/nested bands, multi-row) |
| Card | `TcxGridCardView` | `TcxGridDBCardView` | `cxGridCardView` / `cxGridDBCardView` | One card per record; rows stacked inside |
| Layout | `TcxGridLayoutView` | `TcxGridDBLayoutView` | `cxGridLayoutView` / `cxGridDBLayoutView` | Cards built on ExpressLayoutControl (groups, tabs, spans, runtime rearrangement, Carousel) |
| Chart | `TcxGridChartView` | `TcxGridDBChartView` | `cxGridChartView` / `cxGridDBChartView` | Categories + series in column/bar/line/area/pie/stacked diagrams |
| WinExplorer | `TcxGridWinExplorerView` | `TcxGridDBWinExplorerView` | `cxGridWinExplorerView` / `cxGridDBWinExplorerView` | Explorer-style image gallery, 7 display modes |
| Server Mode Table / Banded | — | `TcxGridServerModeTableView` / `TcxGridServerModeBandedTableView` | `cxGridServerModeTableView` / `cxGridServerModeBandedTableView` | Table/Banded View over a server-mode data source ([data-binding-modes.md](data-binding-modes.md#server-mode)) |

Base classes: `TcxCustomGridView` (`cxGridCustomView`) → `TcxCustomGridTableView`
(`cxGridCustomTableView`, adds items, grouping, filtering) → Table/Banded/Card/Layout/WinExplorer.

Create any View with `Grid.CreateView(<class>)` and assign it to a level (see the
[Quick Start](../SKILL.md#quick-start-example); swap the class name and unit).

## Chart View

Items are code-driven (no end-user data entry). Create series and categories, then populate values.

**Unbound:**

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ASeries: TcxGridChartSeries;
  ACategoryIndex: Integer;
begin
  chvCars.ClearSeries;
  ASeries := chvCars.CreateSeries;
  ASeries.DisplayText := 'Cyl';
  ASeries.DataBinding.ValueType := 'Smallint';
  ACategoryIndex := ASeries.AddValue(6);          // Adds a category
  ASeries := chvCars.CreateSeries;
  ASeries.DisplayText := 'Liter';
  chvCars.ViewData.Values[ASeries.Index, ACategoryIndex] := 3;
  chvCars.Categories.Values[ACategoryIndex] := 'BMW 530i';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
chvCars->ClearSeries();
TcxGridChartSeries *ASeries = chvCars->CreateSeries();
ASeries->DisplayText = "Cyl";
ASeries->DataBinding->ValueType = "Smallint";
int ACategoryIndex = ASeries->AddValue(6);       // Adds a category
ASeries = chvCars->CreateSeries();
ASeries->DisplayText = "Liter";
chvCars->ViewData->Values[ASeries->Index][ACategoryIndex] = 3;
chvCars->Categories->Values[ACategoryIndex] = "BMW 530i";
```

***

**Data-aware** (bind categories/series to fields; values come from the dataset):

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ASeries: TcxGridDBChartSeries;
begin
  chvDBCars.DataController.DataSource := dsCars;
  chvDBCars.Categories.DataBinding.FieldName := 'Model';
  chvDBCars.ClearSeries;
  ASeries := chvDBCars.CreateSeries;
  ASeries.DataBinding.FieldName := 'CYL';
  ASeries := chvDBCars.CreateSeries;
  ASeries.DataBinding.FieldName := 'LITER';
  ASeries.SortOrder := soAscending;  // Sorts categories by this series' values
end;
```

# [C++](#tab/tabid-cpp)
```cpp
chvDBCars->DataController->DataSource = dsCars;
chvDBCars->Categories->DataBinding->FieldName = "Model";
chvDBCars->ClearSeries();
TcxGridDBChartSeries *ASeries = chvDBCars->CreateSeries();
ASeries->DataBinding->FieldName = "CYL";
ASeries = chvDBCars->CreateSeries();
ASeries->DataBinding->FieldName = "LITER";
ASeries->SortOrder = soAscending;  // Sorts categories by this series' values
```

***

To add a record through a DB Chart View: `DataController.Append`, assign
`Series.DataBinding.Field.AsXxx` / `Categories.DataBinding.Field.AsString`, then `DataController.Post`.

**Diagrams and chart elements** (the column diagram is active by default):

# [Delphi](#tab/tabid-delphi)
```delphi
chvCars.DiagramBar.Active := True;                    // or chvCars.ActiveDiagram := chvCars.DiagramBar
chvCars.Legend.Position := cppBottom;                 // cppDefault/cppNone/cppLeft/cppTop/cppRight/cppBottom
chvCars.Legend.Border := lbSingle;                    // lbDefault/lbNone/lbSingle
chvCars.Title.Text := 'Saloon Cars';
chvCars.DiagramBar.AxisCategory.Title.Text := 'Car Models';
chvCars.DiagramBar.Values.CaptionPosition := cdvcpOutsideEnd; // value labels
chvCars.Styles.Title := ChartTitleStyle;              // a TcxStyle
```

# [C++](#tab/tabid-cpp)
```cpp
chvCars->DiagramBar->Active = true;
chvCars->Legend->Position = cppBottom;
chvCars->Legend->Border = lbSingle;
chvCars->Title->Text = "Saloon Cars";
chvCars->DiagramBar->AxisCategory->Title->Text = "Car Models";
chvCars->DiagramBar->Values->CaptionPosition = cdvcpOutsideEnd;
chvCars->Styles->Title = ChartTitleStyle;
```

***

Diagram properties: `DiagramColumn`, `DiagramBar`, `DiagramLine`, `DiagramArea`, `DiagramPie`,
`DiagramStackedBar`, `DiagramStackedColumn`, `DiagramStackedArea` (all in `Diagrams`). A diagram's own
legend/axis settings override the View-level ones. Value-caption positions:
`cdvcpNone`/`cdvcpInsideBase`/`cdvcpCenter`/`cdvcpInsideEnd`/`cdvcpOutsideEnd`. Data groups and
drill-down: [advanced-features.md](advanced-features.md#chart-view-data-groups-and-drill-down). Rebuild a chart
in code with `ClearSeries`/`ClearDataGroups`, then `CreateDataGroup`/`CreateSeries`.

### Chart View in the `.dfm` (verified)

A DB Chart View block lives in the `TcxGrid` like any View; series are `TcxGridDBChartSeries` child blocks (field +
form declaration each); a second root level with a Table View over the same `TDataSource` shows the raw data in
another tab (`RootLevelOptions.DetailTabsPosition = dtpTop` on the grid).

```dfm
    object chvSales: TcxGridDBChartView
      Categories.DataBinding.FieldName = 'Country'
      DataController.DataSource = dsSales
      DiagramColumn.Active = True
      DiagramLine.Values.MarkerStyle = cmsCircle
      DiagramPie.Values.CaptionPosition = pdvcpOutsideEnd
      DiagramPie.Values.CaptionItems = [pdvciValue, pdvciPercentage]
      DiagramStackedColumn.StackedStyle = sdsSideBySide
      Legend.Alignment = cpaStart
      OptionsBehavior.ValueHotTrack = vhAlways
      Title.Text = 'Sales'
      ToolBox.CustomizeButton = True
      ToolBox.DiagramSelector = True
      OnActiveDiagramChanged = chvSalesActiveDiagramChanged
      object chvSalesAmount: TcxGridDBChartSeries
        DataBinding.FieldName = 'Amount'
      end
      object chvSalesQty: TcxGridDBChartSeries
        DataBinding.FieldName = 'Qty'
        GroupIndex = 1
        GroupSummaryKind = skMax
      end
    end
```

Units: `cxGridChartView`, `cxGridDBChartView`. One `Diagram<Kind>.Active = True` line picks the initial diagram;
`ToolBox.DiagramSelector` lets users switch, `ToolBox.CustomizeButton` opens the chart customization form.
Other diagram options: `StackedStyle` (`sdsDefault`/`sds100Percent`/`sdsSideBySide`/`sdsSideBySide100Percent`; a
series' `GroupIndex` puts it into a separate side-by-side stack), `Values.VaryColorsByCategory`, area/line
`Values.MarkerStyle` (`cmsNone`/`cmsSquare`/`cmsTriangle`/`cmsDiamond`/`cmsCircle`), `Values.CaptionPosition`
(line/area: `ldvcpNone`/`ldvcpAbove`/`ldvcpAboveRight`/…; pie: `pdvcpNone`/`pdvcpCenter`/`pdvcpInsideEnd`/
`pdvcpOutsideEnd`/`pdvcpOutsideEndWithLeaderLines`), pie `Values.CaptionItems` (`pdvciCategory`/`pdvciValue`/
`pdvciPercentage`) and `SeriesColumnCount`, area `Transparency` (0–255), line/area `EmptyPointsDisplayMode =
epdmGap`, `AxisValue.MinMaxValues = mmvAuto` (`mmvZeroBasedAuto` default/`mmvCustom`), `Legend.Alignment`
(`cpaDefault`/`cpaStart`/`cpaCenter`/`cpaEnd`), `OptionsBehavior.ValueHotTrack` (`vhDefault`/`vhNever`/`vhAlways`).
Custom-paint bars/columns with `Diagram<Kind>.OnCustomDrawValue`; react to the user's diagram switch with
`OnActiveDiagramChanged` (`ADiagram.DisplayText` is the diagram's name; signatures in [events.md](events.md)).

## Layout View

Card-style View built on ExpressLayoutControl (view modes, carousel, card captions, item captions, scrolling, the
`.dfm` layout items, groups in code): [layout-view.md](layout-view.md).

## WinExplorer View

Shows at most 5 record elements mapped through `ItemSet`: `TextItem`, `DescriptionItem` (Tiles/Content
modes), `CheckBoxItem` (`OptionsView.ShowItemCheckBoxes`), `GroupItem` (`OptionsView.ShowExpandButtons`),
and an image item — `SmallImageItem`/`MediumImageItem`/`LargeImageItem`/`ExtraLargeImageItem` (graphic
values) or `*ImageIndexItem` (indexes into `ImageSet.SmallImages`/`MediumImages`/...).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridDBWinExplorerView;

var
  AText, AImage: TcxGridDBWinExplorerViewItem;
begin
  AText := wevCars.CreateItem;
  AText.DataBinding.FieldName := 'Model';
  AImage := wevCars.CreateItem;
  AImage.DataBinding.FieldName := 'Image';
  wevCars.ItemSet.TextItem := AText;
  wevCars.ItemSet.LargeImageItem := AImage;
  wevCars.ActiveDisplayMode := dmLargeImages;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridDBWinExplorerView.hpp"
#pragma link "cxGridDBWinExplorerView"

TcxGridDBWinExplorerViewItem *AText = wevCars->CreateItem();
AText->DataBinding->FieldName = "Model";
TcxGridDBWinExplorerViewItem *AImage = wevCars->CreateItem();
AImage->DataBinding->FieldName = "Image";
wevCars->ItemSet->TextItem = AText;
wevCars->ItemSet->LargeImageItem = AImage;
wevCars->ActiveDisplayMode = dmLargeImages;
```

***

`ActiveDisplayMode`: `dmSmallImages`, `dmMediumImages`, `dmLargeImages`, `dmExtraLargeImages`,
`dmList`, `dmTiles`, `dmContent` (default). Per-mode settings live in `DisplayModes.<Mode>`
(`ImageSize`, `RecordWidth`, `ShowItemDescriptions`, `Active`). A missing image size falls back to the
next larger (then smaller) available image.

**In the `.dfm`** (verified; units `cxGridWinExplorerView`, `cxGridDBWinExplorerView`), `ItemSet.*` lines reference
item blocks of the same View:

```dfm
    object wevCars: TcxGridDBWinExplorerView
      ActiveDisplayMode = dmTiles
      DataController.DataSource = dsCars
      ItemSet.CheckBoxItem = wevCarsInStock
      ItemSet.DescriptionItem = wevCarsCategory
      ItemSet.GroupItem = wevCarsCategory
      ItemSet.TextItem = wevCarsName
      OptionsView.ShowExpandButtons = True
      OptionsView.ShowItemCheckBoxes = True
      DisplayModes.Tiles.RecordWidth = 260
      DisplayModes.LargeImages.ImageSize.Height = 76
      DisplayModes.LargeImages.ImageSize.Width = 100
      object wevCarsName: TcxGridDBWinExplorerViewItem
        DataBinding.FieldName = 'Name'
      end
      object wevCarsCategory: TcxGridDBWinExplorerViewItem
        DataBinding.FieldName = 'Category'
      end
      object wevCarsInStock: TcxGridDBWinExplorerViewItem
        DataBinding.FieldName = 'InStock'
      end
    end
```

Image items get `PropertiesClassName = 'TcxImageProperties'` (+ `Properties.GraphicClassName = 'TdxSmartImage'`)
or a `RepositoryItem`. Change grouping/sorting at run time inside `BeginGroupingUpdate`/`EndGroupingUpdate`
(`BeginSortingUpdate`/`EndSortingUpdate`): set `ItemSet.GroupItem` (`nil` = no groups) and the item's `SortOrder`.
`OptionsBehavior.HotTrack`, `OptionsView.FocusRect := False`, `OptionsView.CellEndEllipsis` tune the look.
Record under the mouse: `wevCars.GetHitTest(X, Y).ViewInfo` is a `TcxGridWinExplorerViewRecordViewInfo` (or a
`TcxGridWinExplorerViewCustomCellViewInfo`, whose `RecordViewInfo` is it) with `GridRecord` and `ClientBounds`.

## Pattern and Clone Views

- Views assigned to levels (in the `.dfm` or code) are **Pattern Views**; in master-detail, each expanded
  master row shows a **Clone** created from the detail pattern, so configure the detail pattern View.
- Clones can be customized independently (e.g., filter one detail) or kept in sync with the pattern's
  `Synchronization` property.
- Several pattern Views per level: choose at runtime in `TcxGridLevel.OnGetGridView`.
- Runtime access: `Grid.FocusedView` (focused clone); pattern `Clones[]`/`CloneCount`; a clone's
  `MasterGridView`/`MasterGridRecord`/`MasterGridRecordIndex`.

Hierarchy setup: [master-detail-and-levels.md](master-detail-and-levels.md).
