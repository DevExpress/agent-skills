# Data Binding and Access Modes — DevExpress ExpressQuantumTreeList (VCL)

Mode/control/unit table: [SKILL.md](../SKILL.md#devexpress-expressquantumtreelist-vcl). Binding in the `.dfm`: [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Bind `TcxDBTreeList` (`KeyField`/`ParentField`, `CreateAllItems`)
- Fill an unbound tree (`AddNode` attach modes)
- Load children on expand
- Provider mode (`OnGetChildCount`/`OnGetNodeValue`, custom data source, SmartLoad)

## Bound Mode: Self-Referenced Datasets

`TcxDBTreeList` builds the tree from two fields of the **same type**:

- **Key field** (`DataController.KeyField`) — uniquely identifies a record.
- **Parent field** (`DataController.ParentField`) — holds the parent record's key. A record whose parent value matches no key is shown at the root level.

| Parent | Key | Name |
|---|---|---|
| -1 | 1 | Corporate Headquarters |
| 1 | 2 | Sales and Marketing |
| 2 | 3 | Field Office: Canada |

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxDBTL;

with cxDBTreeList1.DataController do
begin
  DataSource := DataSource1;
  KeyField := 'ID';
  ParentField := 'PARENTID';
  CreateAllItems;  // one bound column per dataset field
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBTL.hpp"

cxDBTreeList1->DataController->DataSource = DataSource1;
cxDBTreeList1->DataController->KeyField = "ID";
cxDBTreeList1->DataController->ParentField = "PARENTID";
cxDBTreeList1->DataController->CreateAllItems();
```

***

Changes made in the tree list are posted to the dataset when focus moves to another node. To change data in code, use the dataset (`TField`) or `DataController.Edit`/`Post` — see [nodes-values-and-selection.md](nodes-values-and-selection.md#cell-values). Related members: `RootValue` (parent-field value of root records), `FindNodeByKeyValue(AKeyValue)`, `GetColumnByFieldName(AFieldName)`, `TcxDBTreeListNode.KeyValue`/`ParentKeyValue`, `DataController.ImageIndexField`/`StateIndexField` (node images from fields).

## Unbound Mode

`TcxTreeList` stores data internally. Set each column's `DataBinding.ValueTypeClass` (`cxDataStorage`: `TcxStringValueType`, `TcxIntegerValueType`, `TcxFloatValueType`, `TcxCurrencyValueType`, `TcxDateTimeValueType`, `TcxBooleanValueType`, `TcxVariantValueType`, ...), then add nodes with `AddChild` and fill them with `AssignValues`. A reusable helper:

# [Delphi](#tab/tabid-delphi)
```delphi
function TForm1.AddNode(AParent: TcxTreeListNode; const AValues: array of Variant;
  AImageIndex: Integer): TcxTreeListNode;
begin
  Result := cxTreeList1.AddChild(AParent);  // nil = root level
  Result.AssignValues(AValues);
  Result.ImageIndex := AImageIndex;
end;

// ARoot := AddNode(nil, ['Corporate Headquarters', 1000000, 'Monterey'], 8);
// AddNode(ARoot, ['Sales and Marketing', 22000, 'San Francisco'], 1);
```

# [C++](#tab/tabid-cpp)
```cpp
TcxTreeListNode* __fastcall TForm1::AddNode(TcxTreeListNode *AParent,
  const Variant *AValues, int AValuesHigh, int AImageIndex)
{
  TcxTreeListNode *Result = cxTreeList1->AddChild(AParent);  // NULL = root level
  Result->AssignValues(AValues, AValuesHigh);
  Result->ImageIndex = AImageIndex;
  return Result;
}

// Variant ARootValues[] = {"Corporate Headquarters", 1000000, "Monterey"};
// TcxTreeListNode *ARoot = AddNode(NULL, EXISTINGARRAY(ARootValues), 8);
```

***

`AddChild` is declared on `TcxTreeList` (not `TcxCustomTreeList`). Other creation methods: `TcxTreeList.Add(ASibling)` / `AddFirst(ASibling)` (pass `nil` for the root level), `Insert(ASibling)`, `AddChildFirst(AParent)`, and `Node.AddChild`; all `TcxTreeList` methods accept an optional `AData: Pointer` stored in `Node.Data`. The general form is `TcxTreeList.AddNode(ANode, ARelative: TcxTreeListNode; AData: Pointer; AttachMode: TcxTreeListNodeAttachMode)` with `ANode = nil` (create a node) and `AttachMode`: `tlamAdd` / `tlamAddFirst` (last/first sibling of `ARelative`; `ARelative = nil` = root level), `tlamAddChild` / `tlamAddChildFirst` (last/first child of `ARelative`), `tlamInsert` (before `ARelative`) — for example, folders first: `AddNode(nil, AParent, nil, tlamAddChildFirst)`, files last: `tlamAddChild` (verified). Wrap bulk loads in `BeginUpdate`/`EndUpdate`. `SaveToFile`/`LoadFromFile` (and `...Stream`) persist unbound data.

## Dynamic (Lazy) Loading of Nodes — Unbound Only

1. Populate only the root level at startup — pass `cxTreeList1.Root` as the parent.
2. Set `Node.HasChildren := True` on nodes that will have children (shows the expand button).
3. Handle `OnExpanding` and load children the first time (`ANode.Count = 0`).

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ScanPath(const APath: string; AParent: TcxTreeListNode);
var
  ASearchRec: TSearchRec;
  ANode: TcxTreeListNode;
begin
  if FindFirst(APath + '*.*', faAnyFile, ASearchRec) = 0 then
  try
    repeat
      if (ASearchRec.Name = '.') or (ASearchRec.Name = '..') then Continue;
      ANode := AParent.AddChild;
      if (ASearchRec.Attr and faDirectory) <> 0 then
      begin
        ANode.Texts[0] := APath + ASearchRec.Name + '\';
        ANode.HasChildren := True;
      end
      else
        ANode.Texts[0] := ASearchRec.Name;
    until FindNext(ASearchRec) <> 0;
  finally
    FindClose(ASearchRec);
  end;
end;

// FormCreate: ScanPath('C:\', cxTreeList1.Root);

procedure TForm1.cxTreeList1Expanding(Sender: TcxCustomTreeList;
  ANode: TcxTreeListNode; var Allow: Boolean);
begin
  if ANode.Count = 0 then
    ScanPath(ANode.Texts[0], ANode);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ScanPath(const String APath, TcxTreeListNode *AParent)
{
  TSearchRec ASearchRec;
  if (FindFirst(APath + "*.*", faAnyFile, ASearchRec) == 0)
  {
    try {
      do {
        if (ASearchRec.Name == "." || ASearchRec.Name == "..") continue;
        TcxTreeListNode *ANode = AParent->AddChild();
        if (ASearchRec.Attr & faDirectory) {
          ANode->Texts[0] = APath + ASearchRec.Name + "\\";
          ANode->HasChildren = true;
        }
        else
          ANode->Texts[0] = ASearchRec.Name;
      } while (FindNext(ASearchRec) == 0);
    }
    __finally {
      FindClose(ASearchRec);
    }
  }
}

// FormCreate: ScanPath("C:\\", cxTreeList1->Root);

void __fastcall TForm1::cxTreeList1Expanding(TcxCustomTreeList *Sender,
  TcxTreeListNode *ANode, bool &Allow)
{
  if (ANode->Count == 0)
    ScanPath(ANode->Texts[0], ANode);
}
```

***

## Provider Mode (`TcxVirtualTreeList`, unit `cxTLData`)

Two mutually exclusive strategies:

**1. Event-managed (simplest)** — no data source class: set `OptionsData.SmartLoad := True` (`OnGetChildCount` is used only in smart-load mode) and handle `OnGetChildCount`, `OnGetNodeValue`, and `OnSetNodeValue` (same signature as `OnGetNodeValue`, called for edits):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxVirtualTreeList1GetChildCount(Sender: TcxCustomTreeList;
  AParentNode: TcxTreeListNode; var ACount: Integer);
begin
  ACount := GetChildCountForRecord(AParentNode);  // your lookup logic
end;

procedure TForm1.cxVirtualTreeList1GetNodeValue(Sender: TcxCustomTreeList;
  ANode: TcxTreeListNode; AColumn: TcxTreeListColumn; var AValue: Variant);
begin
  AValue := GetFieldValue(ANode, AColumn);  // your lookup logic
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxVirtualTreeList1GetChildCount(TcxCustomTreeList *Sender,
  TcxTreeListNode *AParentNode, int &ACount)
{
  ACount = GetChildCountForRecord(AParentNode);
}

void __fastcall TForm1::cxVirtualTreeList1GetNodeValue(TcxCustomTreeList *Sender,
  TcxTreeListNode *ANode, TcxTreeListColumn *AColumn, Variant &AValue)
{
  AValue = GetFieldValue(ANode, AColumn);
}
```

***

**2. Custom data source** — descend from `TcxTreeListCustomDataSource` and assign an instance to `VirtualTreeList.CustomDataSource` (free it yourself and set the property to `nil` on form destroy). Overrides used by the documented example (SmartLoad off; record handles are your own objects, `TcxDataRecordHandle`/`TcxDataItemHandle` from `cxCustomData`):

| Override | Returns |
|---|---|
| `GetRecordCount: Integer` | Total number of records |
| `GetRecordHandle(ARecordIndex: Integer): TcxDataRecordHandle` | Handle of the record at an index |
| `GetRootRecordHandle: TcxDataRecordHandle` | Handle of the (hidden) root record |
| `GetParentRecordHandle(ARecordHandle): TcxDataRecordHandle` | Parent of a record |
| `GetValue(ARecordHandle; AItemHandle): Variant` | Cell value (`AItemHandle` = column index) |
| `SetValue(ARecordHandle; AItemHandle; const AValue: Variant)` | Store an edited value |

**SmartLoad data source (children loaded on demand).** With `OptionsData.SmartLoad := True` the tree list never asks for a record count or index; it walks the hierarchy from the root handle instead. Override these (all `protected`) instead of `GetRecordCount`/`GetRecordHandle`/`GetParentRecordHandle`:

| Override | Returns |
|---|---|
| `GetRootRecordHandle: TcxDataRecordHandle` | Your (hidden) root object |
| `GetChildCount(AParentHandle: TcxDataRecordHandle): Integer` | Number of children (may be an estimate before they are loaded; `0` = no expand button) |
| `GetChildRecordHandle(AParentHandle; AChildIndex: Integer): TcxDataRecordHandle` | The child at an index — load the parent's children here on first call |
| `GetValue` / `SetValue` | As above |

# [Delphi](#tab/tabid-delphi)
```delphi
type
  TMyRecord = class            // your data object = record handle
  public
    Parent: TMyRecord;
    Children: TList;           // of TMyRecord; create it in a constructor, free children in the destructor
    Text: string;
    Loaded: Boolean;
    Level: Integer;
  end;

  TMySmartDataSource = class(TcxTreeListCustomDataSource)
  private
    FRoot: TMyRecord;
    procedure LoadChildren(ARecord: TMyRecord);  // creates ARecord.Children once, sets Loaded
  protected
    function GetRootRecordHandle: TcxDataRecordHandle; override;
    function GetChildCount(AParentHandle: TcxDataRecordHandle): Integer; override;
    function GetChildRecordHandle(AParentHandle: TcxDataRecordHandle;
      AChildIndex: Integer): TcxDataRecordHandle; override;
    function GetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle): Variant; override;
  end;

