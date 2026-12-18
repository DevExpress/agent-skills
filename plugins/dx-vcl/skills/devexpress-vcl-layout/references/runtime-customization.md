# Runtime Customization, Undo/Redo & Persistence — ExpressLayoutControl

Members are on `TdxCustomLayoutControl` (unit `dxLayoutControl`) unless noted otherwise.

## When You Need This

- End-user customization, Available Items, floating groups, context menus, undo/redo, save/restore (`OptionsStoring`), `GetHitTest`

## Customization Modes

Both modes are **off by default** (`Customization = False`, `AllowQuickCustomize = False`): end users
cannot change the layout until code enables one of them.

| Mode | How to enable | What users can do |
|---|---|---|
| Standard | `Customization := True` (opens the Customization Form; `False` closes it) | Drag elements to rearrange them. Drag onto the form or outside the control to hide (needs `AllowRemove`). Drag back to show. Resize, rename, add groups and empty space/label/separator/splitter items, use context menus |
| Quick | `OptionsItem.AllowQuickCustomize := True` (whole control) or `Group.AllowQuickCustomize := True` | Drag and drop without opening the Customization Form |

# [Delphi](#tab/tabid-delphi)
```delphi
dxLayoutControl1.Customization := True;  // Opens the Customization Form
```

# [C++](#tab/tabid-cpp)
```cpp
dxLayoutControl1->Customization = true;
```

***

| Member | Description |
|---|---|
| `OnCustomization` (`TNotifyEvent`) | Fires after the Customization Form is shown or hidden |
| `CustomizeForm` / `CustomizeFormBounds` / `CustomizeFormTabbedView` | Form instance, bounds, and tabbed vs. side-by-side panes |
| `CustomizeAvailableItemsViewKind` | Available Items pane as a list (`aivkList`) or tree (`aivkTree`) |
| `DragDropMode` | `ddmDefault` / `ddmMultiChoice` (users drag several selected elements at once) |
| `OptionsItem.ShowQuickCustomizationToolbar` (default `True`) | Toolbar shown in quick customization mode |
| `OptionsItem.SizableHorz` / `.SizableVert` | Allow users to resize elements (per-element override: `SizeOptions.Sizable*`) |
| `OptionsItem.AllowRename` (default `True`) | Allow users to rename captions (F2 or double-click a group caption) |
| `OptionsItem.FocusControlOnItemCaptionClick` (default `False`) | A click on an item caption focuses its control (also outside customization mode) |
| `Group.Locked` | Users cannot change the group's internal layout. Selecting a child selects the whole group |
| `Element.AllowRemove` | Whether users can hide the element |
| `MenuItems` / `OnGetCustomizationMenuItems` | Which context-menu commands appear. Set of `cfmiAlignHorz`, `cfmiAlignVert`, `cfmiDirection`, `cfmiCaptionLayout`, `cfmiCaptionAlignHorz`, `cfmiCaptionAlignVert`, `cfmiCaption`, `cfmiBorder`, `cfmiExpandButton`, `cfmiGrouping`, `cfmiRename`, `cfmiItemRoundedMode`, `cfmiRoundedMode`; default `dxDefaultLayoutCustomizeFormMenuItems` (all), for example, `MenuItems := dxDefaultLayoutCustomizeFormMenuItems - [cfmiRename]` |

The runtime context menu (customization mode only) offers Undo/Redo, Delete, alignment, Layout Direction,
Border, Expand Button, Group/Ungroup, caption visibility/position/alignment, and Collapsible (splitters).
At runtime, users can delete only elements created at runtime.

## Hide and Show Elements in Code (Available Items)

`Element.Parent := nil` moves an element (with its controls) to the Customization Form's Available Items list —
the same as a user dragging it out; `Parent := AGroup` (then `Index`) brings it back. A `.dfm` element block
**without** `Parent` and with `Index = -1` starts in Available Items: use this on purpose to offer optional fields
that users can drag into the layout. `AvailableItems[]` / `AvailableItemCount` list them. To hide an element
without offering it to users, use `Visible := False` instead.

## Floating Groups

With `OptionsItem.AllowFloatingGroups := True` (whole control) or `Group.AllowFloating := True` (one group),
users drag a group out of the control and drop it outside: the group becomes a floating window, with a Home
caption button that docks it back to its original place. Dragging works without opening the Customization
Form. In standard customization mode, a drop outside hides the element instead when `AllowRemove` is `True`.
Hidden groups and groups inside a `Locked` group never float. Events: `Group.OnStartFloat` / `OnEndFloat`
(`TNotifyEvent`) — track the floating state in these events. No public method
floats or docks a group from code (`MakeFloat`/`LandingFloat` are protected): do not call them through a
cracker class or class helper. Floating is a user action. The floating state and position
are part of the saved layout.

