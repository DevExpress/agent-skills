# Drag-and-Drop — DevExpress ExpressQuantumTreeList (VCL)

Built on standard VCL drag-and-drop (`DragMode`, `OnDragOver`, `OnDragDrop`) plus `HitTest.HitNode` (node under the cursor), `DragNode`, and `Selections`.

## When You Need This

- Reorder nodes by dragging
- Drag to/from another control or tree list

## Drag-and-Drop Within a Tree List (Reordering Nodes)

Set the tree list's `DragMode := dmAutomatic` and assign an `OnDragOver` handler (at minimum `Accept := True`); without a handler, dragging does not start. Users drag the node or its indicator; with `MultiSelect`, all selected nodes move. For `TcxDBTreeList` the parent field value is updated automatically; the docs also recommend `cxDBTreeList1.OptionsData.AutoCalcKeyValue := True` so key values are generated automatically.

## Drag From a VCL Control Onto the Tree List

`TListBox` with `DragMode := dmAutomatic`, `MultiSelect := True`; dropped items become children of the node under the cursor (root level if none):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1DragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := Source = ListBox1;
end;

procedure TForm1.cxTreeList1DragDrop(Sender, Source: TObject; X, Y: Integer);
var
  AParentNode: TcxTreeListNode;
  I: Integer;
begin
  if Source <> ListBox1 then Exit;
  AParentNode := cxTreeList1.HitTest.HitNode;
  for I := 0 to ListBox1.Items.Count - 1 do
    if ListBox1.Selected[I] then
      cxTreeList1.AddChild(AParentNode).Values[0] := ListBox1.Items[I];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1DragOver(TObject *Sender, TObject *Source,
  int X, int Y, TDragState State, bool &Accept)
{
  Accept = (Source == ListBox1);
}

void __fastcall TForm1::cxTreeList1DragDrop(TObject *Sender, TObject *Source, int X, int Y)
{
  if (Source != ListBox1) return;
  TcxTreeListNode *AParentNode = cxTreeList1->HitTest->HitNode;
  for (int I = 0; I < ListBox1->Items->Count; I++)
    if (ListBox1->Selected[I])
      cxTreeList1->AddChild(AParentNode)->Values[0] = ListBox1->Items->Strings[I];
}
```

***

## Drag From the Tree List Onto a VCL Control

Set the tree list's `DragMode := dmAutomatic` and `OptionsBehavior.ImmediateEditor := False` (also keep `AlwaysShowEditor = False`) so a click starts a drag instead of an editor:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ListBox1DragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := Source = cxTreeList1;
end;

procedure TForm1.ListBox1DragDrop(Sender, Source: TObject; X, Y: Integer);
var
  I: Integer;
begin
  if Source <> cxTreeList1 then Exit;
  for I := 0 to cxTreeList1.SelectionCount - 1 do
    ListBox1.Items.Add(cxTreeList1.Selections[I].Texts[0]);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ListBox1DragOver(TObject *Sender, TObject *Source,
  int X, int Y, TDragState State, bool &Accept)
{
  Accept = (Source == cxTreeList1);
}

void __fastcall TForm1::ListBox1DragDrop(TObject *Sender, TObject *Source, int X, int Y)
{
  if (Source != cxTreeList1) return;
  for (int I = 0; I < cxTreeList1->SelectionCount; I++)
    ListBox1->Items->Add(cxTreeList1->Selections[I]->Texts[0]);
}
```

***

## Drag-and-Drop Between Two Tree Lists

The source hierarchy must be recreated under the target node. Configure both controls as above and share these handlers (Delphi only in the docs; C++ translation is mechanical). Each new node's `Data` temporarily points to its source node:

```delphi
procedure TForm1.cxTreeList1DragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  // Accept drops only from the other TreeList control
  Accept := (Source is TcxTreeList) and (Sender <> Source);
end;

procedure TForm1.cxTreeList1DragDrop(Sender, Source: TObject; X, Y: Integer);
  // Finds the correct parent for a newly inserted node: newly inserted nodes have
  // their Data property pointing at their source node; original nodes have Data = nil
  function GetParentNode(ADestTreeList: TcxTreeList;
    ANewNode: TcxTreeListNode; ADefaultParent: TcxTreeListNode): TcxTreeListNode;
  var
    I: Integer;
    ANode: TcxTreeListNode;
  begin
    Result := nil;
    for I := 0 to ADestTreeList.AbsoluteCount - 1 do
      if ADestTreeList.AbsoluteItems[I].Data <> nil then
      begin
        ANode := TcxTreeListNode(ADestTreeList.AbsoluteItems[I].Data);
        if ANewNode.HasAsParent(ANode) and
          ((Result = nil) or TcxTreeListNode(Result.Data).HasAsParent(ANode)) then
          Result := ADestTreeList.AbsoluteItems[I];
      end;
    if Result = nil then
      Result := ADefaultParent;
  end;
var
  ASourceTreeList, ADestTreeList: TcxTreeList;
  AParentNode, ANode, ASelectedNode: TcxTreeListNode;
  I: Integer;
begin
  if not (Source is TcxTreeList) then Exit;
  ASourceTreeList := TcxTreeList(Source);
  ADestTreeList := TcxTreeList(Sender);
  AParentNode := ADestTreeList.HitTest.HitNode;
  for I := 0 to ASourceTreeList.SelectionCount - 1 do
  begin
    ASelectedNode := ASourceTreeList.Selections[I];
    ANode := ADestTreeList.AddChild(GetParentNode(ADestTreeList, ASelectedNode, AParentNode),
      ASelectedNode);
    ANode.Values[0] := ASelectedNode.Values[0];
  end;
  // Clear the Data marker used above
  for I := 0 to ADestTreeList.AbsoluteCount - 1 do
    ADestTreeList.AbsoluteItems[I].Data := nil;
end;
```

(The original documentation sample uses a non-existent `Nodes` property; `AbsoluteCount`/`AbsoluteItems` are correct.)

## Options

| Property | Default | Description |
|---|---|---|
| `OptionsView.DropNodeIndicator` | `False` | Show where the dragged node will land |
| `OptionsBehavior.AutoDragCopy` | `False` | Copy instead of move |
| `OptionsBehavior.DragExpand` / `DragCollapse` | `True` | Auto expand/collapse nodes while dragging over them |
| `OptionsBehavior.DragFocusing` | `False` | Focus nodes under the cursor while dragging |
| `TcxDBTreeListOptionsData.AutoCalcKeyValue` | `False` | Generate key values for new data-aware nodes |

Events: `OnBeginDragNode`, `OnMoveTo`, `OnGetDragDropText`.