function TMySmartDataSource.GetRootRecordHandle: TcxDataRecordHandle;
begin
  Result := FRoot;
end;

function TMySmartDataSource.GetChildCount(AParentHandle: TcxDataRecordHandle): Integer;
var
  ARecord: TMyRecord;
begin
  ARecord := TMyRecord(AParentHandle);
  if ARecord.Loaded then
    Result := ARecord.Children.Count
  else if ARecord.Level < 3 then
    Result := 10               // known/estimated count; children not created yet
  else
    Result := 0;
end;

function TMySmartDataSource.GetChildRecordHandle(AParentHandle: TcxDataRecordHandle;
  AChildIndex: Integer): TcxDataRecordHandle;
begin
  LoadChildren(TMyRecord(AParentHandle));
  Result := TMyRecord(AParentHandle).Children[AChildIndex];
end;

function TMySmartDataSource.GetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle): Variant;
begin
  Result := TMyRecord(ARecordHandle).Text;   // AItemHandle = column ItemIndex
end;

// FormCreate:  cxVirtualTreeList1.OptionsData.SmartLoad := True;
//              cxVirtualTreeList1.CustomDataSource := TMySmartDataSource.Create;
```

# [C++](#tab/tabid-cpp)
```cpp
class TMyRecord : public TObject {
public:
  TMyRecord *Parent;
  TList *Children;
  String Text;
  bool Loaded;
  int Level;
};

