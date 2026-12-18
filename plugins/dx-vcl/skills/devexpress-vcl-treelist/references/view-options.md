# View Options (`OptionsView`) — DevExpress ExpressQuantumTreeList (VCL)

The `OptionsView` properties of a tree list. Look and feel, styles, conditional formatting, and custom draw are in [appearance-and-custom-draw.md](appearance-and-custom-draw.md).

## When You Need This

- Show or hide headers, the indicator, grid lines, tree lines, or the root node
- Turn on column auto width, cell auto height, bands, check groups, or a categorized column

## View Options (`OptionsView`)

| Property | Default | Description |
|---|---|---|
| `Headers` | `True` | Column header panel |
| `Indicator` | `False` | Node indicator column (focus/selection marks) |
| `GridLines` | `tlglNone` | `tlglHorz`, `tlglVert`, `tlglBoth` |
| `TreeLineStyle` | `tllsDot` | `tllsNone`, `tllsSolid` |
| `ShowRoot` / `Buttons` | `True` | Expand buttons for root nodes / all nodes |
| `ColumnAutoWidth` | `False` | Fit columns to the control width |
| `Bands`, `Footer`, `GroupFooters` | off | See [columns-and-bands.md](columns-and-bands.md#bands), [summaries-and-formatting.md](summaries-and-formatting.md) |
| `CheckGroups` | `False` | Node check boxes/radio buttons |
| `DynamicIndent` | `False` | Indent width adapts to images shown |
| `PaintStyle` | `tlpsStandard` | `tlpsCategorized`: each parent node (`HasChildren`) is a **group row** — one cell across the node showing `CategorizedColumn` (default: first column); `Node.IsGroupNode` is then `True` for parents, override per node with `OnIsGroupNode(Sender: TcxCustomTreeList; ANode: TcxTreeListNode; var IsGroup: Boolean)` |
| `CategorizedColumn` | `nil` | Column whose value a group row shows (`.dfm`: `OptionsView.CategorizedColumn = cxTreeList1Name`) |
| `CellAutoHeight` | `False` | Rows grow to fit wrapped text and large level images |
| `GridLineColor` / `TreeLineColor` | `clDefault` | Line colors |
| `IndicatorWidth` | 12 | Indicator column width |
| `DynamicFocusedStateImages` | `False` | Show the state image only on the focused node |

**Preview** (`TreeList.Preview`): `Column` (column whose text spans the node, typically a memo), `Visible` (default `False`), `Place` (`tlppBottom`/`tlppTop`), `MaxLineCount` (3), `AutoHeight` (`True`).

**Node images**: assign a `TImageList` to `TreeList.Images` (and `StateImages` for state images); then set node `ImageIndex`/`SelectedIndex`/`StateIndex` (unbound), map fields with `DataController.ImageIndexField`/`StateIndexField` (bound), or handle `OnGetNodeImageIndex` (any mode).

Group rows in categorized mode usually get their own style and no editing: in `Styles.OnGetContentStyle`
return a bold style when `ANode.IsGroupNode`; in `OnEditing` set `Allow := Allow and not Sender.FocusedNode.IsGroupNode`;
in `OnSummary` set `OutArguments.Done := True` for group nodes so they are not counted.

Image kinds (`TcxTreeListImageIndexType`) requested by `OnGetNodeImageIndex`: `tlitImageIndex` (normal),
`tlitSelectedIndex` (focused node), `tlitStateIndex` (from `StateImages`, drawn left of the image),
`tlitOverlayIndex` (an `Images` image drawn over the node image), `tlitOverlayStateIndex` (a `StateImages` image
over the state image); `-1` = none. Unbound nodes also have the matching `OverlayIndex`/`OverlayStateIndex`
properties. After changing what the handler returns, call `TreeList.FullRefresh`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxDBTreeList1GetNodeImageIndex(Sender: TcxCustomTreeList;
  ANode: TcxTreeListNode; AIndexType: TcxTreeListImageIndexType; var AIndex: TImageIndex);
begin
  case AIndexType of
    tlitImageIndex, tlitSelectedIndex: AIndex := clnImageIndex.Values[ANode];
    tlitStateIndex: AIndex := clnComplete.Values[ANode] div 10;      // progress icon 0..10
    tlitOverlayIndex: if clnDone.Values[ANode] = True then AIndex := 7 else AIndex := -1;
    tlitOverlayStateIndex: AIndex := -1;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxDBTreeList1GetNodeImageIndex(TcxCustomTreeList *Sender,
  TcxTreeListNode *ANode, TcxTreeListImageIndexType AIndexType, TImageIndex &AIndex)
{
  switch (AIndexType) {
    case tlitImageIndex:
    case tlitSelectedIndex: AIndex = clnImageIndex->Values[ANode]; break;
    case tlitStateIndex: AIndex = int(clnComplete->Values[ANode]) / 10; break;
    case tlitOverlayIndex: AIndex = bool(clnDone->Values[ANode]) ? 7 : -1; break;
    default: AIndex = -1;
  }
}
```

***

**Different image lists per level** (for example, large images for root nodes): handle
`OnGetLevelImages(Sender: TcxCustomTreeList; ALevel: Integer; var AImages, AStateImages: TCustomImageList)`
(C++: `TCustomImageList *&AImages, TCustomImageList *&AStateImages`) and assign `AImages` for the level;
`OptionsView.CellAutoHeight := True` lets rows grow with larger images.
