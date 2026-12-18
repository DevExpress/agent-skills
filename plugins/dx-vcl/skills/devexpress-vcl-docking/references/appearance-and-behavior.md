# Dock Panel Appearance, Caption Buttons, and Auto Hide (VCL)

Docking-specific appearance and behavior. Unit `dxDockControl` unless noted. Dock controls follow the
application skin; override it per manager via `LookAndFeel.SkinName`/`NativeStyle`. The app-wide skin and
palette (Project Settings files, `TdxSkinController` for run-time switching), skin units, high DPI, and render
mode belong to the **`devexpress-vcl-appearance`** skill.

## When You Need This

- Painting style, colors, fonts, caption images and buttons
- Auto hide and its timing
- A manager skin

## Painting Style — `TdxDockingManager.LookAndFeel`

Four styles: Standard, NET, XP, and Office11, set via the manager's `LookAndFeel: TcxLookAndFeel` (unit
`cxLookAndFeels`). A `TcxLookAndFeelController` or `TdxSkinController` on a form gives dock controls the same
look as other DevExpress controls. Under XP/Office11 the color scheme comes from system settings — only fonts
are configurable. The default is `NativeStyle = True` (Windows theme), which also ignores panel `Color`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxDockControl, cxLookAndFeels;

dxDockingManager1.LookAndFeel.Kind := lfOffice11;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxLookAndFeels.hpp"

dxDockingManager1->LookAndFeel->Kind = lfOffice11;
```

***

`TcxLookAndFeelKind = (lfFlat, lfStandard, lfUltraFlat, lfOffice11)` is deprecated (skins are recommended).
Local docs map only `lfOffice11` to a named docking style — confirm the Standard/NET/XP mapping via MCP
before asserting it.

`TdxDockingManager.DockStyle` (`dsStandard`, `dsVS2005` = Visual Studio-style docking mode) is a separate
docking-behavior setting, independent of `LookAndFeel`; pair `dsVS2005` with `doFillDockingSelection` in
`Options` for a filled drop preview. In a `.dfm`: `DockStyle = dsVS2005` in the manager block
([design-time-dfm-containers.md](design-time-dfm-containers.md#ide-style-form-with-containers-verified)).

## Color, Font, and Caption Image

| Member | Description |
|---|---|
| Panel `Color` | Client area and children with `ParentColor = True` — **painted only when the manager's `LookAndFeel.NativeStyle = False`** and `Kind` is not `lfOffice11` and no skin applies. The default (`NativeStyle = True`, also with no manager on the form) paints the Windows theme and ignores `Color` |
| Panel `Font` | Caption and children with `ParentFont = True` |
| `TdxDockingManager.Color` / `.Font` | Copied to every dock control whose `ManagerColor`/`ManagerFont` is `True` (default) |
| `ManagerColor` / `ManagerFont` | `False` → the control keeps its own `Color`/`Font`. Assigning `Color`/`Font` in code sets them to `False` automatically; a `.dfm` must contain the `False` lines, or the manager overwrites the panel's `Color`/`Font` at load |
| `ImageIndex` (default `-1`) | Image from `TdxDockingManager.Images` (assign an image list first); shown in the caption, tab, and auto hide label |
| `Caption` | Text in the caption, tab, and auto hide label |

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockingManager1.Color := clInfoBk;        // all panels with ManagerColor = True
dxDockingManager1.Font.Name := 'Segoe UI';  // all panels with ManagerFont = True
dxDockPanel1.ManagerFont := False;
dxDockPanel1.Font.Style := [fsBold];        // this panel only
dxDockingManager1.Images := ImageList1;
dxDockPanel1.ImageIndex := 3;
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockingManager1->Color = clInfoBk;        // all panels with ManagerColor = true
dxDockingManager1->Font->Name = "Segoe UI"; // all panels with ManagerFont = true
dxDockPanel1->ManagerFont = false;
dxDockPanel1->Font->Style = TFontStyles() << fsBold;   // this panel only
dxDockingManager1->Images = ImageList1;
dxDockPanel1->ImageIndex = 3;
```

***

### One panel with its own color and font in a `.dfm` (verified)

Yellow background and a font twice the form's size (`Font.Height` −12 → −24) for one panel. Without
`ManagerColor = False`/`ManagerFont = False` the manager overwrites both at load; without
`LookAndFeel.NativeStyle = False` on the manager, the panel loads with `Color = clYellow` but is still drawn
in the theme color.

```dfm
  object dxDockingManager1: TdxDockingManager
    Color = clBtnFace
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    LookAndFeel.NativeStyle = False
  end
  ...
        object dxDockPanel2: TdxDockPanel
          Caption = 'Document'
          Color = clYellow
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -24
          Font.Name = 'Segoe UI'
          Font.Style = []
          ManagerColor = False
          ManagerFont = False
          DockingType = 0
          OriginalWidth = 185
          OriginalHeight = 140
        end
```

The panel `Font` changes the caption text and the panel's child controls that keep `ParentFont = True`.

## Caption Buttons

