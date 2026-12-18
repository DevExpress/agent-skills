# Ribbon — DevExpress ExpressBars (VCL)

Build a Ribbon: setup (`.dfm` / code), Ribbon Form, tabs, groups, QAT/tab-area toolbars, style/scheme.

`TdxRibbon` renders an Office-style Ribbon on top of a `TdxBarManager`: `Tabs` → `Groups` → each group hosts
one `TdxBar` toolbar (its items are the commands). The dependency is one-way: `Ribbon.BarManager` points at
the manager, while the manager has no reference to the Ribbon and neither creates nor owns it. Toolbars and
items stay in `Manager.Bars`/`Manager.Items`; a group or the QAT only *references* a `TdxBar`, and that bar
only *links* items — so a command shown in a group and in the QAT is one item with two links. The Quick Access Toolbar, Tab Area Toolbar, and Tab Area
Search Toolbar are also just containers for a `TdxBar`. The Ribbon always docks to the form top. Do not mix
a Ribbon with a classic main menu/toolbars on the same form — the Ribbon replaces them.

## When You Need This

- Build a Ribbon (`.dfm` / code) and the required Ribbon Form
- QAT/tab-area toolbars
- Help button
- Style/scheme

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxRibbon`, `TdxRibbonTab`, `TdxRibbonTabGroup`, `TdxRibbonContext` | `dxRibbon` | Ribbon, tab, tab group, contextual-tab context |
| `TdxRibbonForm` | `dxRibbonForm` | **Required** base class of any form that hosts a Ribbon ([Ribbon Form](#ribbon-form--required-for-every-ribbon)) |
| `TdxRibbonStyle` (`rs2007`, `rs2010`, `rs2013`, `rs2016`, `rs2016Tablet`, `rs2019`, `rsOffice365`) | **`dxRibbonSkins`** | Type of `Ribbon.Style` — not in `dxRibbon`; add `dxRibbonSkins` whenever code uses an `rs*` value |
| `TdxBarManager`, `TdxBar`, `TdxBarLargeButton` | `dxBar` | Toolbars/items hosted by groups |

Application Menu/Backstage View (incl. opening it from code): [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md);
contextual tabs, dialog launcher, ScreenTips, KeyTips, in-Ribbon gallery: [ribbon-advanced-ui.md](ribbon-advanced-ui.md);
Classic/Simplified layout, minimize-button menu, QAT options: [ribbon-layout-and-qat.md](ribbon-layout-and-qat.md);
commands of another bar manager (frame/module) in the Ribbon: [merging-bar-managers.md](merging-bar-managers.md).

## Design-Time Setup (the `.dfm`)

0. Make the form a `TdxRibbonForm` first, with `DisableAero := True` in its `FormCreate`
   ([checklist](#ribbon-form--required-for-every-ribbon)).
1. A `TdxBarManager` block with the toolbars (`TdxBar`, `Visible = True`) and items nested in it.
2. A `TdxRibbon` block with `BarManager = <manager name>`, `SupportNonClientDrawing = True`, and an explicit
   `Style` (without that line the Ribbon loads as `rs2007`). No `Align` line: the Ribbon docks at the top itself.
3. Tabs: `TdxRibbonTab` blocks nested in the Ribbon block, each with its `Caption`.
4. Groups: each tab's `Groups` collection, one entry per group with `ToolbarName = '<bar name>'`. The toolbar
   `Caption` becomes the group title.
5. Assign toolbars to `QuickAccessToolbar.Toolbar`, `TabAreaToolbar.Toolbar`, `TabAreaSearchToolbar.Toolbar` as needed.

Exact text: [dfm-worked-examples.md](dfm-worked-examples.md#a-ribbon-with-one-tab-one-group-one-toolbar).

## Core Setup in Code

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbon, dxBar;
var
  RibbonTab: TdxRibbonTab;
begin
  dxRibbon1.BeginUpdate;
  try
    dxRibbon1.BarManager := dxBarManager1;
    RibbonTab := dxRibbon1.Tabs.Add;
    RibbonTab.Caption := 'Home';
    with RibbonTab.Groups.Add do
    begin
      ToolBar := FileBar;      // FileBar: a TdxBar in dxBarManager1.Bars, created in code with Visible = False
      ToolBar.Visible := True; // show only after docking
    end;
    dxRibbon1.QuickAccessToolbar.Toolbar := QuickAccessBar;
    QuickAccessBar.Visible := True;
  finally
    dxRibbon1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbon.hpp"
#include "dxBar.hpp"

dxRibbon1->BeginUpdate();
try {
  dxRibbon1->BarManager = dxBarManager1;
  TdxRibbonTab *RibbonTab = dxRibbon1->Tabs->Add();
  RibbonTab->Caption = "Home";
  TdxRibbonTabGroup *AGroup = RibbonTab->Groups->Add();
  AGroup->ToolBar = FileBar;   // FileBar: a TdxBar in dxBarManager1->Bars, created in code with Visible = false
  AGroup->ToolBar->Visible = true;
  dxRibbon1->QuickAccessToolbar->Toolbar = QuickAccessBar;
  QuickAccessBar->Visible = true;
}
__finally {
  dxRibbon1->EndUpdate();
}
```

