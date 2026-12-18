# Design Time: Writing the `.dfm` — DevExpress ExpressLayoutControl (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressLayoutControl in a `.dfm`

A `TdxLayoutControl` block holds two kinds of children, **flat and in this order**: first the hosted controls
(`TcxDateEdit`, `TcxButton`, …), then the layout elements — the root group, other groups, items, and
auxiliary items. Elements are not nested in each other: each one names its group with `Parent = <group>` and
its position with `Index = N`; a `TdxLayoutItem` names its control with `Control = <control>`.

### Minimal Form (verified)

The [Quick Start](../SKILL.md#quick-start--build-a-captioned-layout-in-code) layout built at design time:
an auto-sized form with an "Order" group, a date editor item, a separator, and a 20 px empty space.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  AutoSize = True
  Caption = 'Order'
  ClientHeight = 120
  ClientWidth = 320
  OnCreate = FormCreate
  TextHeight = 15
  object dxLayoutControl1: TdxLayoutControl
    Left = 0
    Top = 0
    Width = 320
    Height = 120
    TabOrder = 0
    AutoSize = True
    object edPurchaseDate: TcxDateEdit
      Left = 120
      Top = 38
      TabOrder = 0
      Width = 160
    end
    object dxLayoutControl1Group_Root: TdxLayoutGroup
      AlignHorz = ahLeft
      AlignVert = avTop
      Hidden = True
      ShowBorder = False
      Index = -1
    end
    object lgOrder: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'Order'
      Index = 0
    end
    object liPurchaseDate: TdxLayoutItem
      Parent = lgOrder
      CaptionOptions.Text = 'Purchase Date:'
      Control = edPurchaseDate
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 160
      ControlOptions.ShowBorder = False
      Index = 0
    end
    object dxLayoutSeparatorItem1: TdxLayoutSeparatorItem
      Parent = lgOrder
      CaptionOptions.Text = 'Separator'
      Index = 1
    end
    object dxLayoutEmptySpaceItem1: TdxLayoutEmptySpaceItem
      Parent = lgOrder
      SizeOptions.Height = 20
      SizeOptions.Width = 10
      CaptionOptions.Text = 'Empty Space Item'
      Index = 2
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.Classes, System.DateUtils, Vcl.Controls, Vcl.Forms,
  dxLayoutContainer, dxLayoutControl, dxLayoutcxEditAdapters, cxCalendar;

type
  TForm1 = class(TForm)
    dxLayoutControl1: TdxLayoutControl;
    edPurchaseDate: TcxDateEdit;
    dxLayoutControl1Group_Root: TdxLayoutGroup;
    lgOrder: TdxLayoutGroup;
    liPurchaseDate: TdxLayoutItem;
    dxLayoutSeparatorItem1: TdxLayoutSeparatorItem;
    dxLayoutEmptySpaceItem1: TdxLayoutEmptySpaceItem;
    procedure FormCreate(Sender: TObject);
  end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  edPurchaseDate.Date := Today;  // Run-time value: stays in code
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include "dxLayoutContainer.hpp"
#include "dxLayoutControl.hpp"
#include "dxLayoutcxEditAdapters.hpp"
#include "cxCalendar.hpp"
#include <System.DateUtils.hpp>

class TForm1 : public TForm
{
__published:
  TdxLayoutControl *dxLayoutControl1;
  TcxDateEdit *edPurchaseDate;
  TdxLayoutGroup *dxLayoutControl1Group_Root;
  TdxLayoutGroup *lgOrder;
  TdxLayoutItem *liPurchaseDate;
  TdxLayoutSeparatorItem *dxLayoutSeparatorItem1;
  TdxLayoutEmptySpaceItem *dxLayoutEmptySpaceItem1;
  void __fastcall FormCreate(TObject *Sender);
public:
  __fastcall TForm1(TComponent* Owner);
};

// Unit1.cpp
#pragma link "dxLayoutContainer"
#pragma link "dxLayoutControl"
#pragma link "dxLayoutcxEditAdapters"
#pragma link "cxCalendar"
#pragma resource "*.dfm"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  edPurchaseDate->Date = Today();  // Run-time value: stays in code
}
```

These are the units the form needs to compile. The IDE also adds `cxGraphics`, `cxControls`, `cxEdit`,
`cxTextEdit`, `cxMaskEdit`, `cxDropDownEdit`, and similar units on drop; keep them if they are already there.

***

### Tabbed Group, Captions on Top, Button Row (verified)

Element blocks only (they follow the hosted controls `edUser`, `edServer`, `btnOK`, and the root group block).
Each tab is a group with `Parent = <tabbed group>`. A `TdxLayoutCheckBoxItem` needs no hosted control.
Fields: `TdxLayoutGroup` / `TdxLayoutItem` / `TdxLayoutCheckBoxItem` (all `dxLayoutContainer`).

```dfm
    object lgCredentials: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'Credentials'
      Index = 0
    end
    object liUser: TdxLayoutItem
      Parent = lgCredentials
      CaptionOptions.Text = 'User name'
      CaptionOptions.Layout = clTop
      Control = edUser
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 200
      ControlOptions.ShowBorder = False
      Index = 0
    end
    object lgOptions: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      AlignHorz = ahClient
      CaptionOptions.Text = 'Options'
      LayoutDirection = ldTabbed
      ItemIndex = 1
      Index = 1
    end
    object lgGeneral: TdxLayoutGroup
      Parent = lgOptions
      CaptionOptions.Text = 'General'
      Index = 0
    end
    object liRemember: TdxLayoutCheckBoxItem
      Parent = lgGeneral
      CaptionOptions.Text = 'Remember me'
      State = cbsChecked
      Index = 0
    end
    object lgAdvanced: TdxLayoutGroup
      Parent = lgOptions
      CaptionOptions.Text = 'Advanced'
      Index = 1
    end
    object liServer: TdxLayoutItem
      Parent = lgAdvanced
      CaptionOptions.Text = 'Server:'
      Control = edServer
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 200
      ControlOptions.ShowBorder = False
      Index = 0
    end
    object lgButtons: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      AlignHorz = ahRight
      LayoutDirection = ldHorizontal
      ShowBorder = False
      Index = 2
    end
    object liOK: TdxLayoutItem
      Parent = lgButtons
      CaptionOptions.Visible = False
      Control = btnOK
      ControlOptions.OriginalHeight = 25
      ControlOptions.OriginalWidth = 75
      ControlOptions.ShowBorder = False
      Index = 0
    end