A caption shows when `ShowCaption = True` and the control is docked to a site or is in a side container
(container captions: see the `do*HasCaption` options in [containers.md](containers.md#docking-manager-options)).
`CaptionButtons: TdxCaptionButtons` selects the standard buttons (default `[cbMaximize, cbHide, cbClose]`):

| Button | Shown | Action |
|---|---|---|
| `cbClose` | With the caption | `Visible := False` (stays docked); `doUndockOnClose`/`doFreeOnClose` undock/free instead; `OnCloseQuery` can cancel or replace it ([runtime-docking.md](runtime-docking.md#show-hide-close-create-and-destroy)) |
| `cbHide` | Only when not floating | Toggles auto hide |
| `cbMaximize` | Only inside a side container | Makes the control the container's active (maximized) child; click again to restore. Code: `ActiveChild`/`ActiveChildIndex` |

`CaptionButtons` is a **set**, not a collection: in a `.dfm` write `CaptionButtons = []` (no buttons) or
`CaptionButtons = [cbClose]` inside the panel's block. `CaptionButtons = <>` fails at form load with
`EReadError: Error reading dxDockPanel1.CaptionButtons: Invalid property value` (`<>` is the empty
*collection* used by `CustomCaptionButtons.Buttons`).

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockPanel1.CaptionButtons := [];          // no Maximize, Auto Hide, or Close button
dxDockPanel2.CaptionButtons := [cbClose];   // Close only
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockPanel1->CaptionButtons = TdxCaptionButtons();            // no Maximize, Auto Hide, or Close button
dxDockPanel2->CaptionButtons = TdxCaptionButtons() << cbClose; // Close only
```

***

To hide the whole caption bar (title and buttons), set `ShowCaption := False` instead.

Custom buttons (no built-in action) render left of the standard ones: `TdxDockControlCaptionButton` items
(`Visible`, `Enabled`, `ImageIndex`, `OnClick`) in `CustomCaptionButtons.Buttons`; images come from
`CustomCaptionButtons.Images`.

## Auto Hide

`AutoHide := True` (or the `cbHide` button) slides a docked control out when the mouse leaves it; a label
(caption + image) appears on a bar at the host dock site's edge, and pointing at it shows the control. Only
controls on a dock site can auto hide (`AutoHideHostSite` is `nil` while floating). An active control (clicked,
focused child, `Activate`, or `dxDockingController.ActiveDockControl := …`) does not hide while active.

- **Show/hide from code** (verified): `Panel.Activate` slides it in and keeps it shown while it is active;
  `AutoHideHostSite.ShowingControl := nil` hides it (also when active). `ShowingControl := Panel` alone shows a
  non-active panel only until the auto hide timer hides it again (mouse not over it, ~`AutoHideInterval`).
  `ShowingControl` changes when the slide animation ends (~0.2 s), so reading it right after an assignment
  returns the old value — react via `TdxDockSite.OnShowControl`/`OnHideControl(Sender: TdxDockSite; AControl:
  TdxCustomDockControl)`. For a panel inside an auto hidden container, use the container (`AutoHideControl`).
- **Stays shown at startup**: the form focuses its `ActiveControl` (default: first focusable control) when
  shown; if that control is inside the auto hidden panel, the panel is active and never hides. Set the form's
  `ActiveControl` to a control outside it (`Activate` on another panel in `FormCreate` is not enough).
- **Edge**: nearest site edge by default; override in `OnGetAutoHidePosition`.
- **Events**: `OnAutoHideChanging`/`OnAutoHideChanged(Sender: TdxCustomDockControl)`.
- **Timing** (`TdxDockingManager`): `AutoHideInterval` (delay before hiding), `AutoShowInterval` (delay before
  showing), `AutoHideMovingInterval`/`AutoHideMovingSize` (slide step time/pixels).
- **Containers**: a tab container's labels show the active child's caption + image and only images for others
  (`AutoHideBarExpandAllTabs := True` on the container: captions for all children); a side container's label
  lists child captions separated by commas. A panel inside an auto hidden container has `AutoHide = False` and
  `CanAutoHide = False` — toggle the container's `AutoHide`.

# [Delphi](#tab/tabid-delphi)
```delphi
// F1 toggles an auto hidden help panel
procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key <> VK_F1) or not HelpPanel.AutoHide then Exit;
  if HelpPanel.AutoHideHostSite.ShowingControl = nil then
    HelpPanel.Activate   // shows it; stays shown while active
  else
    HelpPanel.AutoHideHostSite.ShowingControl := nil;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// F1 toggles an auto hidden help panel
void __fastcall TForm1::FormKeyDown(TObject *Sender, WORD &Key, TShiftState Shift)
{
  if (Key != VK_F1 || !HelpPanel->AutoHide) return;
  TdxDockSite *ASite = HelpPanel->AutoHideHostSite;
  if (ASite->ShowingControl == NULL)
    HelpPanel->Activate();   // shows it; stays shown while active
  else
    ASite->ShowingControl = NULL;
}
```

***

## Troubleshooting

- **Panel ignores manager `Color`/`Font`**: its `ManagerColor`/`ManagerFont` is `False` — set it back to `True`.
- **`Color` has no effect** (property set, panel still gray/white): the default native style is active. Set the
  manager's `LookAndFeel.NativeStyle := False` (no Office11 kind, no skin) — see [Color, Font](#color-font-and-caption-image).
- **Caption image missing**: assign `TdxDockingManager.Images` before using `ImageIndex`.
- **No Auto Hide button**: the control is floating, or `cbHide` is not in `CaptionButtons`.