class TMySmartDataSource : public TcxTreeListCustomDataSource {
private:
  TMyRecord *FRoot;
  void LoadChildren(TMyRecord *ARecord);
protected:
  TcxDataRecordHandle __fastcall GetRootRecordHandle() { return FRoot; }
  int __fastcall GetChildCount(TcxDataRecordHandle AParentHandle) {
    TMyRecord *ARecord = (TMyRecord*)AParentHandle;
    if (ARecord->Loaded) return ARecord->Children->Count;
    return (ARecord->Level < 3) ? 10 : 0;
  }
  TcxDataRecordHandle __fastcall GetChildRecordHandle(TcxDataRecordHandle AParentHandle, int AChildIndex) {
    LoadChildren((TMyRecord*)AParentHandle);
    return ((TMyRecord*)AParentHandle)->Children->Items[AChildIndex];
  }
  Variant __fastcall GetValue(TcxDataRecordHandle ARecordHandle, TcxDataItemHandle AItemHandle) {
    return ((TMyRecord*)ARecordHandle)->Text;
  }
};
```

***

**Editing a custom data source.** To let users add, delete, and move nodes, also override (and call
`DataChanged` at the end of each so the tree list reloads):

| Override | Called when |
|---|---|
| `AppendRecord: TcxDataRecordHandle` | A node is appended — create the object, return it |
| `InsertRecord(ARecordHandle): TcxDataRecordHandle` | A node is inserted before `ARecordHandle` |
| `DeleteRecord(ARecordHandle)` | A node is deleted — free the object |
| `NodeMoveTo(ARecordHandle, AttachRecordHandle: TcxDataRecordHandle; AttachMode: TcxTreeListNodeAttachMode; IsCopy: Boolean)` | A node is dragged: re-parent the object (`tlamAddChild`/`tlamAddChildFirst` → child of `AttachRecordHandle`, `tlamAdd`/`tlamAddFirst`/`tlamInsert` → sibling) or copy it when `IsCopy` |

In these overrides `DataController.FocusedRecordIndex` and `GetRecordHandleByIndex(AIndex)` give the focused
record. Replace the data source at run time with `CustomDataSource := nil`, free the old one, assign the new one.
After changing event-provided data (or `SmartLoad`) in event-managed mode, call `TreeList.FullRefresh` to reload.
For multi-threaded processing in a thread-safe data source, override `IsMultiThreadingSupported` to return `True`.

| Property | Default | Description |
|---|---|---|
| `TcxVirtualTreeListOptionsData.SmartLoad` | `False` | Load children on demand when a node expands |
| `TcxVirtualTreeListOptionsData.CheckHasChildren` | `True` | Smart load only: check for children before showing an expand button (`False` = faster, buttons on every node) |

## Troubleshooting

- **`TcxDBTreeList` is flat or empty**: key/parent fields must be the same type and both set; root records need a parent value that matches no key.
- **Duplicate children after re-expanding**: guard `OnExpanding` with `ANode.Count = 0`.
- **Inserted/appended DB nodes get no key value**: set `OptionsData.AutoCalcKeyValue := True` (override via `OnGetUniqueKeyValue`) or handle `OnInitInsertingRecord(Sender: TcxCustomDBTreeList; AFocusedNode: TcxDBTreeListNode; var AHandled: Boolean)` — for example, preset the new record's parent field from `AFocusedNode.ParentKeyValue`.
