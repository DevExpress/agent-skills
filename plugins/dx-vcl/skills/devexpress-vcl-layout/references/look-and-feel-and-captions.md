# Look & Feel, Caption Fonts, Padding and Item Behavior — ExpressLayoutControl

When you need to: change item/group caption fonts and colors (also the tab captions of a tabbed group), give one
layout control or one group its own skin, set offsets/spacing or a group's inner padding, make a check box take
the group background, keep your own tab order, or turn a label item into a clickable link.

## Global Skin and Transparency

The app-wide skin comes from the application (DevExpress Project Settings or a skin controller); Project
Settings also decide whether the Layout Control follows it — leave `UseGlobalSkin` (`TdxDefaultBoolean`, public,
code only, never `.dfm`) at `bDefault`. `Transparent := True` (published) shows the parent through the control;
with a skin, runtime theme, or native style, tabbed group sheets are transparent too.

## Look & Feel Components

A look & feel component lives in a `TdxLayoutLookAndFeelList` (unit `dxLayoutLookAndFeels`) and is assigned to
`LayoutControl.LayoutLookAndFeel` (whole control), or to a group's/item's own `LayoutLookAndFeel` — a group's
look & feel applies to everything inside it unless a child has its own (or the group sets
`LayoutLookAndFeelException := True`). Verified: a tabbed group's look & feel also drives the captions of the
items on its tabs.

| Class | Use |
|---|---|
| `TdxLayoutCxLookAndFeel` | Follows the application skin. Its `LookAndFeel` sub-property can pin a look for this component only: `LookAndFeel.SkinName = 'MetropolisDark'` (verified: a group with this look & feel paints dark under a global `WXI` skin — the skin's `dxSkin<Name>` unit must be linked), or `LookAndFeel.NativeStyle`/`Kind` |
| `TdxLayoutSkinLookAndFeel` | Descendant of `TdxLayoutCxLookAndFeel` with the same published members |
| `TdxLayoutStandardLookAndFeel`, `TdxLayoutOfficeLookAndFeel`, `TdxLayoutWebLookAndFeel` | Fixed classic styles (no skin) |

In code, create a component with `AList.CreateItem(TdxLayoutWebLookAndFeel)` (returns the base class; cast it)
on a `TdxLayoutLookAndFeelList.Create(Self)`; assigning `nil` to `LayoutLookAndFeel` returns to the default look.
An assigned look & feel component is used whatever the control's `UseGlobalSkin` is; `UseGlobalSkin` (public,
code only) only decides the default look when `LayoutLookAndFeel` is empty. One component can be shared by several controls,
groups, and items. A vector skin set on a look & feel always uses the global palette. Look & feel painting works
in the GDI render mode only (ignored in DirectX).

## Members (all look & feel classes)

| Member | Type / default | Effect |
|---|---|---|
| `ItemOptions.CaptionOptions.Font` + `.UseDefaultFont` | `TFont` / `Boolean`, `True` | Item caption font. **`UseDefaultFont := False` is required**, otherwise `Font` is ignored |
| `GroupOptions.CaptionOptions.Font` + `.UseDefaultFont` | same | Group caption font — and the **tab caption font** of a tabbed group (`LayoutDirection = ldTabbed`) that uses this look & feel |
| `…CaptionOptions.TextColor` / `TextDisabledColor` / `TextHotColor` | `TColor`, `clDefault` | Caption colors (`clDefault` = from the skin) |
| `…CaptionOptions.HotTrack` / `HotTrackStyles` | `Boolean`, `False` / set | Hot-tracked captions |
| `GroupOptions.Color` | `TColor`, `clDefault` | Group background (classic looks; a skin paints its own) |
| `GroupOptions.FrameColor`, `GroupOptions.CaptionOptions.Color` (`TdxLayoutWebLookAndFeel`) | `TColor`, `clDefault` | Group frame and caption bar colors of the Web look (verified to compile) |
| `ItemOptions.ControlBorderStyle` / `ControlBorderColor` | `TdxLayoutBorderStyle` (`lbsStandard` default) / `TColor` | Border drawn around hosted controls |
| `GroupOptions.Padding` / `ItemOptions.Padding` | `Left`/`Top`/`Right`/`Bottom` + `AssignedValues` | Default padding for every group / item |
| `Offsets.ItemOffset` | `Integer` | Gap between items |
| `Offsets.ItemsAreaOffsetHorz` / `ItemsAreaOffsetVert` | `Integer` | Space between a group border and its items |
| `Offsets.RootItemsAreaOffsetHorz` / `RootItemsAreaOffsetVert` | `Integer` | Margin of the root group |
| `Offsets.ControlOffsetHorz` / `ControlOffsetVert`, `TabSheetContentOffsetHorz` / `Vert` | `Integer` | Caption-to-control gap; tab sheet content margin |
| `UseSkinOffsets` (`TdxLayoutCxLookAndFeel` and descendants) | `TdxDefaultBoolean`, `bDefault` (= `TdxLayoutCxLookAndFeel.DefaultUseSkinOffsets`, `True`) | `bTrue`/default: a skin's own offsets replace `Offsets`; **set `bFalse` so your `Offsets` values apply under a skin** |

`TabbedOptions` (on a tabbed group) has no font: it holds tab-strip settings inherited from the page control —
`TabPosition`, `TabHeight`, `TabWidth`, `MultiLine`, `HideTabs`, `ShowFrame`, `Rotate`, `TabCaptionAlignment`,
`CloseButtonMode`, `NavigatorPosition`, `HotTrack`, `Options`. Tab caption font = the tabbed group's
`GroupOptions.CaptionOptions.Font`.

## Verified `.dfm`