Verified `.dfm`:

```dfm
  object dxLayoutControl1: TdxLayoutControl
    Align = alClient
    OptionsItem.AllowFloatingGroups = True
    OptionsItem.SizableHorz = True
    OptionsItem.SizableVert = True
```

## Undo/Redo

Changes users make in customization mode are recorded by `UndoRedoManager` (`TdxUndoRedoManager`, unit
`dxLayoutContainer`), and users undo/redo them from the Customization Form toolbar and the context menus — no
code is needed. Group `Expanded` changes are not recorded. Use the manager only for the application's own
commands, for example, Undo/Redo buttons outside the Customization Form: `CanUndo`/`CanRedo` (to enable them),
`Undo`/`Redo`, and `Clear` (drops the history). `UndoCount`/`RedoCount` are protected.

## Persist the Layout

A saved layout contains names, captions, parents, positions, alignment, sizes, direction, expanded state,
borders, and hidden-group flags. To restore it, the control must contain the **same named** groups and items
(elements created in code are auto-named `Group1`, `Item1`, … in creation order — set `Name` explicitly).
A layout control created in code needs a `Name` of its own: without it, `LoadFromIniFile` raises
`EClassNotFound: Class Main not found` (verified). When the set of items changes between versions of your
application, change the file name or registry path so an outdated layout is not applied.
Persist other property changes yourself, or store them in the layout file (see below).

| Storage | Save | Load |
|---|---|---|
| INI file | `SaveToIniFile(AFileName, ARecreate = True)` | `LoadFromIniFile(AFileName)` |
| Registry (path relative to HKEY_CURRENT_USER unless it starts with a root key name) | `SaveToRegistry(APath, ARecreate = True)` | `LoadFromRegistry(APath)` |
| Stream | `SaveToStream(AStream)` | `LoadFromStream(AStream)` |
| Automatic | `OptionsStoring.StoreToIniFile` + `.IniFileName`, or `.StoreToRegistry` + `.RegistryPath`: saved when the control is destroyed and loaded when it is created. Set in code (`FormCreate`), they miss that load: call `Restore` | `LayoutControl.Store` / `.Restore` / `.CanRestore` use the same target on demand |

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.IOUtils;

function TMyForm.LayoutFileName: string;
begin
  Result := TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), 'layout.ini');
end;

// Automatic: saved when the control is destroyed
procedure TMyForm.FormCreate(Sender: TObject);
begin
  dxLayoutControl1.OptionsStoring.IniFileName := LayoutFileName;
  dxLayoutControl1.OptionsStoring.StoreToIniFile := True;
  dxLayoutControl1.Restore;  // Does nothing until a layout is saved
end;

// Manual
dxLayoutControl1.SaveToIniFile(LayoutFileName);
if FileExists(LayoutFileName) then
  dxLayoutControl1.LoadFromIniFile(LayoutFileName);
```

# [C++](#tab/tabid-cpp)
```cpp
#include <System.IOUtils.hpp>

String __fastcall TMyForm::LayoutFileName()
{
  return TPath::Combine(TPath::GetDirectoryName(ParamStr(0)), "layout.ini");
}

// Automatic: saved when the control is destroyed
void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  dxLayoutControl1->OptionsStoring->IniFileName = LayoutFileName();
  dxLayoutControl1->OptionsStoring->StoreToIniFile = true;
  dxLayoutControl1->Restore();  // Does nothing until a layout is saved
}

// Manual
dxLayoutControl1->SaveToIniFile(LayoutFileName());
if (FileExists(LayoutFileName()))
  dxLayoutControl1->LoadFromIniFile(LayoutFileName());