***

`RibbonTab.AddToolBar(ABar)` is a shortcut that creates a group hosting `ABar`.

### Same command in a group and in the QAT

Link the existing item into the QAT toolbar; do not create a second button.

# [Delphi](#tab/tabid-delphi)
```delphi
// SaveButton: TdxBarLargeButton already linked in FileBar (Home tab group)
QuickAccessBar.ItemLinks.Add(SaveButton);   // second link, same item, same OnClick
```

# [C++](#tab/tabid-cpp)
```cpp
// SaveButton: TdxBarLargeButton already linked in FileBar (Home tab group)
QuickAccessBar->ItemLinks->Add(SaveButton);  // second link, same item, same OnClick
```

***

## Complete Example: Ribbon built entirely in code (Delphi, from the docs)

The docs sample below runs on a plain `TForm`, hence the `qtpAboveRibbon` workaround. In a real project the
form is a `TdxRibbonForm` ([Ribbon Form](#ribbon-form--required-for-every-ribbon)): drop that line and set
`Ribbon.SupportNonClientDrawing := True` instead.

`SmallImagesList`/`LargeImagesList` are `TcxImageList` (unit `cxGraphics`) with 16x16/32x32 icons; `LogoBitmap` is a loaded `TBitmap`.

```delphi
uses dxRibbon, dxBar, dxBarExtItems, cxGraphics;
// ... inside a TForm1 method:
var
  Ribbon: TdxRibbon;
  RibbonTab: TdxRibbonTab;
  BarManager: TdxBarManager;
  FileBar, QuickAccessBar: TdxBar;
const
  FileBarItems: array[0..5] of string = ('&New', '&Open', '&Save', '&Print...', 'P&rint Preview...', 'E&xit');
  QuickAccessBarItems: array[0..2] of string = ('Save &All', '&Undo', '&Repeat');

  procedure AddItems(ABar: TdxBar; ABarItems: array of string);
  var
    I: Integer;
  begin
    for I := Low(ABarItems) to High(ABarItems) do
      with ABar.ItemLinks.Add do
      begin
        Item := TdxBarLargeButton.Create(Self);
        with Item as TdxBarLargeButton do
        begin
          Caption := ABarItems[I];
          if ABar = FileBar then
          begin
            LargeImageIndex := I;
            ImageIndex := I;
            if (Caption = '&Print...') or (Caption = 'E&xit') then
              BeginGroup := True;   // separator before this link
          end
          else
          begin
            LargeImageIndex := I + High(FileBarItems) + 1;
            ImageIndex := I + High(FileBarItems) + 1;
          end;
        end;
      end;
  end;

begin
  BarManager := TdxBarManager.Create(Self);
  FileBar := BarManager.AddToolBar;
  FileBar.Caption := 'File';
  FileBar.Visible := False;          // code only: hidden until docked (no flicker); a .dfm stores Visible = True
  QuickAccessBar := BarManager.AddToolBar;
  QuickAccessBar.Visible := False;
  BarManager.ImageOptions.Images := SmallImagesList;
  BarManager.ImageOptions.LargeImages := LargeImagesList;
  AddItems(FileBar, FileBarItems);
  AddItems(QuickAccessBar, QuickAccessBarItems);

  Ribbon := TdxRibbon.Create(Self);
  Ribbon.Parent := Self;
  Ribbon.BeginUpdate;
  Ribbon.ColorSchemeName := 'blue';
  RibbonTab := Ribbon.Tabs.Add;
  RibbonTab.Caption := 'Home';
  Ribbon.BarManager := BarManager;
  Ribbon.ApplicationButton.Glyph.Assign(LogoBitmap);   // Glyph is a TdxSmartGlyph
  Ribbon.QuickAccessToolbar.Position := qtpAboveRibbon;  // needed to show the Application Button on a plain TForm
  Ribbon.QuickAccessToolbar.Toolbar := QuickAccessBar;
  QuickAccessBar.Visible := True;
  with RibbonTab.Groups.Add do
  begin
    Toolbar := FileBar;
    Toolbar.Visible := True;
  end;
  Ribbon.EndUpdate;
end;
```

> **C++Builder**: same API — use the C++ Core Setup above; translate `AddItems` with
> `ABar->ItemLinks->Add()`, `Link->Item = new TdxBarLargeButton(this)`. Because the manager and Ribbon are
> created only at runtime, add `#pragma link "dxBar"` and `#pragma link "dxRibbon"`.

## Ribbon Form — required for every Ribbon

**A form that hosts a `TdxRibbon` must derive from `TdxRibbonForm`** (unit `dxRibbonForm`), not `TForm`.
The docs state that the Ribbon control, Ribbon status bar, and Backstage View operate correctly only with
this form; it also provides the title-bar integration (QAT and Application Button in the caption, contextual
tab labels) and skinned form borders. Whenever you **create a form with a Ribbon** or **add a Ribbon to an
existing form**, change the form's base class as part of the same change — without asking and without
waiting for the developer to request it. Keep `TForm` only if the developer explicitly declines; then say
which features are lost (contextual tabs, title-bar QAT, Backstage View behavior). A Ribbon on a `TFrame`
cannot have this; the *host form* of that frame should be the `TdxRibbonForm`.

Conversion checklist (existing `TForm` → Ribbon form):

1. **`.pas` / `.h`**: add `dxRibbonForm` to `uses` / `#include "dxRibbonForm.hpp"`; replace `TForm` with
   `TdxRibbonForm` in the form class declaration.
2. **C++ `.cpp`**: change the constructor's base initializer `: TForm(Owner)` to `: TdxRibbonForm(Owner)`, and
   add `#pragma link "dxRibbonForm"`.
3. **Ribbon**: set `SupportNonClientDrawing := True` (default `False`; published — write
   `SupportNonClientDrawing = True` in the `.dfm`, or set it in code). The Ribbon attaches itself to the form
   (`TdxRibbonForm.RibbonControl`) at run time; no code is needed for that.
4. **Form**: set `DisableAero := True` in the form's `FormCreate` (and `OnCreate = FormCreate` in the `.dfm`).
   `DisableAero` defaults to `False` and is public — code only, never in the `.dfm`. Without it Windows draws
   its own title bar (Aero), and the Ribbon cannot draw the non-client area: the default title bar stays
   visible even with `SupportNonClientDrawing = True`. The DevExpress Ribbon application template sets both.
5. **`.dfm`**: nothing else changes (apart from `OnCreate = FormCreate`) — the `object Form1: TForm1` header names the form's own class, and
   `TdxRibbonForm` accepts all `TForm` properties.
6. **MDI**: if the Ribbon form is a (tabbed) MDI parent, every MDI child form must also derive from
   `TdxRibbonForm`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Vcl.Forms, dxBar, dxRibbon, dxRibbonForm;   // dxRibbonForm declares TdxRibbonForm
type
  TMainForm = class(TdxRibbonForm)            // was: class(TForm)
    dxBarManager1: TdxBarManager;
    dxRibbon1: TdxRibbon;                     // dxRibbon1.SupportNonClientDrawing = True (in the .dfm)
    procedure FormCreate(Sender: TObject);    // OnCreate = FormCreate (in the .dfm)
  end;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  DisableAero := True;  // Lets the Ribbon draw the title bar; public, so code only
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// MainForm.h
#include "dxRibbonForm.hpp"                   // declares TdxRibbonForm
#include "dxRibbon.hpp"
#include "dxBar.hpp"
class TMainForm : public TdxRibbonForm        // was: public TForm
{
__published:
  TdxBarManager *dxBarManager1;
  TdxRibbon *dxRibbon1;                       // dxRibbon1->SupportNonClientDrawing = true (in the .dfm)
  void __fastcall FormCreate(TObject *Sender); // OnCreate = FormCreate (in the .dfm)
public:
  __fastcall TMainForm(TComponent* Owner);
};

// MainForm.cpp
#pragma link "dxRibbonForm"
__fastcall TMainForm::TMainForm(TComponent* Owner) : TdxRibbonForm(Owner)   // was: TForm(Owner)
{
}

void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  DisableAero = true;  // Lets the Ribbon draw the title bar; public, so code only
}
```

***

To change the Ribbon form's title height, override `GetCaptionHeightDelta(AHasQuickAccessToolbar: Boolean): Integer` in the form.

Tab, group, and toolbar-container members and the other Ribbon elements: [ribbon-tabs-and-groups.md](ribbon-tabs-and-groups.md).

## Troubleshooting

- **Ribbon empty**: assign `Ribbon.BarManager` and give each group a `ToolBar`.
- **No "Customize the Ribbon..." in the Ribbon context menu**: link the unit `dxRibbonCustomizationForm` (and keep `rpmiCustomizeRibbon` in `PopupMenuItems`).
- **Toolbar flashes/renders twice** (code only): create toolbars with `Visible := False`, set `Visible := True` after docking; wrap in `BeginUpdate`/`EndUpdate`. In a `.dfm`, docked toolbars are simply `Visible = True`.
- **Ribbon group/QAT is empty although the toolbar has links**: the toolbar's `Visible` is `False` (often copied from the code sample into a `.dfm`) — set `Visible = True`.
- **Application Button missing**: `ShowTabHeaders` must be `True`, and the form must be a `TdxRibbonForm` with `SupportNonClientDrawing = True` and `DisableAero := True` in `FormCreate`.
- **Default Windows title bar still shown**: `DisableAero := True` is missing from the form's `FormCreate`. (`QuickAccessToolbar.Position := qtpAboveRibbon` is only a workaround for a plain `TForm` the developer insisted on keeping.)
- **Ribbon added, but the form is still `class(TForm)`**: convert it — [Ribbon Form checklist](#ribbon-form--required-for-every-ribbon).
- **Ribbon created in code looks like Office 2007**: set `Style` explicitly (code-created Ribbons keep `rs2007`).
- **"Undeclared identifier" for `rsOffice365` etc.**: add `dxRibbonSkins`.
- **Ribbon ignores the global skin**: the project-wide setting comes from DevExpress Project Settings (`<Project>.dxsettings` and the `<Project>.dxSettings` unit generated from it; change both together, never the unit alone); look for code that sets `UseGlobalSkin := bFalse`/`DefaultUseGlobalSkin := bFalse`. Force it in code (`UseGlobalSkin := bTrue`) only if the project has no DevExpress Project Settings — see [skins.md](skins.md).
- **Form fails to load with "Property UseGlobalSkin does not exist"**: the property was written to the `.dfm`. Remove that line; assign it in code if it is really needed.
- **Contextual tab, KeyTip, or gallery issues**: see [ribbon-advanced-ui.md](ribbon-advanced-ui.md#troubleshooting); Backstage issues: [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md#troubleshooting).
