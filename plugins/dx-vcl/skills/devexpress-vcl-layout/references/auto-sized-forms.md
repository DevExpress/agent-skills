# Auto-Sized Forms & Popups — ExpressLayoutControl

## When You Need This

- A form or popup sized to its layout
- Size caps
- `OccupiedClientWidth`/`Height`

## Cascading `AutoSize`

| Property | Effect |
|---|---|
| `TdxLayoutControl.AutoSize` (VCL `TControl.AutoSize`) | The layout control sizes itself to its groups/items |
| `TForm.AutoSize` | The form sizes itself to its auto-sizing child |

Set **both** to `True`. The form then follows the layout, both at startup and whenever items are added,
removed, shown, or hidden later. Nothing else needs to be called.

**Do not set the layout control's `Align` to `alClient`.** An `alClient` child always fills the current client
area, so it has no natural size for the form to adopt. Leave `Align = alNone`. With both `AutoSize` flags
set, the control fills the computed client area automatically.

**Set the root group to `ahLeft`/`avTop`.** A root group with `AlignHorz = ahClient` / `AlignVert = avClient`
(the IDE writes it for an `alClient` control) stretches to the control instead of giving it a content size, so the
control and the form keep their `.dfm` size (verified: a 640 × 420 form stayed 640 × 420 for 277 × 144 of content).
When you remove `alClient`, also change the root group block to `AlignHorz = ahLeft` and `AlignVert = avTop`
(in code: `LayoutControl.Items.AlignHorz := ahLeft; LayoutControl.Items.AlignVert := avTop`).

`LayoutControl.ApplyBestFit` resizes the control once to show all content (a temporary `AutoSize`; anchors can restrict it).

**Read the size the content needs** without auto-sizing: `LayoutControl.OccupiedClientWidth` /
`OccupiedClientHeight` (public, read-only; `-1` if not available yet — read them after the form is shown or
after `EndUpdate`). Verified on an `alClient` control of 640×460: `446` × `539` — the content's own size, which
can exceed the current client area (then the control scrolls). Use them to size a form or popup manually, for
example `ClientHeight := LayoutControl.OccupiedClientHeight` with `Constraints.MaxHeight` as a cap.

## Grow the Form as Items Are Added at Runtime

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxLayoutControl, dxLayoutContainer, cxButtons;

procedure TfrmMain.FormCreate(Sender: TObject);
var
  I: Integer;
  AButton: TcxButton;
begin
  AutoSize := True;  // The form adopts the layout's size
  dxLayoutControl1.AutoSize := True;
  dxLayoutControl1.BeginUpdate;  // One resize for the whole batch
  try
    for I := 0 to 5 do
    begin
      AButton := TcxButton.Create(Self);
      AButton.Caption := 'Button' + (I + 2).ToString;
      dxLayoutControl1Group_Root.CreateItemForControl(AButton);
    end;
  finally
    dxLayoutControl1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxLayoutControl.hpp"
#include "dxLayoutContainer.hpp"
#include "cxButtons.hpp"
#pragma link "dxLayoutControl"
#pragma link "dxLayoutContainer"
#pragma link "cxButtons"

void __fastcall TfrmMain::FormCreate(TObject *Sender)
{
  AutoSize = true;  // The form adopts the layout's size
  dxLayoutControl1->AutoSize = true;
  dxLayoutControl1->BeginUpdate();  // One resize for the whole batch
  try
  {
    for (int i = 0; i <= 5; i++)
    {
      TcxButton *AButton = new TcxButton(this);
      AButton->Caption = "Button" + IntToStr(i + 2);
      dxLayoutControl1Group_Root->CreateItemForControl(AButton);
    }
  }
  __finally
  {
    dxLayoutControl1->EndUpdate();
  }
}
```

***

Removing items (for example, with `ClearGroup` in [building-layouts.md](building-layouts.md#clear-one-group))
shrinks the form after `EndUpdate`. To cap growth, set the form's `Constraints.MaxWidth`/`MaxHeight` (and
`MinWidth`/`MinHeight` for a minimum size), for example `Constraints.MaxHeight := 480` / `Constraints->MaxHeight = 480`.

## Showing a Layout in a Popup

Use this when layout content (for example, details for a button or a grid row) must appear in a popup window
that is exactly as large as the content. There are two ways:

| Way | Choose it when |
|---|---|
| `TdxCalloutPopup` (unit `dxCalloutPopup`, ExpressCrossPlatformLibrary) | You want a balloon whose arrow points at a control. Positioning, animation, and closing on a click outside are built in |
| A borderless form (`BorderStyle = bsNone`) with both `AutoSize` flags from [Cascading `AutoSize`](#cascading-autosize) | You position, show, and hide the window yourself. Unlike the callout, it follows content changes while it is shown |

### Callout Popup

Put the popup content in a **separate** `TdxLayoutControl` on the form (not the form's main layout) with
`Visible = False` and `AutoSize = True`. `Popup(AControl)` moves this control into the popup window, and
`Close` (or a click outside the popup) moves it back, hidden again.

The popup takes its size from the control **when `Popup` is called**, and a hidden layout control does not
auto-size. It keeps its design-time or default size (300×250 when created in code), so the popup is too large.
Show and hide the control right before `Popup`. Both steps run before anything is painted, so nothing flickers.
The popup does not resize while it is open: after you change its content, call `Close` and then repeat both steps.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxCalloutPopup, dxLayoutControl;

// lcInfo: a second layout control on the form, Visible = False, AutoSize = True
procedure TfrmMain.btnShowInfoClick(Sender: TObject);
begin
  lcInfo.Visible := True;   // A hidden layout control does not auto-size:
  lcInfo.Visible := False;  //   show it once so it takes its content size
  dxCalloutPopup1.PopupControl := lcInfo;
  dxCalloutPopup1.Popup(btnShowInfo);  // The callout points at btnShowInfo
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxCalloutPopup.hpp"
#include "dxLayoutControl.hpp"
#pragma link "dxCalloutPopup"
#pragma link "dxLayoutControl"

// lcInfo: a second layout control on the form, Visible = false, AutoSize = true
void __fastcall TfrmMain::btnShowInfoClick(TObject *Sender)
{
  lcInfo->Visible = true;   // A hidden layout control does not auto-size:
  lcInfo->Visible = false;  //   show it once so it takes its content size
  dxCalloutPopup1->PopupControl = lcInfo;
  dxCalloutPopup1->Popup(btnShowInfo);  // The callout points at btnShowInfo
}
```

***

`Popup` takes a `TWinControl` (`Popup(AOwnerControl)` or `Popup(AOwnerControl, AOwnerBounds)`, bounds relative to
that control): a `TControl` such as a `TLabel` does not compile. To point at a non-windowed control or at a layout
item, pass its windowed parent (for example, the layout control) and the target rectangle in that parent's
coordinates. `Alignment` (default `cpaBottomCenter`) sets which side of the control the popup appears on. `AnimationOptions`
sets the show/hide animation. For other options, use the MCP.