```

***

The Customization Form's Store Layout/Restore Layout buttons do the same; a restore from that button counts as
an undoable change. `LoadFrom*`/`Restore` and other changes made in code are not recorded (`CanUndo` stays
`False`) — to "reset" a layout in code, load a layout saved at startup (`SaveToStream` after building it).

### Store Your Own Values with the Layout

`OnGetStoredProperties` adds names to the layout file; `OnGetStoredPropertyValue` supplies each value on save
and `OnSetStoredPropertyValue` applies it on load (verified INI round trip). Events of `TdxCustomLayoutControl`
(unit `dxLayoutControl`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.Variants;  // VarToStr

procedure TMyForm.LayoutGetStoredProperties(Sender: TdxCustomLayoutControl; AProperties: TStrings);
begin
  AProperties.Add('CustomerName');
end;

procedure TMyForm.LayoutGetStoredPropertyValue(Sender: TdxCustomLayoutControl; const AName: string;
  var AValue: Variant);
begin
  if AName = 'CustomerName' then
    AValue := edtCustomer.Text;
end;

procedure TMyForm.LayoutSetStoredPropertyValue(Sender: TdxCustomLayoutControl; const AName: string;
  const AValue: Variant);
begin
  if AName = 'CustomerName' then
    edtCustomer.Text := VarToStr(AValue);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::LayoutGetStoredProperties(TdxCustomLayoutControl *Sender, TStrings *AProperties)
{
  AProperties->Add("CustomerName");
}

void __fastcall TMyForm::LayoutGetStoredPropertyValue(TdxCustomLayoutControl *Sender, const String AName,
  Variant &AValue)
{
  if (AName == "CustomerName")
    AValue = edtCustomer->Text;
}

void __fastcall TMyForm::LayoutSetStoredPropertyValue(TdxCustomLayoutControl *Sender, const String AName,
  const Variant &AValue)
{
  if (AName == "CustomerName")
    edtCustomer->Text = VarToStr(AValue);
}
```

***

Assign them in the `.dfm` (`OnGetStoredProperties = LayoutGetStoredProperties`, …) or in code before the
layout is saved or loaded.

## Element Under the Mouse (Hit Test)

`GetHitTest(P: TPoint)` / `GetHitTest(X, Y)` (client coordinates) returns a `TdxCustomLayoutHitTest`.
Read `HitTestCode` (constants `htNone`, `htItem`, `htGroup`, `htBasicItem`, `htClientArea`, `htSizeHandle`,
`htCustomizeForm`, `htAvailableItems`, `htTreeViewItems`) and `Item` (the element); the hit-test class
(`TdxLayoutItemHitTest`, `TdxLayoutGroupHitTest`, `TdxLayoutSplitterHitTest`, …) also tells the element kind.
The result is a shared instance owned by the library — never free it. Mouse events over an embedded control go
to that control, so `GetHitTest` in the layout control's `OnMouseMove` sees only the layout's own surface
(captions, group frames, tabs, empty space). Example (shows a hint over
Customization Form panes from a timer):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Vcl.Controls, cxControls, cxHint, dxLayoutContainer;

procedure TMyForm.Timer1Timer(Sender: TObject);
var
  AHitTest: TdxCustomLayoutHitTest;
  P: TPoint;
begin
  P := GetMouseCursorPos;
  AHitTest := dxLayoutControl1.GetHitTest(dxLayoutControl1.ScreenToClient(P));
  case AHitTest.HitTestCode of
    htAvailableItems: cxHintStyleController1.ShowHint(P.X, P.Y + 25, 'Available Items pane:', 'Create or show elements');
    htTreeViewItems: cxHintStyleController1.ShowHint(P.X, P.Y + 25, 'Layout Tree View pane:', 'Rearrange elements');
  else
    cxHintStyleController1.HideHint;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"
#include "cxHint.hpp"
#pragma link "cxHint"

void __fastcall TMyForm::Timer1Timer(TObject *Sender)
{
  TPoint P = GetMouseCursorPos();
  TdxCustomLayoutHitTest *AHitTest = dxLayoutControl1->GetHitTest(dxLayoutControl1->ScreenToClient(P));
  switch (AHitTest->HitTestCode())
  {
    case htAvailableItems: cxHintStyleController1->ShowHint(P.X, P.Y + 25, "Available Items pane:", "Create or show elements"); break;
    case htTreeViewItems:  cxHintStyleController1->ShowHint(P.X, P.Y + 25, "Layout Tree View pane:", "Rearrange elements"); break;
    default: cxHintStyleController1->HideHint();
  }
}
```

***

## Troubleshooting

- **Users cannot drag elements**: enable `Customization` or quick customization.
- **An element cannot be hidden by dragging**: its `AllowRemove` is `False`, or its parent group is `Locked`.
- **Undo does nothing**: nothing has been recorded yet (`CanUndo = False`), or only `Expanded` changed.
- **Saved layout restores incorrectly**: element names differ from the names at save time.
- **`LoadFromIniFile` raises `EClassNotFound: Class Main not found`**: the layout control has no `Name`.
