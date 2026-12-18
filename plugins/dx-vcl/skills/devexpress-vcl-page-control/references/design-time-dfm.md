# Design Time: Writing the `.dfm` — DevExpress ExpressPageControl (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressPageControl in a `.dfm`

A `TcxPageControl` is one `object` block on the form; each page is a `TcxTabSheet` block **nested inside**
it, and the controls of a page are nested inside that sheet's
block. Block order is page order. Tab settings are written under `Properties.` (`Properties.ActivePage`,
`Properties.Style`, …). A `TcxTabControl` has no pages: its tabs are `Properties.Tabs.Strings`, and the
shared controls are nested directly in its block.

### Minimal Form (verified)

The Quick Start (three pages, the first one active) as a design-time form, with a label on the first page.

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
  object cxPageControl1: TcxPageControl
    Left = 0
    Top = 0
    Width = 500
    Height = 300
    Align = alClient
    TabOrder = 0
    Properties.ActivePage = cxTabSheet1
    Properties.CustomButtons.Buttons = <>
    ClientRectBottom = 296
    ClientRectLeft = 4
    ClientRectRight = 496
    ClientRectTop = 26
    object cxTabSheet1: TcxTabSheet
      Caption = 'First Page'
      object Label1: TLabel
        Left = 16
        Top = 16
        Width = 85
        Height = 15
        Caption = 'On the first page'
      end
    end
    object cxTabSheet2: TcxTabSheet
      Caption = 'Second Page'
    end
    object cxTabSheet3: TcxTabSheet
      Caption = 'Third Page'
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  cxPC; // the IDE also adds cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters,
        // dxBarBuiltInMenu - keep them if present; only cxPC is required

type
  TForm1 = class(TForm)
    cxPageControl1: TcxPageControl;
    cxTabSheet1: TcxTabSheet;
    Label1: TLabel;
    cxTabSheet2: TcxTabSheet;
    cxTabSheet3: TcxTabSheet;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.StdCtrls.hpp>
#include <Vcl.Forms.hpp>
#include "cxPC.hpp"

class TForm1 : public TForm
{
__published:  // IDE-managed Components
  TcxPageControl *cxPageControl1;
  TcxTabSheet *cxTabSheet1;
  TLabel *Label1;
  TcxTabSheet *cxTabSheet2;
  TcxTabSheet *cxTabSheet3;
public:
  __fastcall TForm1(TComponent* Owner);
};

// Unit1.cpp
#pragma package(smart_init)
#pragma link "cxPC"
#pragma resource "*.dfm"
```

***

### Tab Control, Close Buttons, Events (verified)

Verified to load. Put the blocks inside the form block above and declare the fields: `pcDocs: TcxPageControl`,
`tsHome`/`tsDoc1`: `TcxTabSheet`, `tcFilter: TcxTabControl`. A sheet also accepts `TabVisible = False`.

```dfm
  object pcDocs: TcxPageControl
    Left = 0
    Top = 0
    Width = 360
    Height = 300
    Align = alLeft
    TabOrder = 0
    Properties.ActivePage = tsDoc1
    Properties.CloseButtonMode = cbmEveryTab
    Properties.Style = 9
    Properties.TabPosition = tpBottom
    OnCanCloseEx = pcDocsCanCloseEx
    OnChange = pcDocsChange
    OnPageChanging = pcDocsPageChanging
    object tsHome: TcxTabSheet
      Caption = 'Home'
      AllowCloseButton = False
    end
    object tsDoc1: TcxTabSheet
      Caption = 'Doc1'
    end
  end
  object tcFilter: TcxTabControl
    Left = 360
    Top = 0
    Width = 140
    Height = 300
    Align = alClient
    TabOrder = 1
    Properties.CloseButtonMode = cbmActiveTab
    Properties.MultiLine = True
    Properties.TabIndex = 0
    Properties.Tabs.Strings = (
      'All'
      'Open'
      'Closed')
    OnCanCloseEx = tcFilterCanCloseEx
    OnChange = tcFilterChange
  end
