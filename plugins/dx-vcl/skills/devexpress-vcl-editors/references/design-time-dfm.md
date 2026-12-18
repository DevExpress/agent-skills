# Design Time: Writing the `.dfm` — DevExpress ExpressEditors (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressEditors in a `.dfm`

Each editor is one `object` block on the form (or its container); all its settings are dotted
`Properties.*` / `Style.*` lines in that block — `Properties` and `Style` never get blocks of their own.
Image lists, `TcxEditStyleController`, and `TcxEditRepository` sit at the form root; repository items
are nested inside the repository block.

### Minimal Form (verified)

The Quick Start image combo box as a design-time form, plus an editor bound to a repository item, a
`TcxComboBox`, and a shared style controller.

```dfm
object Form1: TForm1
  Caption = 'Form1'
  ClientHeight = 200
  ClientWidth = 420
  Color = clBtnFace
  Font.Height = -12
  Font.Name = 'Segoe UI'
  TextHeight = 15
  object cxImageComboBox1: TcxImageComboBox
    Left = 16
    Top = 16
    EditValue = 0
    Properties.Images = cxImageList1
    Properties.Items = <
      item
        Description = 'Dr'
        ImageIndex = 0
        Value = 0
      end
      item
        Description = 'Mr'
        ImageIndex = 1
        Value = 1
      end
      item
        Description = 'Ms'
        ImageIndex = 2
        Value = 2
      end
      item
        Description = 'Mrs'
        ImageIndex = 3
        Value = 3
      end>
    Properties.OnChange = cxImageComboBox1PropertiesChange
    Style.StyleController = cxEditStyleController1
    TabOrder = 0
    Width = 200
  end
  object cxImageComboBox2: TcxImageComboBox
    Left = 16
    Top = 48
    RepositoryItem = cxEditRepository1ImageComboBoxItem1
    EditValue = 1
    Properties.Items = <>
    Style.StyleController = cxEditStyleController1
    TabOrder = 1
    Width = 200
  end
  object cxComboBox1: TcxComboBox
    Left = 16
    Top = 80
    Properties.DropDownListStyle = lsFixedList
    Properties.Items.Strings = (
      'One'
      'Two')
    Style.StyleController = cxEditStyleController1
    TabOrder = 2
    Text = 'One'
    Width = 200
  end
  object cxImageList1: TcxImageList
    SourceDPI = 96
    FormatVersion = 1
    Left = 304
    Top = 16
  end
  object cxEditStyleController1: TcxEditStyleController
    Style.Color = clInfoBk
    Left = 304
    Top = 72
    PixelsPerInch = 96
  end
  object cxEditRepository1: TcxEditRepository
    Left = 304
    Top = 128
    PixelsPerInch = 96
    object cxEditRepository1ImageComboBoxItem1: TcxEditRepositoryImageComboBoxItem
      Properties.Items = <
        item
          Description = 'No'
          Value = 0
        end
        item
          Description = 'Yes'
          Value = 1
        end>
    end
  end
end
```

`cxImageList1` is empty: glyph data is binary — add the 4 glyphs in code, never by hand in the `.dfm`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.Variants, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  System.ImageList, Vcl.ImgList, cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters,
  cxContainer, cxEdit, cxTextEdit, cxMaskEdit, cxDropDownEdit, cxImageComboBox, cxClasses,
  cxEditRepositoryItems;

type
  TForm1 = class(TForm)
    cxImageComboBox1: TcxImageComboBox;
    cxImageComboBox2: TcxImageComboBox;
    cxComboBox1: TcxComboBox;
    cxImageList1: TcxImageList;
    cxEditStyleController1: TcxEditStyleController;
    cxEditRepository1: TcxEditRepository;
    cxEditRepository1ImageComboBoxItem1: TcxEditRepositoryImageComboBoxItem;
    procedure cxImageComboBox1PropertiesChange(Sender: TObject);
  end;

