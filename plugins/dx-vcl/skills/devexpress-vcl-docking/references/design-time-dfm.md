# Design Time: Writing the `.dfm` — DevExpress ExpressDocking Library (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressDocking Library in a `.dfm`

When panels are docked onto a `TdxDockSite` at design time, the IDE creates and names every
`TdxLayoutDockSite` and tab/side container itself and writes the docking result as a **nested tree**: each docking level is a layout site holding the remaining area plus the
docked control, and each control records where it is docked in an integer `DockingType`. A hand-written `.dfm`
must reproduce that tree exactly — it is the stored result of the `DockTo` calls, not a list of panels.

### Minimal Form (verified)

The Quick Start layout: Explorer on the left, Output across the full bottom, Properties on the right of the
remaining area (= `DockTo(dxDockSite1, dtLeft)`, `DockTo(dxDockSite1, dtBottom)`,
`DockTo(dxDockPanel2.LayoutDockSite, dtRight)`), with a memo inside the Output panel.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 400
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object dxDockSite1: TdxDockSite
    Left = 0
    Top = 0
    Width = 600
    Height = 400
    Align = alClient
    DockingType = 5
    OriginalWidth = 600
    OriginalHeight = 400
    object dxLayoutDockSite2: TdxLayoutDockSite
      DockingType = 0
      OriginalWidth = 300
      OriginalHeight = 200
      object dxLayoutDockSite3: TdxLayoutDockSite
        DockingType = 0
        OriginalWidth = 300
        OriginalHeight = 200
        object dxLayoutDockSite1: TdxLayoutDockSite
          DockingType = 0
          OriginalWidth = 300
          OriginalHeight = 200
        end
        object dxDockPanel1: TdxDockPanel
          Width = 200
          Height = 260
          Caption = 'Explorer'
          DockingType = 1
          OriginalWidth = 200
          OriginalHeight = 140
        end
      end
      object dxDockPanel3: TdxDockPanel
        Width = 185
        Height = 260
        Caption = 'Properties'
        DockingType = 3
        OriginalWidth = 185
        OriginalHeight = 140
      end
    end
    object dxDockPanel2: TdxDockPanel
      Width = 600
      Height = 140
      Caption = 'Output'
      DockingType = 4
      OriginalWidth = 185
      OriginalHeight = 140
      object Memo1: TMemo
        Left = 0
        Top = 0
        Width = 596
        Height = 111
        Align = alClient
        TabOrder = 0
      end
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  dxDockControl, dxDockPanel;

type
  TForm1 = class(TForm)
    dxDockSite1: TdxDockSite;
    dxLayoutDockSite1: TdxLayoutDockSite;
    dxLayoutDockSite2: TdxLayoutDockSite;
    dxLayoutDockSite3: TdxLayoutDockSite;
    dxDockPanel1: TdxDockPanel;
    dxDockPanel2: TdxDockPanel;
    dxDockPanel3: TdxDockPanel;
    Memo1: TMemo;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Vcl.Forms.hpp>
#include "dxDockControl.hpp"
#include "dxDockPanel.hpp"

class TForm1 : public TForm
{
__published:
  TdxDockSite *dxDockSite1;
  TdxLayoutDockSite *dxLayoutDockSite1;
  TdxLayoutDockSite *dxLayoutDockSite2;
  TdxLayoutDockSite *dxLayoutDockSite3;
  TdxDockPanel *dxDockPanel1;
  TdxDockPanel *dxDockPanel2;
  TdxDockPanel *dxDockPanel3;
  TMemo *Memo1;
public:
  __fastcall TForm1(TComponent* Owner);
};

// Unit1.cpp
#pragma link "dxDockControl"
#pragma link "dxDockPanel"
#pragma resource "*.dfm"
```

***

### Left, Center, Right (verified)

Left panel, a center panel that fills the rest, right panel — the stored result of
`DockTo(dxDockSite1, dtClient)` for the center panel (**first**), then `dtLeft` and `dtRight` to `dxDockSite1`.
Header properties of the form as in the minimal form above; fields: `dxDockSite1`, `dxLayoutDockSite1`…`3`,
`dxDockPanel1`…`3`, `Memo1`, units `dxDockControl`, `dxDockPanel`.

```dfm
  object dxDockSite1: TdxDockSite
    Left = 0
    Top = 0
    Width = 800
    Height = 500
    Align = alClient
    DockingType = 5
    OriginalWidth = 800
    OriginalHeight = 500
    object dxLayoutDockSite3: TdxLayoutDockSite
      DockingType = 0
      OriginalWidth = 300
      OriginalHeight = 200
      object dxLayoutDockSite2: TdxLayoutDockSite
        DockingType = 0
        OriginalWidth = 300
        OriginalHeight = 200
        object dxLayoutDockSite1: TdxLayoutDockSite
          DockingType = 0
          OriginalWidth = 300
          OriginalHeight = 200
        end
        object dxDockPanel2: TdxDockPanel
          Caption = 'Document'
          DockingType = 0
          OriginalWidth = 185
          OriginalHeight = 140
          object Memo1: TMemo
            Left = 0
            Top = 0
            Width = 436
            Height = 471
            Align = alClient
            TabOrder = 0
          end
        end
      end
      object dxDockPanel1: TdxDockPanel
        Width = 180
        Caption = 'Explorer'
        DockingType = 1
        OriginalWidth = 180
        OriginalHeight = 140
      end
    end
    object dxDockPanel3: TdxDockPanel
      Width = 180
      Caption = 'Properties'
      DockingType = 3
      OriginalWidth = 180
      OriginalHeight = 140
    end
  end