```

Handlers: `procedure pcDocsCanCloseEx(Sender: TObject; ATabIndex: Integer; var ACanClose: Boolean);`,
`procedure pcDocsChange(Sender: TObject);`, `procedure pcDocsPageChanging(Sender: TObject; NewPage:
TcxTabSheet; var AllowChange: Boolean);` (C++: `void __fastcall pcDocsCanCloseEx(TObject *Sender, int
ATabIndex, bool &ACanClose);` etc. in `__published:`). A `TcxTabControl` also publishes `OnChanging`.

### ExpressPageControl DFM Rules

1. Nest every `TcxTabSheet` block **directly** inside its `TcxPageControl` block. A sheet anywhere else
   (under the form, a panel, another sheet, or a `TcxTabControl`) aborts form loading.
2. Never write `PageControl = …` on a sheet: `PageControl` is public, and nesting is what assigns it.
3. Always write `Properties.ActivePage = <sheet name>`. If you leave it out or name a sheet that does not
   exist, the form loads, but no page is active: no tab is selected and the client area stays empty.
4. `ActivePageIndex`, `Properties.TabIndex` (page control), and `TcxTabSheet.TabIndex` are public only.
   Select the page with `Properties.ActivePage` instead. Set the page order by block order; the IDE never
   writes `PageIndex`.
5. Put a page's controls inside the sheet block, with `Left`/`Top` relative to the sheet. A control nested
   directly in the page control loads, but it belongs to no page and doesn't switch with the tabs.
6. For a `TcxTabControl`, write `Properties.Tabs.Strings = ( … )` and also `Properties.TabIndex = 0`.
   Without `TabIndex` it stays `-1`, so no tab is selected. `Properties.Tabs` does not exist on a
   `TcxPageControl`: add sheets instead.
7. `Properties.Style` is an integer (`TcxPCStyleID`): write `Properties.Style = 9`, not the constant name
   `cxPCSlantedStyle`. See painting-styles.md for the numbers.
8. The IDE writes `Properties.CustomButtons.Buttons = <>`, `ClientRect*` (a cached client area), and
   `ImageIndex = n` on each new sheet. All three can be omitted. `ImageIndex` matters only with
   `Properties.Images`. Root aliases such as `ActivePage` and `TabPosition` load, but the IDE writes
   `Properties.*`.

### ExpressPageControl Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Exception EAbort … Operation aborted.` | A `TcxTabSheet` block is not a direct child of a `TcxPageControl` block | Move the sheet block into the page control block |
| `Error reading cxTabSheet2.PageControl: Property PageControl does not exist.` | Code-only property written on a sheet | Delete the line; nesting assigns the page control |
| `Error reading cxPageControl1.ActivePageIndex: Property ActivePageIndex does not exist.` | Public-only property | `Properties.ActivePage = cxTabSheet1` |
| `Error reading cxPageControl1.Properties.TabIndex: Property TabIndex does not exist.` | `TabIndex` is published only for `TcxTabControl` | `Properties.ActivePage = …` |
| `Error reading cxTabSheet2.TabIndex: Property TabIndex does not exist.` | Read-only, public sheet property | Delete the line; use block order |
| `Error reading cxPageControl1.Properties.Tabs.Strings: Property Properties.Tabs.Strings does not exist.` | Pages defined as tab strings | One nested `TcxTabSheet` block per page |
| `Error reading cxTabControl1.Properties.Style: Invalid property value.` | Style constant name instead of its number | `Properties.Style = 9` |
| Loads, but no tab is selected and the page area is empty | `Properties.ActivePage` is missing or names a missing sheet; for a `TcxTabControl`, no `Properties.TabIndex` | Write an existing sheet name / `Properties.TabIndex = 0` |
| Loads, but a control shows on no page or on every page | Control block nested in the page control, not in a sheet | Move it into the sheet's block |
