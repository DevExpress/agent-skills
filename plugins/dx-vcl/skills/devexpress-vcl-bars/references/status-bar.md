# Status Bar — DevExpress ExpressBars (VCL)

`TdxStatusBar` is a skinnable status bar whose panels can display text, state indicators, and keyboard
states. Each panel's type is selected through its `PanelStyleClass`.

**On a Ribbon form use `TdxRibbonStatusBar` (unit `dxRibbonStatusBar`)** — same `Panels`/`PanelStyleClass`
model; set its `Ribbon` property to inherit the Ribbon paint style. Only it supports the Toolbar Panel
style (`TdxStatusBarToolbarPanelStyle`), which embeds a `TdxBar`; a toolbar can be docked in only one place at a time.

**`.dfm`**: neither status bar has an `Align` property — it docks to the bottom itself; an `Align` line fails the
form load. To replace an existing status label or panel, delete its block and write a new status bar block from
[dfm-worked-examples.md](dfm-worked-examples.md#a-status-bar-with-a-text-panel-and-a-state-indicator-panel); do not
change the class name of the old block.

## When You Need This

- Status bar panel types (text, container, state indicator, keyboard state) and their `.dfm`

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxStatusBar` | `dxStatusBar` | The plain (non-Ribbon) status bar control |
| `TdxRibbonStatusBar` | `dxRibbonStatusBar` | Status bar designed for Ribbon forms; links to a `TdxRibbon` via its `Ribbon` property and adds the Toolbar Panel style |
| `TdxStatusBarPanel` | `dxStatusBar` | A status bar panel (used by both status bar controls) |
| `TdxStatusBarTextPanelStyle` | `dxStatusBar` | Text panel style |
| `TdxStatusBarStateIndicatorPanelStyle` | `dxStatusBar` | State-indicator panel style (indicators such as `sitRed`) |
| `TdxStatusBarKeyboardStatePanelStyle` | `dxStatusBar` | Keyboard-state panel style (`dxksCapsLock`, `dxksNumLock`, `dxksScrollLock`, `dxksInsert`) |
| `TdxStatusBarContainerPanelStyle` | `dxStatusBar` | Container panel style; hosts another control (e.g., a progress bar) inside the status bar |
| `TdxStatusBarToolbarPanelStyle` | `dxRibbonStatusBar` | Toolbar panel style; hosts a `TdxBar` toolbar. **`TdxRibbonStatusBar` only** — not available on `TdxStatusBar` |

## Basic Usage: create three panel types

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxStatusBar;  // Declares the TdxStatusBar control and related types

procedure TMyForm.FormCreate(Sender: TObject);
var
  ATextPanel, AIndicatorPanel, AKeyboardPanel: TdxStatusBarPanel;
  AIndicators: TdxStatusBarStateIndicators;
  AKeyboardPanelStyle: TdxStatusBarKeyboardStatePanelStyle;
begin
  dxStatusBar1.Panels.BeginUpdate;  // Initiates the following batch change
  try
    // Create and configure an indicator panel
    AIndicatorPanel := dxStatusBar1.Panels.Add;
    AIndicatorPanel.PanelStyleClass := TdxStatusBarStateIndicatorPanelStyle;
    AIndicators := TdxStatusBarStateIndicatorPanelStyle(AIndicatorPanel.PanelStyle).Indicators;
    AIndicators.Add.IndicatorType := sitRed;  // Creates a red indicator
    // Create and configure a text panel
    ATextPanel := dxStatusBar1.Panels.Add;
    ATextPanel.PanelStyleClass := TdxStatusBarTextPanelStyle;
    (ATextPanel.PanelStyle as TdxStatusBarTextPanelStyle).Font.Style := [fsBold];
    ATextPanel.Text := 'Disconnected';  // Defines a status message for the created text panel
    ATextPanel.Fixed := False;  // Disables panel width limitations
    // Create and configure a keyboard status panel
    AKeyboardPanel := dxStatusBar1.Panels.Add;
    AKeyboardPanel.PanelStyleClass := TdxStatusBarKeyboardStatePanelStyle;
    AKeyboardPanelStyle := AKeyboardPanel.PanelStyle as TdxStatusBarKeyboardStatePanelStyle;
    // Hide the scroll lock status
    AKeyboardPanelStyle.KeyboardStates := [dxksCapsLock, dxksNumLock, dxksInsert];
  finally
    dxStatusBar1.Panels.EndUpdate;  // Calls EndUpdate regardless of the batch operation's success
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxStatusBar.hpp"  // Declares the TdxStatusBar control and related types
#pragma link "dxStatusBar"  // Required to use dxStatusBar.hpp declarations

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TdxStatusBarPanel *ATextPanel, *AIndicatorPanel, *AKeyboardPanel;
  TdxStatusBarStateIndicators *AIndicators;
  TdxStatusBarKeyboardStatePanelStyle *AKeyboardPanelStyle;
  dxStatusBar1->Panels->BeginUpdate();
  try
  {
    AIndicatorPanel = dxStatusBar1->Panels->Add();
    AIndicatorPanel->PanelStyleClass = __classid(TdxStatusBarStateIndicatorPanelStyle);
    AIndicators = ((TdxStatusBarStateIndicatorPanelStyle*)AIndicatorPanel->PanelStyle)->Indicators;
    AIndicators->Add()->IndicatorType = sitRed;
    ATextPanel = dxStatusBar1->Panels->Add();
    ATextPanel->PanelStyleClass = __classid(TdxStatusBarTextPanelStyle);
    ((TdxStatusBarTextPanelStyle*)ATextPanel->PanelStyle)->Font->Style = TFontStyles() << fsBold;
    ATextPanel->Text = "Disconnected";
    ATextPanel->Fixed = false;
    AKeyboardPanel = dxStatusBar1->Panels->Add();
    AKeyboardPanel->PanelStyleClass = __classid(TdxStatusBarKeyboardStatePanelStyle);
    AKeyboardPanelStyle = (TdxStatusBarKeyboardStatePanelStyle*)AKeyboardPanel->PanelStyle;
    AKeyboardPanelStyle->KeyboardStates = TdxStatusBarKeyboardStates() << dxksCapsLock << dxksNumLock << dxksInsert;
  }
  __finally
  {
    dxStatusBar1->Panels->EndUpdate();
  }
}
```

***

## Fourth Panel Type: Container Panel

`TdxStatusBarContainerPanelStyle` turns a panel into a container that can host another control (an
image, edit field, progress bar, checkbox, etc.) inside the status bar.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxStatusBar;  // Declares the TdxStatusBar control and related types

procedure TMyForm.FormCreate(Sender: TObject);
var
  AContainerPanel: TdxStatusBarPanel;
begin
  AContainerPanel := dxStatusBar1.Panels.Add;
  AContainerPanel.PanelStyleClass := TdxStatusBarContainerPanelStyle;
  // Forces the hosted control to fill the whole panel area
  TdxStatusBarContainerPanelStyle(AContainerPanel.PanelStyle).AlignControl := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxStatusBar.hpp"  // Declares the TdxStatusBar control and related types
#pragma link "dxStatusBar"  // Required to use dxStatusBar.hpp declarations

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TdxStatusBarPanel *AContainerPanel;
  AContainerPanel = dxStatusBar1->Panels->Add();
  AContainerPanel->PanelStyleClass = __classid(TdxStatusBarContainerPanelStyle);
  // Forces the hosted control to fill the whole panel area
  ((TdxStatusBarContainerPanelStyle*)AContainerPanel->PanelStyle)->AlignControl = true;
}
```

***

### Hosting a control in the container panel

The control is not hosted by the panel itself but by a **container control**, class
`TdxStatusBarContainerControl` (unit `dxStatusBar`, a `TcxControl` parented to the status bar), referenced by
the panel style's published `Container` property (`TdxStatusBarContainerPanelStyle.Container` — marked "for
internal use" in the source and absent from the API docs, but required when hand-authoring a `.dfm`). The
hosted control's `Parent` is that container; with `AlignControl = True` (default) it fills the panel.

**In code**: assigning `PanelStyleClass := TdxStatusBarContainerPanelStyle` at run time **creates** the
container automatically (owner = the form); just parent the control to it:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxStatusBar, cxButtons;
var
  APanel: TdxStatusBarPanel;
  AButton: TcxButton;
begin
  APanel := dxStatusBar1.Panels.Add;
  APanel.PanelStyleClass := TdxStatusBarContainerPanelStyle;   // also creates PanelStyle.Container
  APanel.Width := 100;
  AButton := TcxButton.Create(Self);
  AButton.Caption := 'Details';
  AButton.OnClick := DetailsButtonClick;
  AButton.Parent := TdxStatusBarContainerPanelStyle(APanel.PanelStyle).Container;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxStatusBar.hpp"
#include "cxButtons.hpp"
#pragma link "cxButtons"
TdxStatusBarPanel *APanel = dxStatusBar1->Panels->Add();
APanel->PanelStyleClass = __classid(TdxStatusBarContainerPanelStyle);   // also creates PanelStyle->Container
APanel->Width = 100;
TcxButton *AButton = new TcxButton(this);
AButton->Caption = "Details";
AButton->OnClick = DetailsButtonClick;
AButton->Parent = ((TdxStatusBarContainerPanelStyle*)APanel->PanelStyle)->Container;
```

