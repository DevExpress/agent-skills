# Splitters & Rounded Corners — ExpressLayoutControl

## When You Need This

- Splitters (collapsible, `OnMoved`/`OnCanResize`)
- Rounded corners

## Splitter Items (`TdxLayoutSplitterItem`, unit `dxLayoutContainer`)

`Group.CreateItem(TdxLayoutSplitterItem)` adds a splitter that resizes the elements on either side of it.
The parent's `LayoutDirection` determines its orientation: `ldHorizontal` groups get vertical splitters,
and `ldVertical` groups get horizontal ones.

# [Delphi](#tab/tabid-delphi)
```delphi
ALayoutGroup.CreateItemForControl(cxMemo1);
ALayoutGroup.CreateItem(TdxLayoutSplitterItem);  // Between the memo and the grid
ALayoutGroup.CreateItemForControl(cxGrid1);
```

# [C++](#tab/tabid-cpp)
```cpp
ALayoutGroup->CreateItemForControl(cxMemo1);
ALayoutGroup->CreateItem(__classid(TdxLayoutSplitterItem));
ALayoutGroup->CreateItemForControl(cxGrid1);
```

***

| Member | Description |
|---|---|
| `AllowCloseOnClick` | `True` = a click collapses/restores its target element (the "Collapsible" menu command). Default `False` |
| `Close` / `Open` / `IsClosed` | Collapse/restore in code, or read the state |
| `OnMoved` / `OnClosed` / `OnOpened` | `TdxLayoutSplitterItemMovedEvent = procedure(Sender: TdxLayoutSplitterItem; AArgs: TdxLayoutSplitterItemMovedEventArgs) of object` |
| `OnCanResize` | `TdxLayoutItemCanResizeEvent = procedure(Sender: TObject; AItem: TdxCustomLayoutItem; var ANewSize: Integer; var AAccept: Boolean) of object` |
| `AArgs.NearItem` / `FarItem` | Elements on each side |
| `AArgs.NewNearItemBounds` / `NewFarItemBounds` (and `Old*`) | `TRect` bounds after (before) the move |

`OnMoved` can fire many times during one drag.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.dxLayoutSplitterItem1Moved(
  Sender: TdxLayoutSplitterItem; AArgs: TdxLayoutSplitterItemMovedEventArgs);
begin
  Caption := AArgs.NearItem.Name + ' Item Width: ' + IntToStr(AArgs.NewNearItemBounds.Width) + ' ' +
    AArgs.FarItem.Name + ' Item Width: ' + IntToStr(AArgs.NewFarItemBounds.Width);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::dxLayoutSplitterItem1Moved(
  TdxLayoutSplitterItem *Sender, TdxLayoutSplitterItemMovedEventArgs *AArgs)
{
  Caption = AArgs->NearItem->Name + " Item Width: " + IntToStr(AArgs->NewNearItemBounds.Width()) + " " +
    AArgs->FarItem->Name + " Item Width: " + IntToStr(AArgs->NewFarItemBounds.Width());
}
```

***

## Rounded Corners

`TdxCustomLayoutControl.DefaultRoundedMode` (class property, unit `dxLayoutControl`) enables rounded
corners for groups and for items hosting supported DevExpress controls in every layout control. Set it in the
project source before any form is created. `LayoutControl.RoundedMode` (`TdxDefaultBoolean`: `bTrue`/`bFalse`/`bDefault`,
unit `dxCore`) overrides it for one control, `Group.RoundedMode` for one group, and
`Item.ControlOptions.RoundedMode` for one item's control border.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Vcl.Forms, dxLayoutControl;

begin
  TdxCustomLayoutControl.DefaultRoundedMode := True;
  Application.Initialize;
  Application.MainFormOnTaskBar := True;
  Application.CreateForm(TMyForm, MyForm);
  Application.Run;
end.
```

# [C++](#tab/tabid-cpp)
```cpp
#include <vcl.h>
#include "dxLayoutControl.hpp"
#pragma hdrstop
#include <tchar.h>
USEFORM("Unit1.cpp", MyForm);

int WINAPI _tWinMain(HINSTANCE, HINSTANCE, LPTSTR, int)
{
  TdxCustomLayoutControl::DefaultRoundedMode = true;
  Application->Initialize();
  Application->MainFormOnTaskBar = true;
  Application->CreateForm(__classid(TMyForm), &MyForm);
  Application->Run();
  return 0;
}
```

***

## Troubleshooting

- **Splitter has no effect**: it must sit between two elements along the parent group's direction.
- **Rounded corners not applied**: set `DefaultRoundedMode` before `Application.CreateForm`. Only supported
  DevExpress controls get rounded item borders.
