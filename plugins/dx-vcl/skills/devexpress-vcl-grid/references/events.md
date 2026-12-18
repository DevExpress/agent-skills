# Event Handler Signatures — DevExpress ExpressQuantumGrid (VCL)

A hand-written `OnXxx = Handler` line in the `.dfm` loads only when the form class declares a published
method with the **exact** parameter list (otherwise: `Error reading … Invalid property value`, or the build
fails with `E2009 Incompatible types` when assigned in code). All Delphi signatures below compile against
the installed units (verified). Where the `.dfm` line goes is in the "Block" column.

**C++Builder**: the same parameters with `void __fastcall`, class types as pointers (`TcxCustomGridTableView *Sender`),
`var X: T` → `T &X` (objects: `TcxStyle *&AStyle`), `const AValue: Variant` → `const Variant &AValue`,
`string` → `UnicodeString`, `TShiftState` by value. Declare them in the `__published:` section.

## When You Need This

- Exact event handler signatures (Delphi; C++ mapping) and their `OnXxx` lines in the `.dfm`

## View Events (`TcxCustomGridTableView` / `TcxGridTableView`)

| Event (Block) | Delphi signature |
|---|---|
| `OnCellClick` (View) | `(Sender: TcxCustomGridTableView; ACellViewInfo: TcxGridTableDataCellViewInfo; AButton: TMouseButton; AShift: TShiftState; var AHandled: Boolean)` |
| `OnCellDblClick` (View) | same as `OnCellClick` |
| `OnFocusedRecordChanged` (View) | `(Sender: TcxCustomGridTableView; APrevFocusedRecord, AFocusedRecord: TcxCustomGridRecord; ANewItemRecordFocusingChanged: Boolean)` |
| `OnCanFocusRecord` / `OnCanSelectRecord` (View) | `(Sender: TcxCustomGridTableView; ARecord: TcxCustomGridRecord; var AAllow: Boolean)` |
| `OnSelectionChanged` (View) | `(Sender: TcxCustomGridTableView)` |
| `OnTopRecordIndexChanged` (View) | `(Sender: TObject)` |
| `OnGetCellHeight` (View) | `(Sender: TcxCustomGridTableView; ARecord: TcxCustomGridRecord; AItem: TcxCustomGridTableItem; ACellViewInfo: TcxGridTableDataCellViewInfo; var AHeight: Integer)` |
| `OnInitEdit` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem; AEdit: TcxCustomEdit)` |
| `OnColumnHeaderClick` (View) | `(Sender: TcxGridTableView; AColumn: TcxGridColumn)` |
| `OnDetachedEditFormInitialize` (View) | `(Sender: TcxGridTableView; AForm: TForm)` — modal Edit Form; for example, `AForm.BorderStyle := bsDialog` |
| `OnGetScrollbarAnnotationHint` (View) | `(Sender: TcxCustomGridTableView; AAnnotationRowIndexLists: TdxScrollbarAnnotationRowIndexLists; var AHint: string)` (unit `dxScrollbarAnnotations`) |
| `Styles.OnGetContentStyle` (View `Styles.` line) | `(Sender: TcxCustomGridTableView; ARecord: TcxCustomGridRecord; AItem: TcxCustomGridTableItem; var AStyle: TcxStyle)` |
| `Styles.OnGetHeaderStyle` (View `Styles.` line) | `(Sender: TcxGridTableView; AColumn: TcxGridColumn; var AStyle: TcxStyle)` — `AColumn` can be `nil` |
| `OnFocusedItemChanged` (View) | `(Sender: TcxCustomGridTableView; APrevFocusedItem, AFocusedItem: TcxCustomGridTableItem)` — the focused column changed (click, Tab, arrows); `AFocusedItem` can be `nil` |
| `OnEditing` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem; var AAllow: Boolean)` — `AAllow := False` blocks the editor; focus and copy still work ([editing-patterns.md](editing-patterns.md#read-only-records-that-stay-focusable)) |
| `OnEditChanged` / `OnEditValueChanged` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem)` — every change of the open editor (live text: `Sender.Controller.EditingController.Edit.EditingValue`) / the edit value changed, fired **before** the grid stores it ([editing-patterns.md](editing-patterns.md#writing-cells-of-the-edited-record-without-posting)) |
| `OnEditKeyDown` / `OnEditKeyUp` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem; AEdit: TcxCustomEdit; var Key: Word; Shift: TShiftState)` — keys in the open editor (unit `cxEdit`) |
| `OnEditKeyPress` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem; AEdit: TcxCustomEdit; var Key: Char)` |
| `OnInitEditValue` (View) | `(Sender: TcxCustomGridTableView; AItem: TcxCustomGridTableItem; AEdit: TcxCustomEdit; var AValue: TcxEditValue)` — the value an editor opens with |
| `OnColumnPosChanged` / `OnColumnSizeChanged` (Table/Banded View) | `(Sender: TcxGridTableView; AColumn: TcxGridColumn)` — the user moved / resized a column (for example, save the layout) |
| `OnMouseDown` / `OnMouseUp` (View) | `(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer)` — `Sender` is the `TcxGridSite` (all mouse/key events in this row group) |
| `OnMouseMove` (View) | `(Sender: TObject; Shift: TShiftState; X, Y: Integer)` — hot-tracked record: hit test `TcxGridSite(Sender).ViewInfo.GetHitTest(X, Y)` ([find-panel-and-navigation.md](find-panel-and-navigation.md#record-and-level-navigation)) |
| `OnMouseEnter` / `OnMouseLeave` / `OnDblClick` (View) | `(Sender: TObject)` — `OnMouseLeave` resets hover-dependent UI |
| `OnKeyDown` / `OnKeyUp` (View) | `(Sender: TObject; var Key: Word; Shift: TShiftState)` — keys while no editor is open |
| `OnStartDrag` / `OnDragOver` / `OnEndDrag` (View) | the standard VCL signatures (`TStartDragEvent`, `TDragOverEvent`, `TEndDragEvent`); `Sender` is the `TcxGridSite` |

## Item (Column / Row) Events

| Event (Block = column/row) | Delphi signature |
|---|---|
| `OnGetDisplayText` | `(Sender: TcxCustomGridTableItem; ARecord: TcxCustomGridRecord; var AText: string)` — paint-time text only; `DisplayTexts[]` is not affected |
| `OnGetFilterDisplayText` | `(Sender: TcxCustomGridTableItem; const AValue: Variant; var ADisplayText: string)` |
| `OnGetProperties` / `OnGetPropertiesForEdit` | `(Sender: TcxCustomGridTableItem; ARecord: TcxCustomGridRecord; var AProperties: TcxCustomEditProperties)` |
| `OnGetCellHint` | `(Sender: TcxCustomGridTableItem; ARecord: TcxCustomGridRecord; ACellViewInfo: TcxGridTableDataCellViewInfo; const AMousePos: TPoint; var AHintText: TCaption; var AIsHintMultiLine: Boolean; var AHintTextRect: TRect)` (needs `OptionsBehavior.CellHints = True`) |
| `OnValidateDrawValue` | `(Sender: TcxCustomGridTableItem; ARecord: TcxCustomGridRecord; const AValue: TcxEditValue; AData: TcxEditValidateInfo)` (unit `cxEdit`) |
| `OnGetFilterValues` | `(Sender: TcxCustomGridTableItem; AValueList: TcxDataFilterValueList)` |
| `OnUserFiltering` | `(Sender: TcxCustomGridTableItem; const AValue: Variant; const ADisplayText: string)` |

## Data Controller Events (`DataController.OnXxx = …` line in the View block)

| Event | Delphi signature |
|---|---|
| `OnCompare` | `(ADataController: TcxCustomDataController; ARecordIndex1, ARecordIndex2, AItemIndex: Integer; const V1, V2: Variant; var Compare: Integer)` |
| `OnDetailExpanded` / `OnDetailCollapsed` | `(ADataController: TcxCustomDataController; ARecordIndex: Integer)` |
| `OnDetailExpanding` / `OnDetailCollapsing` | `(ADataController: TcxCustomDataController; ARecordIndex: Integer; var AAllow: Boolean)` |
| `OnDetailHasChildren` (DB Views only) | `(Sender: TcxDBDataController; ARecordIndex, ARelationIndex: Integer; const AMasterDetailKeyFieldNames: string; const AMasterDetailKeyValues: Variant; var HasChildren: Boolean)` (unit `cxDBData`) |
| `OnFilterRecord` | `(ADataController: TcxCustomDataController; ARecordIndex: Integer; var Accept: Boolean)` |
| `Summary.OnAfterSummary` / summary items' `OnSummary` | [summaries-custom-and-detail.md](summaries-custom-and-detail.md#custom-summary-events) |
| `OnGroupingChanged` / `OnSortingChanged` | `(Sender: TObject)` |
| Not in DB Views: `OnBeforePost`, `OnAfterPost`, `OnNewRecord`, `OnRecordChanged`, `OnBeforeInsert`, … | Published only on unbound/provider Views (`TcxGridTableView`); a DB View's controller neither publishes nor calls them — use the dataset's `BeforePost`/`OnNewRecord` ([editing-patterns.md](editing-patterns.md#validation-and-new-record-defaults-in-bound-mode)) |
| Summary item `OnGetText` (`OnGetText = …` line inside the `item` of `Summary.FooterSummaryItems`/`DefaultGroupSummaryItems`/`SummaryGroups[].SummaryItems`) | `(Sender: TcxDataSummaryItem; const AValue: Variant; AIsFooter: Boolean; var AText: string)` (unit `cxCustomData`) — `AText` arrives formatted; `#13#10` breaks the line when `OptionsView.FooterAutoHeight = True` |