```

To read `liRemember.State` in code, add `cxLookAndFeelPainters` (`cbsChecked`) to `uses` / `#include`.

### Look & Feel, Caption Images, Splitters, Available Item (verified)

Control-level options, a shared `TdxLayoutCxLookAndFeel`, a locked header, a row of two columns split by a
collapsible splitter, and an optional item that starts in Available Items. The root group of an `alClient` control
adds `AllowQuickCustomize = True`, `AlignHorz = ahClient`, `AlignVert = avClient`. The action buttons of
`lgCustomer` and a BBCode label in `lgHeader`: [groups.md](groups.md#group-action-buttons).

```dfm
  object dxLayoutControl1: TdxLayoutControl
    Left = 0
    Top = 0
    Width = 600
    Height = 400
    Align = alClient
    TabOrder = 0
    LayoutLookAndFeel = dxLayoutCxLookAndFeel1
    OptionsImage.Images = cxImageList1
    OptionsItem.AllowFloatingGroups = True
    OptionsItem.SizableHorz = True
    OptionsItem.SizableVert = True
    object edFirstName: TcxTextEdit
      Left = 90
      Top = 60
      TabOrder = 0
      Width = 121
    end
    object edCity: TcxTextEdit
      Left = 330
      Top = 60
      TabOrder = 1
      Width = 121
    end
    object edNotes: TcxTextEdit
      Left = 90
      Top = 100
      TabOrder = 2
      Visible = False
      Width = 121
    end
    object dxLayoutControl1Group_Root: TdxLayoutGroup
      AlignHorz = ahClient
      AlignVert = avClient
      Hidden = True
      ShowBorder = False
      AllowQuickCustomize = True
      Index = -1
    end
    object lgHeader: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'Header'
      CaptionOptions.Visible = False
      AllowRemove = False
      Locked = True
      Index = 0
    end
    object lgCustomer: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'Customer'
      Index = 1
    end
    object lgRow: TdxLayoutGroup
      Parent = lgCustomer
      LayoutDirection = ldHorizontal
      ShowBorder = False
      Index = 0
    end
    object lgLeft: TdxLayoutGroup
      Parent = lgRow
      AlignHorz = ahClient
      ShowBorder = False
      Index = 0
    end
    object liFirstName: TdxLayoutItem
      Parent = lgLeft
      CaptionOptions.ImageIndex = 0
      CaptionOptions.Text = 'First Name:'
      Control = edFirstName
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 121
      ControlOptions.ShowBorder = False
      Index = 0
    end
    object dxLayoutSplitterItem1: TdxLayoutSplitterItem
      Parent = lgRow
      SizeOptions.AssignedValues = [sovSizableHorz, sovSizableVert]
      SizeOptions.SizableHorz = False
      SizeOptions.SizableVert = False
      CaptionOptions.Text = 'Splitter'
      AllowCloseOnClick = True
      Index = 1
    end
    object lgRight: TdxLayoutGroup
      Parent = lgRow
      AlignHorz = ahClient
      ShowBorder = False
      Index = 2
    end
    object liCity: TdxLayoutItem
      Parent = lgRight
      CaptionOptions.Text = 'City:'
      Control = edCity
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 121
      ControlOptions.ShowBorder = False
      Index = 0
    end
    object liNotes: TdxLayoutItem
      CaptionOptions.Text = 'Notes:'
      Control = edNotes
      ControlOptions.OriginalHeight = 23
      ControlOptions.OriginalWidth = 121
      ControlOptions.ShowBorder = False
      Index = -1
    end
  end
  object cxImageList1: TcxImageList
    SourceDPI = 96
    FormatVersion = 1
  end
  object dxLayoutLookAndFeelList1: TdxLayoutLookAndFeelList
    Left = 40
    Top = 40
    object dxLayoutCxLookAndFeel1: TdxLayoutCxLookAndFeel
    end
  end
```

- `liNotes` has no `Parent` and `Index = -1` **on purpose**: it starts in the Customization Form's Available
  Items (its control `edNotes` is written with `Visible = False`). See
  [runtime-customization.md](runtime-customization.md#hide-and-show-elements-in-code-available-items).
- `SizeOptions.AssignedValues = [sovSizableHorz, sovSizableVert]` is how the IDE writes a per-element
  `SizableHorz`/`SizableVert` override; keep both lines together.
- `TdxLayoutCxLookAndFeel` (and the other look & feel classes) live **inside** the `TdxLayoutLookAndFeelList`
  block, which sits directly under the form. Unit `dxLayoutLookAndFeels`; fields for both components.
- `CaptionOptions.ImageIndex` indexes `OptionsImage.Images`. Image data in a `TcxImageList` block is binary:
  write the empty block above and add images in code, or keep the block the IDE wrote. Units `cxGraphics`
  (declares `TcxImageList`) and `cxImageList`.
- `HighlightRoot = False`, which IDE-written forms often contain, affects only the Form Designer.

Fields for this form: `TdxLayoutGroup`, `TdxLayoutItem`, `TdxLayoutSplitterItem`, `TdxLayoutLabeledItem`
(`dxLayoutContainer`), `TdxLayoutLookAndFeelList`, `TdxLayoutCxLookAndFeel` (`dxLayoutLookAndFeels`),
`TcxImageList` (`cxGraphics`, add `cxImageList` with it).

### ExpressLayoutControl DFM Rules

1. **Root group first.** The first `TdxLayoutGroup` block inside the control becomes the root, whatever its
   name: write `<Control>Group_Root` (`Hidden = True`, `ShowBorder = False`, `Index = -1`, no `Parent`)
   before every other group. Otherwise another group silently becomes the root, or the form crashes.
2. **Every other element needs `Parent = <group>`** (the root or a nested group) and `Index` (0-based
   position in that group). Without `Parent`, an element loads into Available Items: it and its control are
   hidden, with no error. Write that (with `Index = -1`) only for an element meant to start in Available Items.
3. `Parent` must name a **group**, never the `TdxLayoutControl` — that compiles and crashes at load.
4. Groups and items are child blocks of the `TdxLayoutControl` block, never under the form: a group block
   outside the control crashes the form load (verified).
   Hosted controls are child blocks of the `TdxLayoutControl` block, but only an item's
   `Control = <name>` places them in the layout; a control without an item floats at its `Left`/`Top`.
   Keep `ControlOptions.OriginalHeight`/`OriginalWidth` (the control's design size) as the IDE writes them.
5. Sizes go in `SizeOptions.Width`/`.Height`: the code shortcuts `Width`/`Height` are public, not
   published. Captions go in `CaptionOptions.Text` (`Caption` is deprecated and not stored). Group properties
   (`LayoutDirection`, `ItemIndex`, `Hidden`) belong in group blocks only.
6. Hosting `cx` editors: keep `dxLayoutcxEditAdapters` in `uses` (the IDE adds it) so the editors follow
   the layout's look and feel; for standard VCL combo boxes, panels, and buttons, `dxLayoutControlAdapters`. Layout elements need no `RegisterClass`, but declare a field for each so code
   can reach them.
7. For an auto-sized form, set `AutoSize = True` on both the form and the control, leave `Align` unset, and give
   the root group `AlignHorz = ahLeft` / `AlignVert = avTop` — a root left at `ahClient`/`avClient` (as written for
   an `alClient` control) keeps the control at its `.dfm` size (verified). `ClientWidth`/`ClientHeight` and the
   control's `Width`/`Height` are then only starting values.

### ExpressLayoutControl Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading dxLayoutEmptySpaceItem1.Height: Property Height does not exist` | Code shortcut `Height`/`Width` written on an element | `SizeOptions.Height = 20` |
| `Error reading liPrice.LayoutDirection: Property LayoutDirection does not exist` | Group property written on a `TdxLayoutItem` | Move it to a `TdxLayoutGroup` block |
| `Error reading dxLayoutControl1.UseGlobalSkin: Property UseGlobalSkin does not exist` | Public-only property in the `.dfm` | Set it in `FormCreate` |
| `Access violation at address … Read of address 00000090` | A group block written before the root group block | Move `<Control>Group_Root` above every other group |
| `Access violation at address … Read of address 000000F0` | A group block outside the `TdxLayoutControl` block (for example, directly under the form) | Move it into the control's block, after the root group |
| `System Error. Code: 1400. Invalid window handle.` | `Parent = dxLayoutControl1` (the control, not a group) | `Parent = dxLayoutControl1Group_Root` or another group |
| No error; the item and its control are missing | No `Parent` line: the item is in Available Items | Add `Parent = <group>` and `Index` |
| No error; a group's caption and border are gone | Root group block missing: the first group became the root | Add the root group block first |
| No error; the control floats over the layout and the caption row is empty | Item has no `Control = <name>` | Add `Control = <name>` to the item |