16 px Segoe UI captions (navy groups, gray items) for the whole control with fixed offsets; bold 21 px tab
captions for one tabbed group; a dark-skinned group. The control block has
`LayoutLookAndFeel = dxLayoutCxLookAndFeel1`; `lgTabs` (`LayoutDirection = ldTabbed`) has
`LayoutLookAndFeel = dxLayoutCxLookAndFeelTabs`; `lgBar` has `LayoutLookAndFeel = dxLayoutCxLookAndFeelDark`
(unit `dxSkinMetropolisDark` in `uses`). The list sits directly under the form:

```dfm
  object dxLayoutLookAndFeelList1: TdxLayoutLookAndFeelList
    Left = 560
    Top = 400
    object dxLayoutCxLookAndFeel1: TdxLayoutCxLookAndFeel
      GroupOptions.CaptionOptions.Font.Charset = DEFAULT_CHARSET
      GroupOptions.CaptionOptions.Font.Color = clWindowText
      GroupOptions.CaptionOptions.Font.Height = -16
      GroupOptions.CaptionOptions.Font.Name = 'Segoe UI'
      GroupOptions.CaptionOptions.Font.Style = []
      GroupOptions.CaptionOptions.TextColor = clNavy
      GroupOptions.CaptionOptions.UseDefaultFont = False
      ItemOptions.CaptionOptions.Font.Charset = DEFAULT_CHARSET
      ItemOptions.CaptionOptions.Font.Color = clWindowText
      ItemOptions.CaptionOptions.Font.Height = -16
      ItemOptions.CaptionOptions.Font.Name = 'Segoe UI'
      ItemOptions.CaptionOptions.Font.Style = []
      ItemOptions.CaptionOptions.TextColor = clGray
      ItemOptions.CaptionOptions.UseDefaultFont = False
      Offsets.ItemOffset = 8
      Offsets.RootItemsAreaOffsetHorz = 16
      Offsets.RootItemsAreaOffsetVert = 16
      UseSkinOffsets = bFalse
      PixelsPerInch = 96
    end
    object dxLayoutCxLookAndFeelTabs: TdxLayoutCxLookAndFeel
      GroupOptions.CaptionOptions.Font.Charset = DEFAULT_CHARSET
      GroupOptions.CaptionOptions.Font.Color = clWindowText
      GroupOptions.CaptionOptions.Font.Height = -21
      GroupOptions.CaptionOptions.Font.Name = 'Segoe UI'
      GroupOptions.CaptionOptions.Font.Style = [fsBold]
      GroupOptions.CaptionOptions.UseDefaultFont = False
      PixelsPerInch = 96
    end
    object dxLayoutCxLookAndFeelDark: TdxLayoutCxLookAndFeel
      LookAndFeel.SkinName = 'MetropolisDark'
      PixelsPerInch = 96
    end
  end
```

In code (for example, in `FormCreate`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxLayoutLookAndFeels;
// ...
dxLayoutCxLookAndFeel1.ItemOptions.CaptionOptions.UseDefaultFont := False;
dxLayoutCxLookAndFeel1.ItemOptions.CaptionOptions.Font.Size := 12;  // 16 px at 96 DPI
dxLayoutCxLookAndFeel1.ItemOptions.CaptionOptions.TextColor := clGray;
lgMain.Padding.Left := 40;   // the setter also adds lpavLeft to Padding.AssignedValues
lgMain.Padding.Right := 40;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxLayoutLookAndFeels.hpp"
#pragma link "dxLayoutLookAndFeels"
// ...
dxLayoutCxLookAndFeel1->ItemOptions->CaptionOptions->UseDefaultFont = false;
dxLayoutCxLookAndFeel1->ItemOptions->CaptionOptions->Font->Size = 12;
dxLayoutCxLookAndFeel1->ItemOptions->CaptionOptions->TextColor = clGray;
lgMain->Padding->Left = 40;
lgMain->Padding->Right = 40;
```

***

## Inner Padding of One Group or Item

`Padding` (published on groups and items, class `TdxLayoutPadding`): `Left`, `Top`, `Right`, `Bottom` and
`AssignedValues` (`TdxLayoutPaddingAssignedValues` = set of `lpavBottom`, `lpavLeft`, `lpavRight`, `lpavTop`,
unit `dxLayoutLookAndFeels`). Only assigned sides override the look & feel padding; the `.dfm` writes both
(verified):

```dfm
    object lgMain: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'CUSTOMER'
      Padding.Left = 40
      Padding.Right = 40
      Padding.AssignedValues = [lpavLeft, lpavRight]
      Index = 0
    end
```

## Item Behavior Options (verified to load)

| Need | Member |
|---|---|
| Keep the hosted controls' own `TabOrder` | `LayoutControl.OptionsItem.AutoControlTabOrders = False` (default `True`: the control renumbers tab order by item position) |
| A check box / radio button / label takes the item's background color | Item `ControlOptions.AutoColor = True` (default `False`; set automatically when the control has `ParentColor`) |
| A clickable link-style label | `TdxLayoutLabeledItem` with `CaptionOptions.Cursor = crHandPoint` and `OnCaptionClick = HandlerName` (`TNotifyEvent`); color the text with the look & feel `TextColor`, or use a BBCode `[URL]` caption with `CaptionOptions.FormattedText.OnHyperlinkClick` ([element-options-and-captions.md](element-options-and-captions.md#formatted-captions--hyperlinks-bbcode)) |

```dfm
    object lliLink: TdxLayoutLabeledItem
      Parent = lgMain
      CaptionOptions.Cursor = crHandPoint
      CaptionOptions.Text = 'Open the support center'
      OnCaptionClick = lliLinkCaptionClick
      Index = 3
    end
```