## Custom Draw Events

Set `ADone := True` only when the handler paints the element itself; change `AViewInfo` properties (`Text`,
`AlignmentHorz`, `AlignmentVert`) and leave `ADone` `False` to keep the default painting with your values.

| Event (Block) | Delphi signature |
|---|---|
| `OnCustomDrawCell` (View or column) | `(Sender: TcxCustomGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxGridTableDataCellViewInfo; var ADone: Boolean)` |
| `OnCustomDrawGroupCell` (View) | `(Sender: TcxCustomGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxGridTableCellViewInfo; var ADone: Boolean)` |
| `OnCustomDrawIndicatorCell` (View) | `(Sender: TcxGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxCustomGridIndicatorItemViewInfo; var ADone: Boolean)` |
| `RowLayout.OnCustomDrawRowHotTrack` / `OnCustomDrawRowSelection` (View) | `(Sender: TcxGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxCustomGridCellViewInfo; var ADone: Boolean)` |
| `OnCustomDrawColumnHeader` / `OnCustomDrawFooterCell` (View); `OnCustomDrawHeader` / `OnCustomDrawFooterCell` (column) | `(Sender: TcxGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxGridColumnHeaderViewInfo; var ADone: Boolean)` — for a footer cell, `AViewInfo` is a `TcxGridFooterCellViewInfo` (`SummaryItem`) |
| `OnCustomDrawGroupSummaryCell` (View or column) | `(Sender: TObject; ACanvas: TcxCanvas; ARow: TcxGridGroupRow; AColumn: TcxGridColumn; ASummaryItem: TcxDataSummaryItem; AViewInfo: TcxCustomGridViewCellViewInfo; var ADone: Boolean)` |
| `OnCustomDrawPartBackground` (View) | `(Sender: TcxCustomGridTableView; ACanvas: TcxCanvas; AViewInfo: TcxCustomGridCellViewInfo; var ADone: Boolean)` |
| `OnCustomDrawBandHeader` (Banded View) | `(Sender: TcxGridBandedTableView; ACanvas: TcxCanvas; AViewInfo: TcxGridBandHeaderViewInfo; var ADone: Boolean)` |
| `OnCustomDrawRecordCaption` (Layout View) | `(Sender: TcxGridLayoutView; ACanvas: TcxCanvas; AViewInfo: TcxGridLayoutViewRecordCaptionViewInfo; var ADone: Boolean)` — `AViewInfo.GridRecord`, writable `AViewInfo.Text` |

