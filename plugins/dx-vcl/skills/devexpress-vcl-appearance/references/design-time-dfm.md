# Design Time: Writing the `.dfm` — DevExpress Skins & Look and Feel (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## Skins and Look & Feel in a `.dfm`

Design-time skin settings live in one of two places. The fixed application-wide skin belongs in
**DevExpress Project Settings**: `<Project>.dxsettings` and the `<Project>.dxSettings.pas`/`.cpp` unit generated
from it — nothing goes into any `.dfm` ([project-settings-files.md](project-settings-files.md)). A
**`TdxSkinController`** (for a skin switched at runtime, or a DLL/BPL/console project) stores its property values
as an `object … end` block in the main form's `.dfm`. A per-control override is a `LookAndFeel.*` line in the control's own block.

### Minimal Form (verified)

The design-time equivalent of the Quick Start, plus one button with its own skin:

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 300
  ClientWidth = 500
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object cxButton1: TcxButton
    Left = 16
    Top = 16
    Width = 120
    Height = 30
    Caption = 'Dark button'
    TabOrder = 0
    LookAndFeel.SkinName = 'Office2019Black'
  end
  object dxSkinController1: TdxSkinController
    NativeStyle = False
    SkinName = 'WXICompact'
    SkinPaletteName = 'Sharpness'
    Left = 448
    Top = 16
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  dxForms, cxGraphics, cxLookAndFeels, cxLookAndFeelPainters, Vcl.Menus, cxButtons, dxSkinsForm,
  dxSkinWXI,              // registers 'WXI'/'WXICompact'; nothing in the .dfm pulls it in
  dxSkinOffice2019Black;  // registers 'Office2019Black' used by cxButton1.LookAndFeel

type
  TForm1 = class(TdxForm)
    dxSkinController1: TdxSkinController;
    cxButton1: TcxButton;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.Menus.hpp>
#include "dxForms.hpp"
#include "cxGraphics.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxButtons.hpp"
#include "dxSkinsForm.hpp"
#include "dxSkinWXI.hpp"
#include "dxSkinOffice2019Black.hpp"

class TForm1 : public TdxForm
{
__published:  // IDE-managed Components
  TdxSkinController *dxSkinController1;
  TcxButton *cxButton1;
public:
  __fastcall TForm1(TComponent* Owner);
};

// Unit1.cpp
#pragma link "dxForms"
#pragma link "cxGraphics"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxButtons"
#pragma link "dxSkinsForm"
#pragma link "dxSkinWXI"
#pragma link "dxSkinOffice2019Black"
#pragma resource "*.dfm"
```

***

### Appearance DFM Rules

1. **Every skin named in the `.dfm` needs its `dxSkin<Name>` unit.** This applies to the controller's
   `SkinName` and to each `LookAndFeel.SkinName`. A missing unit raises no error: the form loads and the
   skin is replaced by the flat non-skin painter.
2. **Write `NativeStyle = False` in the controller block.** In a standard installation the default is
   `True`, so the IDE stores `False` explicitly. Without that line every control draws with the native
   Windows look. This includes controls that set their own `LookAndFeel.SkinName`. `UseSkins` defaults
   to `True`, so the IDE never writes it. Leaving out `SkinPaletteName` selects `'Default'`.
3. **Use final values only.** The controller batches its own loading, so do not add
   `BeginUpdate`/`EndUpdate`. Property order inside the block does not matter.
4. **Use `TdxSkinController`, not `TcxLookAndFeelController`.** The latter is deprecated and some demos
   still contain it. It publishes only `Kind`, `NativeStyle`, `ScrollbarMode`, `ScrollMode`, `SkinName`,
   `RenderMode`, and `TouchMode`, so it has no `SkinPaletteName`, `UseSkins`, `FormCorners`, or events.
   Demo blocks that contain `Kind = lfOffice11` or `SkinName = 'UserSkin'` load a custom skin in code.
   Do not copy those lines.
5. **A per-control `LookAndFeel` has no palette.** Its published sub-properties are `SkinName`,
   `NativeStyle`, `Kind`, `RenderMode`, `ScrollbarMode`, and `ScrollMode`. The palette always comes from
   the controller. On editors, use the `Style.LookAndFeel.*` lines of each state style.
6. **Never write `UseGlobalSkin` in a `.dfm`.** No class publishes it: not the controller,
   `TdxLayoutControl`, or `TdxRibbon`. Set it in code.
7. **Project Settings override the controller.** If the project has `<Project>.dxSettings.pas`/`.cpp`,
   the controller's skin properties in the `.dfm` are ignored while the form loads. Assign the skin in
   code after the form loads instead.
8. **`TdxForm` does not change the `.dfm`.** The header is still `object Form1: TForm1`. The ancestor
   appears only in the source: `class(TdxForm)` plus `dxForms` in `uses`. A `TForm` descendant loads and
   is skinned the same way.

### Appearance Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading cxButton1.LookAndFeel.SkinPaletteName: Property SkinPaletteName does not exist` | Palette set per control | Remove the line; set `SkinPaletteName` on the controller |
| `Error reading dxSkinController1.UseGlobalSkin: Property UseGlobalSkin does not exist` (same for `dxLayoutControl1.UseGlobalSkin`) | `UseGlobalSkin` is code-only | Remove the line; assign it in `FormCreate` if needed |
| `Error reading dxSkinController1.SkinPaletteName: Property SkinPaletteName does not exist` | The block's class is `TcxLookAndFeelController` | Change the block and the field to `TdxSkinController` |
| No error; controls look flat and unskinned; the controller reads `SkinPaletteName = 'Default'` | Skin unit (`dxSkinWXI`) missing from `uses` | Add `dxSkin<Name>` (C++: `#include` + `#pragma link`) |
| No error; one control looks flat instead of using its own skin or the global one | That control's `LookAndFeel.SkinName` unit is missing | Add that skin's unit |
| No error; native Windows look everywhere | `NativeStyle = False` line missing from the controller | Add `NativeStyle = False` |
| No error; skin is applied but the palette is the default one | Unknown `SkinPaletteName` (such as `'Sharp'`); it falls back to `'Default'` | Use an exact name from the skin catalog or `PopulateSkinColorPalettes` |
| No error; the `.dfm` skin is ignored | The project has DevExpress Project Settings (`.dxSettings`) | Fixed skin: change it in the Project Settings files ([project-settings-files.md](project-settings-files.md)); runtime switching: assign it in code after the form loads |