***

**In a `.dfm`**: the container is **not** created while the form loads — the `.dfm` must contain it. Write
the container as a nested `object ...: TdxStatusBarContainerControl` inside the status bar, the hosted
control nested inside the container, and `PanelStyle.Container = <container name>` on the panel; declare both
the container and the control as fields of the form class. Exact pattern (as saved by the IDE):
[dfm-worked-examples.md](dfm-worked-examples.md#a-status-bar-container-panel-hosting-a-control).

Fifth panel type, the toolbar panel (`TdxRibbonStatusBar` only): [status-bar-toolbar-panels.md](status-bar-toolbar-panels.md).

## Configuration Options

| Property | Description |
|---|---|
| `Panel.PanelStyleClass` | Selects the panel type (text / container / state-indicator / keyboard-state / toolbar) |
| `Panel.Text` | Text shown by a text panel |
| `Panel.Fixed` | When `False`, removes panel width limitations |
| `TextPanelStyle.Font.Style` | Font style of a text panel (e.g., `[fsBold]`) |
| `StateIndicatorPanelStyle.Indicators.Add.IndicatorType` | Indicator appearance (e.g., `sitRed`) |
| `KeyboardStatePanelStyle.KeyboardStates` | Set of keyboard states; default all four: `[dxksCapsLock, dxksNumLock, dxksScrollLock, dxksInsert]`. `FullRect` (Boolean) |
| `KeyboardStatePanelStyle.CapsLockKeyAppearance`, `NumLockKeyAppearance`, `ScrollLockKeyAppearance`, `InsertKeyAppearance` → `.ActiveCaption` / `.InactiveCaption` | Indicator text per state, e.g. `InsertKeyAppearance.ActiveCaption = 'INS'`, `.InactiveCaption = 'OVR'` (`.dfm`: `PanelStyle.NumLockKeyAppearance.ActiveCaption = 'NUM'`, verified) |
| `Panel.Bevel` | `dxpbNone`, `dxpbLowered`, `dxpbRaised` |
| `ContainerPanelStyle.AlignControl` | When `True` (default), resizes the hosted control to fill the panel |
| `TdxRibbonStatusBar.Ribbon` | `TdxRibbon` this status bar is bound to (paint style sync) |
| `ToolbarPanelStyle.Toolbar` | The `TdxBar` docked into a Toolbar Panel — `TdxRibbonStatusBar` only |
| `AutoSize` | `True` resizes the status bar to fit its panels |
| `SimplePanelStyle.Active` | Show one simple text panel instead of all panels (like `TStatusBar.SimplePanel`) |
| `TextPanelStyle.AutoHint` | Text panel shows the current control/item hint |
| `KeyboardStatePanelStyle.CapsLockKeyAppearance` (also `NumLock`/`ScrollLock`/`Insert`...) `.ActiveFontColor`/`InactiveFontColor` | Set to `clDefault` on a Ribbon status bar to use the Ribbon paint style |
| `TdxCustomStatusBar.DefaultUseGlobalSkin` | **Class** property (`TdxDefaultBoolean`, unit `dxCore`) for all status bars; default `bDefault` follows the project-wide Project Settings choice — leave it; set it in the project source only to override that choice for all status bars ([skins.md](skins.md)) |

## Troubleshooting

- **Panel shows nothing**: set `PanelStyleClass` before configuring the typed `PanelStyle`.
- **C++ linker error**: add `#pragma link "dxStatusBar"` (or `#pragma link "dxRibbonStatusBar"`) to the `.cpp` file.
- **Panel width fixed unexpectedly**: set `Panel.Fixed := False`.
- **Hosted control isn't sized to the panel**: set `ContainerPanelStyle.AlignControl := True`.
- **Hosted control sits at the status bar's left edge / outside the panel** (hand-written `.dfm`): the control is nested directly in the status bar or the panel has no `PanelStyle.Container` — nest it in a `TdxStatusBarContainerControl` object and reference that object from the panel.
- **`TdxStatusBarToolbarPanelStyle` not found / toolbar panel unavailable**: this panel style requires
  `TdxRibbonStatusBar` (unit `dxRibbonStatusBar`) — it does not exist on the plain `TdxStatusBar`.
- **Toolbar will not dock into a Toolbar Panel**: the same `TdxBar` cannot be docked in two places at once —
  undock it from its current location first.
