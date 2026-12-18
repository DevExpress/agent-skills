# Nodes, Values, and Selection — DevExpress ExpressQuantumTreeList (VCL)

Member overview: [key-api.md](key-api.md#tcxtreelistnode-unit-cxtl) (`TcxTreeListNode` table). Node classes: `TcxTreeListNode` (base), `TcxUnboundTreeListNode`, `TcxDBTreeListNode` (`cxDBTL`), `TcxVirtualTreeListNode` (`cxTLData`).

## When You Need This

- Read/write values (`Values`/`Texts`, `Edit`/`Post`)
- Iterate, locate (`FindNodeByText`), focus, multi-select, expand, hide, delete nodes
- Node check boxes/radio groups

## Cell Values

A cell is addressed by node + column. Always index with `Column.ItemIndex` (stable), not `Column.Index` (changes when columns are reordered). `Values[]` is a `Variant`; `Texts[]` is the display string.

# [Delphi](#tab/tabid-delphi)
```delphi
Edit1.Text := ANode.Texts[colName.ItemIndex];
ANode.Values[colBudget.ItemIndex] := 50000;   // unbound: stored immediately
```

# [C++](#tab/tabid-cpp)
```cpp
Edit1->Text = ANode->Texts[colName->ItemIndex];
ANode->Values[colBudget->ItemIndex] = 50000;
```

***

**Data-aware tree lists**: assigning `Values` only updates the data controller's cache, not the dataset. Change data through `TField` methods, or for the focused node via the data controller:

# [Delphi](#tab/tabid-delphi)
```delphi
cxDBTreeList1.DataController.Edit;
cxDBTreeList1.FocusedNode.Values[col1.ItemIndex] := 'New Value';
cxDBTreeList1.DataController.Post;
```

# [C++](#tab/tabid-cpp)
```cpp
cxDBTreeList1->DataController->Edit();
cxDBTreeList1->FocusedNode->Values[col1->ItemIndex] = "New Value";
cxDBTreeList1->DataController->Post();
```

***

Read-only settings (`OptionsData.Editing`, `Column.Options.Editing`/`Focusing`): [columns-and-bands.md](columns-and-bands.md#in-place-editors-and-read-only-columns).

## Navigating and Locating Nodes

| Member | Description |
|---|---|
| `TreeList.Items[i]` / `Count` | Root-level nodes |
| `TreeList.AbsoluteItems[i]` / `AbsoluteCount` | Every node (there is no `Nodes` property) |
| `TreeList.Root` | Hidden parent of root nodes (`Level = -1`) |
| `GetNext` / `GetPrev` | Next/previous node in depth-first order |
| `GetNextVisible` / `GetPrevVisible` | Same, skipping collapsed subtrees |
| `getFirstChild` / `GetLastChild`, `getNextSibling` / `getPrevSibling` | Children / siblings |
| `Parent`, `Level`, `HasAsParent(ANode)` | Ancestry |
| `MakeVisible` (node and column) | Scroll into view, expanding parents |
| `TreeList.FindNodeByText(AText, AColumn)` | First node whose cell text matches (full signature below) |
| `TreeList.AbsoluteVisibleItems[i]` / `AbsoluteVisibleCount` | Nodes currently displayed (expanded parents, not filtered out), in display order |
| `Node.IsVisible` | `True` if all parents are expanded — ignores `Visible` and filtering |
| `Node.IsHidden` | `True` if the node or an ancestor has `Visible = False` or is filtered out (verified) |

`FindNodeByText(const AText: string; AColumn: TcxTreeListColumn; AStartNode: TcxTreeListNode = nil; AExpandedOnly: Boolean = False; AForward: Boolean = True; ACaseSensitive: Boolean = True; AMode: TcxTreeListFindMode = tlfmNormal; ALikeParams: TcxTreeListLikeParams = nil; AIgnoreStartNode: Boolean = False): TcxTreeListNode` — `AMode`: `tlfmNormal` (cell text contains `AText`), `tlfmLike` (`%` / `_` wildcards), `tlfmExact` (whole text). Verified: `FindNodeByText('%an%', colName, nil, False, True, False, tlfmLike)`. Pass the focused node as `AStartNode` with `AIgnoreStartNode = True` for "find next"; to show a hit inside collapsed parents, call `ANode.MakeVisible` (or expand its `Parent` chain) and set `TreeList.FocusedNode := ANode`.

`Column.Values[ANode]` (read/write) is the column-side form of `ANode.Values[Column.ItemIndex]`.

Search one column from the focused node and focus the match (from the docs' example):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.SearchByColumn(AColumn: TcxTreeListColumn; const AText: string);
var
  ANode: TcxTreeListNode;
begin
  ANode := cxTreeList1.FocusedNode;
  while ANode <> nil do
  begin
    if Pos(UpperCase(AText), UpperCase(ANode.Texts[AColumn.ItemIndex])) <> 0 then
    begin
      AColumn.Focused := True;
      ANode.Focused := True;
      ANode.MakeVisible;
      Break;
    end;
    ANode := ANode.GetNext;  // GetNextVisible to skip collapsed nodes
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::SearchByColumn(TcxTreeListColumn *AColumn, const String AText)
{
  TcxTreeListNode *ANode = cxTreeList1->FocusedNode;
  while (ANode != NULL) {
    if (UpperCase(ANode->Texts[AColumn->ItemIndex]).Pos(UpperCase(AText)) != 0) {
      AColumn->Focused = true;
      ANode->Focused = true;
      ANode->MakeVisible();
      break;
    }
    ANode = ANode->GetNext();
  }
}
```

***

## Focus and Selection

With `OptionsSelection.MultiSelect = False` (default) focusing a node selects it: `cxTreeList1.TopNode.Focused := True`. With `MultiSelect := True`, users Ctrl/Shift+click; in code set `Node.Selected`, call `SelectAll`/`ClearSelection`, and read `Selections[i]`/`SelectionCount` (or `GetSelections(AList: TList)`).

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.OptionsSelection.MultiSelect := True;
for I := 0 to cxTreeList1.Count - 1 do   // root-level nodes; use AbsoluteItems for all
  cxTreeList1.Items[I].Selected := cxTreeList1.Items[I].AbsoluteIndex mod 2 = 0;
for I := 0 to cxTreeList1.SelectionCount - 1 do
  Memo1.Lines.Add(cxTreeList1.Selections[I].Texts[0]);
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->OptionsSelection->MultiSelect = true;
for (int I = 0; I < cxTreeList1->Count; I++)
  cxTreeList1->Items[I]->Selected = (cxTreeList1->Items[I]->AbsoluteIndex % 2 == 0);
for (int I = 0; I < cxTreeList1->SelectionCount; I++)
  Memo1->Lines->Add(cxTreeList1->Selections[I]->Texts[0]);
```

***

Events: `OnFocusedNodeChanged(Sender: TcxCustomTreeList; APrevFocusedNode, AFocusedNode: TcxTreeListNode)` (C++: `TcxCustomTreeList *Sender, TcxTreeListNode *APrevFocusedNode, TcxTreeListNode *AFocusedNode`; also fires when code sets `Node.Focused := True`), `OnFocusedColumnChanged`, `OnSelectionChanged`, `OnCanFocusNode`, `OnCanSelectNode`.

## Expanding and Collapsing

`Node.Expanded`, `Node.Expand(Recurse)` / `Collapse(Recurse)`, `TreeList.FullExpand` / `FullCollapse`; events `OnExpanding`/`OnExpanded`/`OnCollapsing`/`OnCollapsed`. End users: expand button, +/−, `*` (recursive), double-click (`OptionsBehavior.ExpandOnDblClick`, default `True`). Expand buttons: `OptionsView.Buttons` (all), `OptionsView.ShowRoot` (root nodes).

## Hiding Nodes and Node Height

**Hide/show individual nodes** (independent of filtering): `Node.Visible := False` hides the node with its
subtree; set it back to `True` to show it. A parent whose children are all hidden still shows, and its `HasChildren` becomes `False` (no expand
button) — hide it too if needed (`AParent.Visible := AParent.HasChildren`; verified). Iterate `AbsoluteItems` for this (it includes hidden nodes):

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.BeginUpdate;
try
  for I := 0 to cxTreeList1.AbsoluteCount - 1 do
  begin
    ANode := cxTreeList1.AbsoluteItems[I];
    if ANode.Level = 2 then
      ANode.Visible := colAutomatic.Values[ANode] = True;
  end;
finally
  cxTreeList1.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->BeginUpdate();
try {
  for (int I = 0; I < cxTreeList1->AbsoluteCount; I++) {
    TcxTreeListNode *ANode = cxTreeList1->AbsoluteItems[I];
    if (ANode->Level == 2)
      ANode->Visible = (bool)colAutomatic->Values[ANode];
  }
}
__finally {
  cxTreeList1->EndUpdate();
}
```

***

**Node height**: `TreeList.DefaultRowHeight` (`.dfm`: `DefaultRowHeight = 22`; `0` = automatic) sets every
node's height; `Node.Height := 40` overrides one node (`0` = back to the default). End users resize one node
with `OptionsCustomizing.NodeSizing := True` (all nodes: `RowSizing`). Per-node height in code:
`OnGetNodeHeight(Sender: TcxCustomTreeList; ANode: TcxTreeListNode; var AHeight: Integer)`. Text that wraps:
`OptionsView.CellAutoHeight := True` (rows grow to fit cell text and level images).

## Check Boxes and Radio Groups

Set `OptionsView.CheckGroups := True`, then `ParentNode.CheckGroupType := ncgCheckGroup` (check boxes) or `ncgRadioGroup` (radio buttons) for its children (`ncgNone` = none). Read/write `Node.Checked` or `Node.CheckState`; `Node.Enabled := False` grays out its check box; handle `OnNodeCheckChanged(Sender, ANode, AState: TcxCheckBoxState)`. For root-level nodes set the group type on `TreeList.Root` (the parent of root nodes).

## Deleting Nodes

End users press Ctrl+Del when `OptionsData.Deleting` is `True` (default). In code, `DeleteSelection` removes the selected and focused nodes; `Node.Delete` / `Node.DeleteChildren` remove one node / its children; `TreeList.Clear` removes all nodes (bound/provider data is unaffected).

# [Delphi](#tab/tabid-delphi)
```delphi
try
  cxDBTreeList1.DeleteSelection;
except
  on E: Exception do
    ShowMessage('Cannot delete selected nodes: ' + E.Message);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
try {
  cxDBTreeList1->DeleteSelection();
}
catch (Exception &e) {
  ShowMessage("Cannot delete selected nodes: " + e.Message);
}
```

***

Data-aware deletes can raise exceptions (for example, integrity violations); unbound `DeleteSelection` does not.

## Options

| Property | Default | Description |
|---|---|---|
| `OptionsSelection.MultiSelect` | `False` | Multiple node selection |
| `OptionsSelection.CellSelect` | `True` | Focus individual cells (`False` = whole node) |
| `OptionsSelection.InvertSelect` | `True` | Highlight the whole selected node, not just the focused cell |
| `OptionsSelection.HideSelection` | `False` | Hide selection when the control loses focus |
| `OptionsData.Deleting` | `True` | Ctrl+Del deletes nodes |
| `OptionsData.Inserting` | `False` | Ins inserts a sibling, Ctrl+Ins appends a child (overrides `Appending`) |
| `OptionsData.Appending` | `False` | Down Arrow on the last node appends a node |
| `OptionsData.CancelOnExit` | `True` | Cancel (do not post) a new empty node when the control loses focus |
| `OptionsBehavior.ChangeDelay` | `0` | Delay in ms before `OnChange` fires after the focus moves |
| `OptionsBehavior.CopyCaptionsToClipboard` | `True` | Include column captions in `CopyAllToClipboard`/`CopySelectedToClipboard` (`OptionsView.Headers = False` overrides it) |
| `OptionsView.FocusRect` | `True` | Draw the focus rectangle around the focused cell |
| `OptionsBehavior.GoToNextCellOnEnter` / `GoToNextCellOnTab` / `FocusCellOnCycle` | — | Keyboard cell navigation |