```

The outermost level holds the edge panel docked **last** (`dxDockPanel3`, right); the client panel is the
innermost one. Loads as Explorer 180 px | Document | Properties 180 px, and later `DockTo` calls work. Do not
add `DockTo` calls for these panels in `FormCreate` — the `.dfm` already holds the docked state.

IDE-style form with side and tab containers (verified): [design-time-dfm-containers.md](design-time-dfm-containers.md).

### Docking DFM Rules

1. **`DockingType` is an integer, not an enum**: `0` client, `1` left, `2` top, `3` right, `4` bottom,
   `5` none (the `TdxDockSite` itself). Every docked control needs it — without it nothing docks (no error).
   Never write `DockType` (read-only in code; the `.dfm` name is legacy with shifted values) or `dtLeft`.
2. **Two children per docking level**: a `TdxDockSite`/`TdxLayoutDockSite` with docked content holds exactly
   one `TdxLayoutDockSite` with `DockingType = 0` (the remaining area) and one panel/container with an edge
   `DockingType`. Each further edge docking wraps the previous pair in a new layout site, so N edge-docked
   panels = N nested layout sites. Child block order does not matter. A **client-docked** panel (`dtClient`,
   the center/document area) is the one case where both children have `DockingType = 0`: an *empty*
   `TdxLayoutDockSite` plus the panel ([Left, Center, Right](#left-center-right-verified)).
3. **Position comes from nesting + `DockingType`, never `Align`**: only `TdxDockSite` publishes `Align`
   (and `AutoSize`). Docked size = `Width` (left/right) or `Height` (top/bottom); `OriginalWidth`/
   `OriginalHeight` (size when floated/re-docked) and the IDE's `Left`/`Top`, `AllowFloating = True`,
   `AutoHide = False`, `CustomCaptionButtons.Buttons = <>`, `TabsProperties.CustomButtons.Buttons = <>` may be
   omitted.
4. **Ordinary controls go inside a `TdxDockPanel` block** — never directly in a dock/layout site or container.
   A `TdxDockPanel` block directly under the form is also invalid; float a panel in code (`MakeFloating`).
5. **Tabs**: a `TdxTabContainerDockSite` takes the edge `DockingType` and `ActiveChildIndex = 0`; its panels
   use `DockingType = 0`. Panels of a `TdxVertContainerDockSite` use `DockingType = 2` (stacked, sized by
   `Height`) — see [IDE-Style Form with Containers](design-time-dfm-containers.md#ide-style-form-with-containers-verified). Tab look:
   `TabsProperties.*` lines on the container ([containers.md](containers.md#tab-container-tabs-tabsproperties)).
6. **Auto hide**: on the panel/container write `AutoHide = True` plus `AutoHidePosition = <n>`
   (`0` left, `1` top, `2` right, `3` bottom) and keep it in the tree with its `DockingType`. For a group,
   set it on the container only.
7. **Sets vs. collections**: `CaptionButtons` and `AllowDock`/`AllowDockClients` are sets —
   `CaptionButtons = []`, `CaptionButtons = [cbClose]`, `AllowDockClients = [dtLeft, dtRight]`. Only collections
   (`CustomCaptionButtons.Buttons`, `TabsProperties.CustomButtons.Buttons`) use `<>`. Write a set only when it
   differs from the default (all buttons / all dock types).
8. **Own color/font**: a panel's `Color`/`Font.*` lines need `ManagerColor = False`/`ManagerFont = False` in the
   same block, or the manager overwrites them at load (no error). A visible `Color` also needs the manager's
   `LookAndFeel.NativeStyle = False` ([appearance-and-behavior.md](appearance-and-behavior.md#one-panel-with-its-own-color-and-font-in-a-dfm-verified)).
9. **Names and fields**: the IDE names generated sites `dxLayoutDockSiteN`, `dxTabContainerDockSiteN`,
   `dxVertContainerDockSiteN`/`dxHorizContainerDockSiteN` and declares a field for each — do the same
   (these classes are registered, so a missing field does not fail, but the form class drifts from the IDE).

### Docking Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading dxDockPanel1.Align: Property Align does not exist.` | `Align` on a panel/layout site/container | Remove; place it via nesting + `DockingType` |
| `Error reading dxDockPanel1.DockType: Invalid property value.` | `DockType = dtLeft` | `DockingType = 1` |
| `Error reading dxDockPanel1.DockingType: Invalid property value.` | Enum identifier (`DockingType = dtLeft`) | Integer value (rule 1) |
| `Error reading dxDockPanel1.CaptionButtons: Invalid property value.` | Collection syntax for a set (`CaptionButtons = <>`) | `CaptionButtons = []` (rule 7) |
| `You can only insert a TdxCustomDockControl into TdxCustomDockSite (TMemo is being inserted).` | Ordinary control nested directly in a dock/layout site | Move its block inside a `TdxDockPanel` |
| `The Parent of the TdxDockPanel must be TdxCustomDockControl.` | `TdxDockPanel` block directly under the form | Nest it in a `TdxDockSite` (rule 2) |
| Form loads, all panels stacked at top-left, undocked | `DockingType` lines missing | Add `DockingType` to every site/panel/container |
| Form loads and looks right, but the first `DockTo`/drag-dock raises `EAssertionFailed: Internal error while creating a TdxCustomDockControl object layout.` | Panels placed directly in the dock site (one or three children), no `DockingType = 0` layout site | Rebuild the two-children tree (rule 2) |
| Panels listed flat in the site and docked by `DockTo` in `FormCreate`: one panel stays at its `.dfm` position over another (often the center panel over the right one) | Mixed setup: a later `dtClient` into a non-empty site is ignored, and a flat site has no valid tree | Write the full tree (above) and remove the `DockTo` calls, or create the panels in code |