procedure TForm1.cxImageComboBox1PropertiesChange(Sender: TObject);
begin
  Caption := VarToStr(cxImageComboBox1.EditValue);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
// (+ the IDE-written System/Vcl includes)
#include "cxGraphics.hpp"
#include "cxControls.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxContainer.hpp"
#include "cxEdit.hpp"
#include "cxTextEdit.hpp"
#include "cxMaskEdit.hpp"
#include "cxDropDownEdit.hpp"
#include "cxImageComboBox.hpp"
#include "cxClasses.hpp"
#include "cxEditRepositoryItems.hpp"

class TForm1 : public TForm
{
__published:
  TcxImageComboBox *cxImageComboBox1;
  TcxImageComboBox *cxImageComboBox2;
  TcxComboBox *cxComboBox1;
  TcxImageList *cxImageList1;
  TcxEditStyleController *cxEditStyleController1;
  TcxEditRepository *cxEditRepository1;
  TcxEditRepositoryImageComboBoxItem *cxEditRepository1ImageComboBoxItem1;
  void __fastcall cxImageComboBox1PropertiesChange(TObject *Sender);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma package(smart_init)
#pragma link "cxGraphics"
#pragma link "cxControls"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxContainer"
#pragma link "cxEdit"
#pragma link "cxTextEdit"
#pragma link "cxMaskEdit"
#pragma link "cxDropDownEdit"
#pragma link "cxImageComboBox"
#pragma link "cxClasses"
#pragma link "cxEditRepositoryItems"
#pragma resource "*.dfm"

void __fastcall TForm1::cxImageComboBox1PropertiesChange(TObject *Sender)
{
  Caption = VarToStr(cxImageComboBox1->EditValue);
}
```

***

### ExpressEditors DFM Rules

1. Editor settings are dotted lines on the editor block: `Properties.Images = ...`, `Style.Color = ...`.
   An `object Properties: T...Properties` sub-block fails to load.
2. Editor events live on `Properties` (`Properties.OnChange`, `Properties.OnEditValueChanged`,
   `Properties.OnValidate`); the IDE names the handler `<Editor>Properties<Event>`. Editors do not publish
   `OnChange`. `PropertiesClassName` exists only on container items (grid columns), never on an editor.
3. Item lists differ by editor: `TcxImageComboBox` → collection `Properties.Items = < item Description /
   ImageIndex / Value end >`; `TcxComboBox` → strings `Properties.Items.Strings = ( ... )`. Select the
   initial item with `EditValue = <Value>` (image combo; a `Description` there shows an empty editor) or
   `Text = '...'` (combo box). `TcxCheckComboBox`: items `Properties.Items = < item Description = '...' end >`,
   checked items = the `EditValue` bitmask (bit *N* = item *N*), written **after** `Properties.Items` (the IDE
   order) — before the items it loads without an error and nothing is checked. `TcxImageComboBox` is always
   pick-only: it has no `Properties.DropDownListStyle` (that line fails to load).
4. A repository item block goes **inside** its `TcxEditRepository` block, needs its own form field, and its
   unit (`cxEditRepositoryItems` and others — see the in-place editor catalog) in `uses`. IDE name:
   `cxEditRepository1<Kind>Item1`.
5. `RepositoryItem = <item>` must name an item of the editor's kind (`TcxEditRepositoryImageComboBoxItem` for
   `TcxImageComboBox`). While it is assigned, the editor's own `Properties.*` settings are ignored without an
   error (the IDE writes `Properties.Items = <>` there; it is optional) — put shared settings and handlers on
   the item block (`Properties.OnChange = cxEditRepository1ComboBoxItem1PropertiesChange`, `Sender` = the
   editor); a `Properties.On*` handler on the editor itself still fires as well. A misspelled item name also
   loads silently — the editor stays empty.
6. Shared style: `Style.StyleController = cxEditStyleController1` on each editor; the controller's look is
   `Style.*` lines in its own block. `StyleController = ...` directly on the editor does not exist.
7. `TabOrder`/`TabStop` are not published on every control. Editors (`TcxCustomEdit` descendants) have them;
   `TdxImageSlider` does not. Write `TabOrder` only where this skill's samples or the MCP show it for that class;
   never copy it from a neighboring editor block.
8. An editor's font is `Style.Font.*` (with `ParentFont = False`), followed by `Style.IsFontAssigned = True` — the
   IDE always writes that line after the font lines; write it too. Under a skin, text color is `Style.TextColor`
   (the skin replaces `Style.Font.Color`). Examples: [labels.md](labels.md#tcxlabel-in-the-dfm-font-color-alignment).

### ExpressEditors Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading cxImageComboBox1.OnChange: Property OnChange does not exist` | Event on the editor | `Properties.OnChange = ...` |
| `Class TcxImageComboBoxProperties not found` | `object Properties: ...` sub-block | Dotted `Properties.*` lines |
| `Error reading cxImageComboBox1.PropertiesClassName: Property PropertiesClassName does not exist` | Grid-column property on an editor | Remove it |
| `Error reading cxImageComboBox1.StyleController: Property StyleController does not exist` | No `Style.` prefix | `Style.StyleController = ...` |
| `Error reading cxImageComboBox1.Properties.Items: Error reading TcxImageComboBoxItem.Text: Property Text does not exist` | Wrong item property | `Description`, `Value`, `ImageIndex` |
| `Error reading cxComboBox1.Properties.Items: List index out of bounds (…).  TStringList is empty.` | `< item … >` on `TcxComboBox` | `Properties.Items.Strings = ( … )` |
| `EcxEditError`: `The repository item is not acceptable.` | Item of another editor kind | The editor's item class from [in-place-editor-catalog.md](in-place-editor-catalog.md) |
| `Error reading dxImageSlider1.TabOrder: Property TabOrder does not exist` | `TabOrder` copied onto a control that does not publish it (`TdxImageSlider`, `TdxActivityIndicator`) | Remove the line |
| `Error reading cxCheckListBox1.Items: Error reading TcxCheckListBoxItem.Checked: Property Checked does not exist` | `Checked` is public only on check list box items | `State = cbsChecked` |
| `Access violation at address … Read of address 00010004.` | Repository item block at the form root | Nest it in the `TcxEditRepository` block |
| Editor loads empty, no error | `EditValue` = a `Description`; `RepositoryItem` = unknown name | `EditValue = <Value>`; fix the name |
| Check combo box loads with nothing checked, no error | `EditValue` written before `Properties.Items` | Move `EditValue = <bitmask>` below the items |
| `Error reading cxImageComboBox1.Properties.DropDownListStyle: Property DropDownListStyle does not exist` | Image combo boxes are always pick-only | Remove the line |
| `Error reading cxTextEdit1.Properties.Buttons: Property Buttons does not exist` | Buttons on a `TcxTextEdit` | Change the class to `TcxButtonEdit` (unit `cxButtonEdit`) in the `.dfm` and the form class |
| `Error reading cxTextEdit1.Properties.OnValidate: Invalid property value` | Handler missing, or declared under `private`/`public` | Declare it in the published part of the form class (before `private`; C++ `__published:`) |

## Other Verified `.dfm` Blocks

Other references of this skill contain verified blocks: `TcxButton` [buttons.md](buttons.md), `TcxLabel` [labels.md](labels.md), `TcxGroupBox`/`TdxPanel`/`TcxSplitter` [group-box-panel-splitter.md](group-box-panel-splitter.md), `TcxRichEdit` [rich-edit.md](rich-edit.md), `TcxTrackBar`/`TcxProgressBar` [track-and-progress-bars.md](track-and-progress-bars.md), `TcxImage` [image-editor.md](image-editor.md), `TdxAlertWindowManager` [alert-windows.md](alert-windows.md), `TcxHintStyleController` [callout-and-hints.md](callout-and-hints.md).
