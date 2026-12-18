# Status Bar Toolbar Panels — DevExpress ExpressBars (VCL)

The toolbar panel style, available only on `TdxRibbonStatusBar`. The other panel types are in [status-bar.md](status-bar.md).

## When You Need This

- Dock a `TdxBar` toolbar into a status bar panel
- Build an Office-style Ribbon status bar (zoom slider, alignment buttons, keyboard indicators)

## Fifth Panel Type: Toolbar Panel (`TdxRibbonStatusBar` only)

`TdxStatusBarToolbarPanelStyle` turns a panel into a dock site for a `TdxBar` toolbar — this style is
only available on `TdxRibbonStatusBar` (unit `dxRibbonStatusBar`), not on the plain `TdxStatusBar`. Bind
the Ribbon Status Bar's `Ribbon` property to the form's `TdxRibbon` so its paint style stays in sync.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBar, dxRibbon, dxRibbonStatusBar;  // Declares TdxBar, TdxRibbon, and the Ribbon status bar types

procedure TMyForm.FormCreate(Sender: TObject);
var
  AToolbarPanel: TdxStatusBarPanel;
begin
  dxRibbonStatusBar1.Ribbon := dxRibbon1;  // Sync paint style with the Ribbon
  AToolbarPanel := dxRibbonStatusBar1.Panels.Add;
  AToolbarPanel.PanelStyleClass := TdxStatusBarToolbarPanelStyle;
  // MyToolbar: a TdxBar in the form's TdxBarManager.Bars, not currently docked elsewhere
  TdxStatusBarToolbarPanelStyle(AToolbarPanel.PanelStyle).Toolbar := MyToolbar;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#include "dxRibbon.hpp"
#include "dxRibbonStatusBar.hpp"  // Declares TdxBar, TdxRibbon, and the Ribbon status bar types
#pragma link "dxRibbonStatusBar"  // Required to use dxRibbonStatusBar.hpp declarations

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TdxStatusBarPanel *AToolbarPanel;
  dxRibbonStatusBar1->Ribbon = dxRibbon1;  // Sync paint style with the Ribbon
  AToolbarPanel = dxRibbonStatusBar1->Panels->Add();
  AToolbarPanel->PanelStyleClass = __classid(TdxStatusBarToolbarPanelStyle);
  // MyToolbar: a TdxBar in the form's TdxBarManager.Bars, not currently docked elsewhere
  ((TdxStatusBarToolbarPanelStyle*)AToolbarPanel->PanelStyle)->Toolbar = MyToolbar;
}
```

***

A toolbar can only be docked in one place at a time — you cannot place the same `TdxBar` in a Toolbar
Panel while it is also docked elsewhere (or in two Toolbar Panels at once).

**In the `.dfm`** the panel names its toolbar by string — `PanelStyle.ToolbarName = 'tbStatus'`, never
`PanelStyle.Toolbar` — and the toolbar is an `object tbStatus: TdxBar` block inside the `TdxBarManager` block
with no `DockingStyle` line; its buttons, submenus, and edit items are separate item blocks reached through
`ItemLinks`. A `TdxRibbon` is not required. Complete verified form (button, submenu, spin editor):
[dfm-worked-examples.md](dfm-worked-examples.md#a-ribbon-status-bar-with-a-toolbar-panel-verified).

### Several toolbar panels, a track bar, and keyboard indicators (verified)

An Office-style Ribbon status bar: document info on the left (stretching panel), then raised panels for
alignment buttons, a zoom percentage + zoom slider, and CAPS/INS indicators. Each toolbar panel has its own
`TdxBar` (`ItemLinks` as usual — buttons, `TdxBarStatic` text, `ButtonGroup` links). A non-bar control such as a
`TdxZoomTrackBar` gets onto a toolbar through a `TdxBarControlContainerItem` (unit `dxBarExtItems`) whose
`Control` names the control; the control itself is an ordinary top-level block of the form (the item
re-parents it at run time).

```dfm
  object dxRibbonStatusBar1: TdxRibbonStatusBar
    Left = 0
    Top = 475
    Width = 800
    Height = 25
    Panels = <
      item
        PanelStyleClassName = 'TdxStatusBarToolbarPanelStyle'
        PanelStyle.ToolbarName = 'barStatusInfo'
        Fixed = False
      end
      item
        PanelStyleClassName = 'TdxStatusBarToolbarPanelStyle'
        PanelStyle.ToolbarName = 'barStatusZoom'
        Bevel = dxpbRaised
      end
      item
        PanelStyleClassName = 'TdxStatusBarKeyboardStatePanelStyle'
        PanelStyle.CapsLockKeyAppearance.ActiveCaption = 'CAPS'
        PanelStyle.CapsLockKeyAppearance.InactiveCaption = 'CAPS'
        PanelStyle.InsertKeyAppearance.ActiveCaption = 'OVR'
        PanelStyle.InsertKeyAppearance.InactiveCaption = 'INS'
        Bevel = dxpbRaised
      end>
    Ribbon = dxRibbon1
  end
  object tbZoom: TdxZoomTrackBar
    Left = 500
    Top = 440
    TabOrder = 2
    Height = 20
    Width = 150
  end
```

In the `TdxBarManager` block (verified; toolbars without `DockingStyle`, as for every toolbar panel):

```dfm
    object barStatusZoom: TdxBar
      Caption = 'Zoom'
      CaptionButtons = <>
      ItemLinks = <
        item
          Visible = True
          ItemName = 'bsZoom'
        end
        item
          Visible = True
          ItemName = 'bccZoom'
        end>
      Visible = True
    end
    object bsZoom: TdxBarStatic
      Caption = '100 %'
      Category = 0
    end
    object bccZoom: TdxBarControlContainerItem
      Caption = 'Zoom'
      Category = 0
      Control = tbZoom
    end
```

Fields: `tbZoom: TdxZoomTrackBar; barStatusZoom: TdxBar; bsZoom: TdxBarStatic; bccZoom: TdxBarControlContainerItem;`.
Units: `dxRibbonStatusBar`, `dxBarExtItems`, `dxZoomTrackBar` (an ExpressEditors control — handle its
`Properties.OnChange` and update `bsZoom.Caption`). Panel `Bevel`: `dxpbNone`, `dxpbLowered`, `dxpbRaised`.
