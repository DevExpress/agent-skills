# Design Time: Writing the `.dfm` — DevExpress ExpressBars (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressBars in a `.dfm`

Bars, bar items, and Ribbon tabs are named components owned by the form and nested as `object` blocks inside
the manager/Ribbon; toolbars and Ribbon groups reach them only by name strings. The full ExpressBars
rules (items owned by the form, `ItemLinks` by name, string twins like `ItemName`/`ToolbarName`,
Ribbon tabs/groups, status bar panels, checklist) are in
[generating-components-in-dfm.md](generating-components-in-dfm.md).

### Minimal Form (verified)

The design-time equivalent of the Quick Start: a manager, one top-docked toolbar, one button with `OnClick`.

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
  object dxBarManager1: TdxBarManager
    Left = 24
    Top = 40
    PopupMenuLinks = <>
    object dxBarManager1Bar1: TdxBar
      Caption = 'Standard'
      DockingStyle = dsTop
      Visible = True
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnOpen'
          UserDefine = [udPaintStyle]
          UserPaintStyle = psCaption
        end>
    end
    object btnOpen: TdxBarButton
      Caption = '&Open'
      Category = 0
      OnClick = btnOpenClick
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, cxClasses, dxBar;

type
  TForm1 = class(TForm)
    dxBarManager1: TdxBarManager;
    dxBarManager1Bar1: TdxBar;
    btnOpen: TdxBarButton;
    procedure btnOpenClick(Sender: TObject);
  end;

procedure TForm1.btnOpenClick(Sender: TObject);
begin
  Caption := 'Open clicked';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include "cxClasses.hpp"
#include "dxBar.hpp"
class TForm1 : public TForm
{
__published:
  TdxBarManager *dxBarManager1;
  TdxBar *dxBarManager1Bar1;
  TdxBarButton *btnOpen;
  void __fastcall btnOpenClick(TObject *Sender);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma link "cxClasses"
#pragma link "dxBar"
#pragma resource "*.dfm"
__fastcall TForm1::TForm1(TComponent *Owner) : TForm(Owner) {}
void __fastcall TForm1::btnOpenClick(TObject *Sender)
{
  Caption = "Open clicked";
}
```

***
