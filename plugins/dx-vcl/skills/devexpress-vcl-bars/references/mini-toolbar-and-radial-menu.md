# Mini Toolbar & Radial Menu — DevExpress ExpressBars (VCL)

`TdxRibbonMiniToolbar` and `TdxRibbonRadialMenu`. Popup menus are in [popup-menus-and-persistence.md](popup-menus-and-persistence.md).

## When You Need This

- Show an Office-style Mini Toolbar next to a selection
- Show commands in a radial (circular) menu

## Mini Toolbar

`TdxRibbonMiniToolbar` (unit `dxRibbonMiniToolbar`) is the semi-transparent toolbar Office shows next to a
selection. It is a top-level block with `ItemLinks` (link existing items — font name/size edit items, Bold,
color gallery) and `Ribbon`; the form must have a bar manager. Show it from code: `Popup` (at the mouse
pointer) or `Popup(APopupMenu)` — the Mini Toolbar **plus** a context menu below it (Word's right-click).

Verified `.dfm`:

```dfm
  object dxRibbonMiniToolbar1: TdxRibbonMiniToolbar
    ItemLinks = <
      item
        Visible = True
        ItemName = 'beFontName'
      end
      item
        ViewLevels = [ivlSmallIcon]
        Visible = True
        ItemName = 'beFontSize'
      end
      item
        Visible = True
        ItemName = 'btnBold'
      end>
    Ribbon = dxRibbon1
  end
```

# [Delphi](#tab/tabid-delphi)
```delphi
// cxRichEdit1.OnContextPopup (TContextPopupEvent): Mini Toolbar + menu when text is selected
procedure TMainForm.cxRichEdit1ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
begin
  if cxRichEdit1.SelLength > 0 then
    dxRibbonMiniToolbar1.Popup(dxRibbonPopupMenu1)
  else
    dxRibbonPopupMenu1.PopupFromCursorPos;
  Handled := True;                      // suppress the control's own menu
end;

// cxRichEdit1.OnMouseUp: Mini Toolbar alone after a mouse selection
procedure TMainForm.cxRichEdit1MouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Button = mbLeft) and (cxRichEdit1.SelLength > 0) then
    dxRibbonMiniToolbar1.Popup;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonMiniToolbar.hpp"

void __fastcall TMainForm::cxRichEdit1ContextPopup(TObject *Sender, TPoint &MousePos, bool &Handled)
{
  if (cxRichEdit1->SelLength > 0)
    dxRibbonMiniToolbar1->Popup(dxRibbonPopupMenu1);
  else
    dxRibbonPopupMenu1->PopupFromCursorPos();
  Handled = true;
}

void __fastcall TMainForm::cxRichEdit1MouseUp(TObject *Sender, TMouseButton Button, TShiftState Shift, int X, int Y)
{
  if (Button == mbLeft && cxRichEdit1->SelLength > 0)
    dxRibbonMiniToolbar1->Popup();
}
```

***

The same `OnContextPopup` handler can pick the radial menu instead (`dxRibbonRadialMenu1.PopupFromCursorPos`)
according to an app option.

## Radial Menu

`TdxRibbonRadialMenu` shows up to 8 commands per level around a central button (`Glyph`); subitems open
nested levels. Populate `ItemLinks` like a popup menu. Set `Ribbon`
to use the Ribbon's skin and KeyTips. The form must contain a bar manager. In the `.dfm` it is a top-level block
like a popup menu: `BarManager`, `ItemLinks = < item ... ItemName = '...' end >`, `Ribbon`; a linked
`TdxBarSubItem` becomes a nested wheel, and `ButtonGroup`/`BeginGroup` on links work as in a toolbar.

| Method | Mode |
|---|---|
| `Popup(X, Y)` / `PopupFromCursorPos` | Popup mode — expanded; closes after a command or outside click |
| `Show(X, Y)` | Collapsible mode — stays on screen as the central button until `Hide` |
| `Hide` | Close in any mode (`OnPopup`, `OnCloseUp`, `OnExpand`, `OnCollapse` track state) |