Right-align only the first footer summary at draw time (verified):

```delphi
procedure TForm1.tvSalesCustomDrawFooterCell(Sender: TcxGridTableView; ACanvas: TcxCanvas;
  AViewInfo: TcxGridColumnHeaderViewInfo; var ADone: Boolean);
begin
  if (AViewInfo is TcxGridFooterCellViewInfo) and
     (TcxGridFooterCellViewInfo(AViewInfo).SummaryItem.Index = 0) then
    AViewInfo.AlignmentHorz := taRightJustify;
end;
```

```cpp
void __fastcall TForm1::tvSalesCustomDrawFooterCell(TcxGridTableView *Sender, TcxCanvas *ACanvas,
  TcxGridColumnHeaderViewInfo *AViewInfo, bool &ADone)
{
  TcxGridFooterCellViewInfo *AFooter = dynamic_cast<TcxGridFooterCellViewInfo *>(AViewInfo);
  if (AFooter && AFooter->SummaryItem->Index == 0)
    AViewInfo->AlignmentHorz = taRightJustify;
}
```

## Grid, Chart, and Popup Menu Events

| Event (Block) | Delphi signature |
|---|---|
| `OnActiveTabChanged` (`TcxGrid`) | `(Sender: TcxCustomGrid; ALevel: TcxGridLevel)` |
| `OnFocusedViewChanged` (`TcxGrid`) | `(Sender: TcxCustomGrid; APrevFocusedView, AFocusedView: TcxCustomGridView)` |
| `Styles.OnGetTabStyle` (`TcxGridLevel`) | `(Sender, ATabLevel: TcxGridLevel; var AStyle: TcxStyle)` (`var`, as in the other style events) |
| `OnActiveDiagramChanged` (Chart View) | `(Sender: TcxGridChartView; ADiagram: TcxGridChartDiagram)` |
| `Diagram<Kind>.OnCustomDrawValue` (Chart View; for example, `DiagramStackedBar.OnCustomDrawValue`) | `(Sender: TcxGridChartDiagram; ACanvas: TcxCanvas; AViewInfo: TcxGridChartDiagramValueViewInfo; var ADone: Boolean)` |
| `OnPopup` (`TcxGridPopupMenu`) | `(ASenderMenu: TComponent; AHitTest: TcxCustomGridHitTest; X, Y: Integer; var AllowPopup: Boolean)` |
| `Navigator.Buttons.OnButtonClick` (View) | `(Sender: TObject; AButtonIndex: Integer; var ADone: Boolean)` — custom buttons start at `NavigatorButtonCount` (unit `cxNavigator`) ([find-panel-and-navigation.md](find-panel-and-navigation.md#view-navigator-and-custom-buttons)) |

**Detail Views**: events assigned on a detail (pattern) View fire on its **clones** — `Sender` is the clone that
belongs to one master row, not the pattern component; `Sender.MasterGridRecord` is that master row
([master-detail-and-levels.md](master-detail-and-levels.md#detail-view-events-and-the-master-row)).

Sample (Delphi) — a published handler and its `.dfm` line `OnCellClick = tvOrdersCellClick` in the View block:

```delphi
procedure TForm1.tvOrdersCellClick(Sender: TcxCustomGridTableView;
  ACellViewInfo: TcxGridTableDataCellViewInfo; AButton: TMouseButton;
  AShift: TShiftState; var AHandled: Boolean);
begin
  AHandled := ACellViewInfo.Item = tvOrdersFlag;  // True suppresses the default click processing
end;
```

```cpp
void __fastcall TForm1::tvOrdersCellClick(TcxCustomGridTableView *Sender,
  TcxGridTableDataCellViewInfo *ACellViewInfo, TMouseButton AButton,
  TShiftState AShift, bool &AHandled)
{
  AHandled = ACellViewInfo->Item == tvOrdersFlag;
}
```
