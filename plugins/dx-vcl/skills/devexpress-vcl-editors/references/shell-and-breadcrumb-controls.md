# Shell & Breadcrumb Controls — DevExpress ExpressEditors (VCL)

Breadcrumb (path) editors and the shell tree/list/breadcrumb controls that build a file-explorer UI.
`TcxShellComboBox` → [color-font-and-shell-pickers.md](color-font-and-shell-pickers.md).

## When You Need This

- Breadcrumb editors
- Shell tree/list as a file explorer

## Breadcrumb Editors

- **Virtual (`TdxBreadcrumbEdit`)**: rename/prepare `Root`, set `Root.HasChildren := True`, and add children on
  demand in `OnPopulateChildren(Sender; ANode: TdxBreadcrumbEditNode)` via `ANode.AddChild(AName)`.
  Current path: `SelectedPath`, `Selected`.
- **Data-aware (`TdxDBBreadcrumbEdit`)**: bind a self-referenced dataset — `DataBinding.DataSource`, `KeyField`,
  `ParentKeyField`, `NameField` (optional `ImageIndexField`); `RootValue` = the `ParentKeyField` value of top nodes.
- **Shell (`TdxShellBreadcrumbEdit`)**: file-system navigation out of the box. See [Shell controls](#shell-controls-file-explorer-ui).

`Properties.*` shared by all breadcrumb editors:

| Member | Description |
|---|---|
| `Images` / `Node.ImageIndex` | Node images |
| `Buttons` (`< item Action = acRefresh end >`, or `Kind`/`Glyph`), `ButtonImages`, control `OnButtonClick` | Extra buttons at the right edge |
| `PathEditor.Enabled` / `.ReadOnly` / `.AutoComplete` | Typing a path (click the empty area of the editor) |
| `PathEditor.RecentPaths` (`< item Path = 'Mail Client\Inbox' end >`) / `.RecentPathsAutoPopulate` | Recent-path drop-down |
| `ProgressBar.Position` (0..100) / `.CancelEffect` | Built-in progress indicator; animation when it is reset to 0: `bpceNone`, `bpceFillAreaForward` (default), `bpceFillAreaBackward` |
| `Borders`, `DropDownRows`, `DropDownIndent` | Look |

Control: `SelectedPath` (read/write; node names joined by `\`), `Selected` (node), `OnPathSelected` (`TNotifyEvent`),
`BrowseParent`. Node (`TdxBreadcrumbEditNode`): `Name`, `DisplayName`, `ImageIndex`, `HasChildren`, `Data` (`Pointer`),
`AddChild` / `AddChild(AName, AImageIndex = -1, AData = nil)`, `Parent`, `Count`, `Items[I]`, `BeginUpdate`/`EndUpdate`.

To mirror another tree in a virtual breadcrumb, store the source node in `Node.Data` and fill children on demand
in `OnPopulateChildren`. Sync the selection both ways: in `OnPathSelected` read `Selected.Data`, and in the tree's
`OnSelectionChanged` assign `SelectedPath` (the path built from the node captions).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBreadcrumbEdit;
procedure TMyForm.FormCreate(Sender: TObject);
begin
  dxBreadcrumbEdit1.Root.Name := 'Mail Client';
  dxBreadcrumbEdit1.Root.HasChildren := True;  // OnPopulateChildren fires for it
end;

procedure TMyForm.dxBreadcrumbEdit1PopulateChildren(Sender: TObject; ANode: TdxBreadcrumbEditNode);
begin
  ANode.AddChild('E-Mail Box 1');
  ANode.AddChild('E-Mail Box 2');
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxBreadcrumbEdit.hpp"
#pragma link "dxBreadcrumbEdit"
void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  dxBreadcrumbEdit1->Root->Name = "Mail Client";
  dxBreadcrumbEdit1->Root->HasChildren = true;
}

void __fastcall TMyForm::dxBreadcrumbEdit1PopulateChildren(TObject *Sender, TdxBreadcrumbEditNode *ANode)
{
  ANode->AddChild("E-Mail Box 1");
  ANode->AddChild("E-Mail Box 2");
}
```
***

---

## Shell Controls (File Explorer UI)

`TdxShellTreeView`, `TdxShellListView` (unit `dxShellControls`), `TdxShellBreadcrumbEdit` (`dxShellBreadcrumbEdit`),
and `TcxShellComboBox` (`cxShellComboBox`) browse the file system. **To synchronize them without code**, give the
tree view, the list view, and the breadcrumb the same `GroupIndex` (≥ 0; the default `-1` links nothing). You can
also link them by setting the breadcrumb's `ShellTreeView` / `ShellListView` / `ShellComboBox` properties.

| Member | On | Description |
|---|---|---|
| `Path` / `AbsolutePIDL` | tree, list | Current folder as a string / PIDL (`TcxShellComboBox.AbsolutePIDL` and `TdxShellBreadcrumbEdit.SelectedPidl` for the others) |
| `UpdateContent` | all three | Re-read the folder |
| `BrowseParent` | list view, breadcrumb | Go one level up |
| `ShellOptions.ShowNonFolders` / `ShowHidden` / `ContextMenus` / `TrackShellChanges` / `ShowToolTip` / `FileMask` | tree, list | Content and behavior (the list view adds `CurrentFolderContextMenu` and `ShowReadOnly`) |
| `MultiSelect`, `Sorting`, `ViewStyle`, `ViewStyleReport.RowSelect`, `ThumbnailOptions.ShowThumbnails` / `.Size` | list view | Look (same `TdxListViewStyle` modes as `TdxListViewControl`) |
| `SelectedItemCount`, `SelectedItems[I]`, `Folders[AIndex]` (`TcxShellFolder`: `PathName`, `IsFolder`), `GetItemAbsolutePIDL(AIndex)` | list view | Selection → file path |
| `OnAfterNavigation(Sender: TdxCustomShellListView; APIDL: PItemIDList; ADisplayName: string)`, `OnBeforeNavigation`, `OnItemsPopulated`, `OnSelectionChanged`, `OnSelectItem`, `OnExecuteItem` | list view | Navigation and selection events |
| `OptionsView.ShowLines`, `OptionsBehavior.HotTrack`/`AutoExpand`, `OptionsSelection.RowSelect`/`HideSelection`/`RightClickSelect`, `OnSelectionChanged` | tree view | Look and events |
| `Properties.ShellOptions.ShowHiddenFolders`, `Properties.PathEditor.UseSystemRecentPaths`, `Properties.AllowDragDrop`, `Properties.Buttons`/`ButtonImages` | breadcrumb | Breadcrumb options |

Verified `.dfm`:

```dfm
object dxShellBreadcrumbEdit1: TdxShellBreadcrumbEdit
  Left = 8
  Top = 8
  Width = 600
  Height = 24
  GroupIndex = 0
  Properties.PathEditor.UseSystemRecentPaths = True
  TabOrder = 0
end
object dxShellTreeView1: TdxShellTreeView
  Left = 8
  Top = 40
  Width = 200
  Height = 300
  GroupIndex = 0
  OptionsSelection.HideSelection = False
  TabOrder = 1
end
object dxShellListView1: TdxShellListView
  Left = 212
  Top = 40
  Width = 396
  Height = 300
  GroupIndex = 0
  MultiSelect = True
  Sorting = True
  TabOrder = 2
  OnSelectionChanged = dxShellListView1SelectionChanged
end
```

Get the selected file's path, for example to preview it. `TdxFilePreviewPane` (unit `dxShellFilePreview`, created in
code with `Parent` and `Align`) shows the Windows preview of `FileName`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxShellControls, cxShellCommon;
procedure TMyForm.dxShellListView1SelectionChanged(Sender: TObject);
var AFolder: TcxShellFolder;
begin
  if dxShellListView1.SelectedItemCount = 0 then Exit;
  AFolder := dxShellListView1.Folders[dxShellListView1.SelectedItems[0].Index];
  if not AFolder.IsFolder then
    Caption := AFolder.PathName;   // or FPreviewPane.FileName := AFolder.PathName
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxShellControls.hpp"
#include "cxShellCommon.hpp"
#pragma link "dxShellControls"
void __fastcall TMyForm::dxShellListView1SelectionChanged(TObject *Sender)
{
  if (dxShellListView1->SelectedItemCount == 0) return;
  TcxShellFolder *AFolder = dxShellListView1->Folders[dxShellListView1->SelectedItems[0]->Index];
  if (!AFolder->IsFolder)
    Caption = AFolder->PathName;
}
```
***

## Troubleshooting

- **Shell tree, list, and breadcrumb do not follow each other**: give them the same `GroupIndex` (≥ 0).
- **Breadcrumb root never drops down**: set `Root.HasChildren := True` and handle `OnPopulateChildren`.
