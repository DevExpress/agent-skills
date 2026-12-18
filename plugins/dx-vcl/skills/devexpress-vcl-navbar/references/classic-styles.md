# Classic Element Styles — `TdxNavBarStyle` (DevExpress ExpressNavBar, VCL)

Independent of the View, every NavBar element (background, group headers, links, hints, buttons) is painted
from a classic per-element **style** (`TdxNavBarStyle`). Two kinds: **default styles** (every element of a
type) and **custom styles** (one specific group/item/control part, overriding the default). This engine is
unrelated to skins — for skin-aware views see [groups-items-and-views.md — Skins](groups-items-and-views.md#skins-skin-based-views);
do not mix the two mechanisms on the same view.

## When You Need This

- `TdxNavBarStyle` default and custom styles
- `OnCustomDraw.*`

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxNavBarStyle` | `dxNavBarStyles` | A single style's settings (background, font, image, alignment) |
| `TdxNavBarBaseStyle` | `dxNavBarStyles` | Ancestor of `TdxNavBarStyle` and `TdxNavBarDefaultStyle`; declares the actual style properties |
| `TdxNavBarDefaultStyle` | `dxNavBarStyles` | A default style slot (one per element type); same properties as `TdxNavBarStyle` |
| `TdxNavBarDefaultStyles` | `dxNavBarStyles` | The set of default styles for a NavBar control (`Background`, `GroupBackground`, `GroupHeader`, `Item`, etc.) |
| `TdxNavBarStyleItem` | `dxNavBarStyles` | A named custom style; its `Style` property holds a `TdxNavBarStyle` |
| `TdxNavBarStyleRepository` | `dxNavBarStyles` | The collection of custom `TdxNavBarStyleItem` objects owned by the NavBar control |
| `TdxNavBarStyleOptions` | `dxNavBarStyles` | `TdxNavBar.OptionsStyle`; exposes `DefaultStyles` and `CustomStyleRepository` |
| `TdxNavBarGroupCustomStyles` / `TdxNavBarItemCustomStyles` | `dxNavBarStyles` | Per-group / per-item custom style slots (`Background`, `Header`, `Item`, `ItemHotTracked`, and more) |

## `TdxNavBarStyle` / `TdxNavBarBaseStyle` Properties

`TdxNavBarStyle` (and `TdxNavBarDefaultStyle`) both descend from `TdxNavBarBaseStyle`, which declares:

| Property | Type | Description | Affects / Affected by |
|---|---|---|---|
| `AlphaBlending` | `Byte` (0–255) | Transparency of the gradient's starting color (`BackColor`). 255 = opaque (default), 0 = fully transparent. | If 255, `Image` is not visible. |
| `AlphaBlending2` | `Byte` (0–255) | Transparency of the gradient's ending color (`BackColor2`). | If 255, `Image` is not visible. |
| `BackColor` | `TColor` | Starting color of the linear gradient fill. | |
| `BackColor2` | `TColor` | Ending color of the linear gradient fill. | Equal to `BackColor` → solid fill instead of a gradient. |
| `GradientMode` | `TdxBarStyleGradientMode` (`gmHorizontal`, `gmVertical`, `gmForwardDiagonal`, `gmBackwardDiagonal`) | Direction of the gradient fill. | No effect if `BackColor` = `BackColor2`. |
| `Font` | `TFont` | Font used for the element's text. | |
| `Image` | `TPicture` | Background image for the element. | Hidden if `AlphaBlending`/`AlphaBlending2` = 255. |
| `HAlignment` | `TdxBarStyleHAlignment` | Horizontal alignment of the element's text. | |
| `VAlignment` | `TdxBarStyleVAlignment` | Vertical alignment of the element's text. | |

Beyond styles, `OnCustomDraw.*` events give full custom painting — see [Custom Drawing](#custom-drawing-oncustomdraw).

## Default Styles — style every element of a given type

`TdxNavBar.OptionsStyle.DefaultStyles` (`TdxNavBarDefaultStyles`) exposes one `TdxNavBarDefaultStyle`
slot per element type, including `Background`, `GroupBackground`, `GroupHeader`,
`GroupHeaderHotTracked`, `Item`, and `ItemHotTracked` (there are more slots — `Button`,
`ChildGroupCaption`, `Hint`, `NavigationPaneHeader`, etc. — the `TdxNavBarDefaultStyles` API topic
(DevExpress Documentation MCP) has the full list).

**Important**: default styles are hardcoded per View. Every time you assign a new value to `View`,
`OptionsStyle.DefaultStyles` is reset to that View's built-in defaults, discarding any changes you made.
To make a look persist across View changes, use a **custom style** instead (see below).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBar, dxNavBarStyles, dxNavBarViewsFact;

nbMain.View := dxNavBarViewsFactory.GetIDFromName('UltraFlatExplorerBarView');
with nbMain.OptionsStyle.DefaultStyles do
begin
  Background.AlphaBlending := 0;
  Background.AlphaBlending2 := 0;
  Background.Image.LoadFromFile('C:\IMAGES\multi038.jpg');
  GroupBackground.AlphaBlending2 := 0;
  GroupBackground.Image.LoadFromFile('C:\IMAGES\multi037.jpg');
  GroupHeader.AlphaBlending2 := 0;
  GroupHeaderHotTracked.AlphaBlending := 0;
  Item.Font.Color := clHighlight;
  ItemHotTracked.Font.Color := clHotLight;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBar.hpp"
#include "dxNavBarStyles.hpp"
#include "dxNavBarViewsFact.hpp"

nbMain->View = dxNavBarViewsFactory()->GetIDFromName("UltraFlatExplorerBarView");
TdxNavBarDefaultStyles *ADefaults = nbMain->OptionsStyle->DefaultStyles;
ADefaults->Background->AlphaBlending = 0;
ADefaults->Background->AlphaBlending2 = 0;
ADefaults->Background->Image->LoadFromFile("C:\\IMAGES\\multi038.jpg");
ADefaults->GroupBackground->AlphaBlending2 = 0;
ADefaults->GroupBackground->Image->LoadFromFile("C:\\IMAGES\\multi037.jpg");
ADefaults->GroupHeader->AlphaBlending2 = 0;
ADefaults->GroupHeaderHotTracked->AlphaBlending = 0;
ADefaults->Item->Font->Color = clHighlight;
ADefaults->ItemHotTracked->Font->Color = clHotLight;
```

***

### What This Does
Applies the `UltraFlatExplorerBarView`, makes the control's and groups' backgrounds transparent
(`AlphaBlending*` = 0) with a background image showing through, fades group headers into
transparency, and recolors item text (normal and hot-tracked). All changes are lost if `View` is
reassigned afterward.

## Custom Styles — override one specific group or item

Custom styles are named `TdxNavBarStyleItem` objects kept in
`TdxNavBar.OptionsStyle.CustomStyleRepository` (a `TdxNavBarStyleRepository`). Create one with `.Add`,
configure its `.Style` (a `TdxNavBarStyle`), then assign the `TdxNavBarStyleItem` to the
`CustomStyles.*` property of the group or item you want to override. A custom style takes precedence
over the default style for that one element and — unlike default styles — survives a `View` change.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBar, dxNavBarCollns, dxNavBarStyles;

var
  AItemStyle, AGroupStyle: TdxNavBarStyleItem;
begin
  // Custom style for one item's text color
  AItemStyle := nbMain.OptionsStyle.CustomStyleRepository.Add;
  AItemStyle.Name := 'CustomItemStyle';
  AItemStyle.Style.Font.Color := clRed;
  nbMain.Items[0].CustomStyles.Item := AItemStyle;

  // Custom style for one group's background image
  AGroupStyle := nbMain.OptionsStyle.CustomStyleRepository.Add;
  AGroupStyle.Name := 'CustomGroupStyle';
  AGroupStyle.Style.AlphaBlending := 0;
  AGroupStyle.Style.Image.LoadFromFile('C:\IMAGES\red008.jpg');
  nbMain.Groups[1].CustomStyles.Background := AGroupStyle;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBar.hpp"
#include "dxNavBarCollns.hpp"
#include "dxNavBarStyles.hpp"

// Custom style for one item's text color
TdxNavBarStyleItem *AItemStyle = nbMain->OptionsStyle->CustomStyleRepository->Add();
AItemStyle->Name = "CustomItemStyle";
AItemStyle->Style->Font->Color = clRed;
nbMain->Items->Items[0]->CustomStyles->Item = AItemStyle;

// Custom style for one group's background image
TdxNavBarStyleItem *AGroupStyle = nbMain->OptionsStyle->CustomStyleRepository->Add();
AGroupStyle->Name = "CustomGroupStyle";
AGroupStyle->Style->AlphaBlending = 0;
AGroupStyle->Style->Image->LoadFromFile("C:\\IMAGES\\red008.jpg");
nbMain->Groups->Items[1]->CustomStyles->Background = AGroupStyle;
```

***

### What This Does
Creates two named custom styles in the control's style repository, then assigns each to one element:
`CustomItemStyle` recolors the first item's text (`Items[0].CustomStyles.Item`), and
`CustomGroupStyle` gives the second group's client area a background image
(`Groups[1].CustomStyles.Background`). Other `CustomStyles.*` slots follow the same pattern.
`TdxNavBarGroupCustomStyles` also has `Header`, `HeaderHotTracked`, `HeaderActive`, and `Control`.
`TdxNavBarItemCustomStyles` also has `ItemHotTracked`, `ItemPressed`, and `ItemDisabled`.

> The control-level custom style for hints is `TdxNavBar.OptionsStyle.CustomStyles.Hint` — create a
> style in `CustomStyleRepository` as above and assign it there to restyle hint boxes.

## Default vs. Custom Styles — Quick Reference

| | Default style (`OptionsStyle.DefaultStyles`) | Custom style (`OptionsStyle.CustomStyleRepository` + `CustomStyles.*`) |
|---|---|---|
| Scope | Every element of that type on the control | One specific group/item/control section |
| Survives a `View` change? | No — reset to the new View's defaults | Yes — custom styles are independent of `View` |
| Typical use | Recolor/restyle the whole control consistently | Make one group or item stand out |

## Deprecated Compatibility Properties

Older code (and some older article samples) may use these properties directly on `TdxNavBar` /
`TdxNavBarGroup` / `TdxNavBarItem` instead of `OptionsStyle.*`. They still compile but are documented as
**deprecated** — prefer the `OptionsStyle.*` / `CustomStyles.*` equivalents shown above in new code:

| Deprecated | Use instead |
|---|---|
| `TdxNavBar.DefaultStyles` | `TdxNavBar.OptionsStyle.DefaultStyles` |
| `TdxNavBar.Styles` | `TdxNavBar.OptionsStyle.CustomStyleRepository` |
| `TdxNavBar.StyleBackground` | `TdxNavBar.OptionsStyle.CustomStyles.Background` |
| `TdxNavBarGroup.StyleBackground` | `TdxNavBarGroup.CustomStyles.Background` |
| `TdxNavBarItem.Style` | `TdxNavBarItem.CustomStyles.Item` |

## Custom Drawing (`OnCustomDraw`)

`TdxNavBar.OnCustomDraw` groups the paint events (all views, classic and skin). Set `AHandled := True` to
suppress the default painting of that element; leave it `False` to draw *under* the default content.

| Event (`OnCustomDraw.*`) | Signature (all `of object`) |
|---|---|
| `Background`, `TopScrollButton`, `BottomScrollButton`, `NavigationPaneHeader`, `NavigationPaneSplitter`, `NavigationPaneOverflowPanel`, `HamburgerMenuHeader`, `HamburgerMenuNavigationPane` | `(Sender: TObject; ACanvas: TCanvas; AViewInfo: TdxNavBarViewInfo; var AHandled: Boolean)` |
| `GroupCaption`, `GroupClientBackground`, `GroupClientForeground` | `(Sender: TObject; ACanvas: TCanvas; AViewInfo: TdxNavBarGroupViewInfo; var AHandled: Boolean)` |
| `Link`, `LinkSelection` | `(Sender: TObject; ACanvas: TCanvas; AViewInfo: TdxNavBarLinkViewInfo; var AHandled: Boolean)` |
| `GroupHint`, `NavigationPaneOverflowPanelHint` | `(Sender: TObject; ACanvas: TCanvas; AGroup: TdxNavBarGroup; AHint: string; R: TRect; var AHandled: Boolean)` |
| `LinkHint` | `(Sender: TObject; ACanvas: TCanvas; ALink: TdxNavBarItemLink; AHint: string; R: TRect; var AHandled: Boolean)` |

`TdxNavBarLinkViewInfo` (unit `dxNavBar`): `Link`, `Item`, `Rect`, `SelectionRect`, `CaptionRect`, `ImageRect`,
`State` (`TdxNavBarObjectStates` = set of `sActive, sDisabled, sExpanded, sHotTracked, sPressed, sSelected,
sSpecial, sFocused`), `ViewInfo.Painter`. `LinkSelection` paints only the selection/hot-track background; the
image and caption are drawn afterwards. In `.dfm`: `OnCustomDraw.LinkSelection = nbMainCustomDrawLinkSelection`.

Example (Accordion / Hamburger Menu — painter `TdxNavBarAccordionViewPainter`, the ancestor of
`TdxNavBarHamburgerMenuPainter`): a selected link gets the hot-tracked background plus a 3-px accent bar.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBar, dxSkinsdxNavBarAccordionViewPainter;

procedure TForm1.nbMainCustomDrawLinkSelection(Sender: TObject; ACanvas: TCanvas;
  AViewInfo: TdxNavBarLinkViewInfo; var AHandled: Boolean);
var
  AStates: TdxNavBarObjectStates;
  R: TRect;
begin
  AStates := AViewInfo.State;
  AHandled := (sSelected in AStates) and (AViewInfo.ViewInfo.Painter is TdxNavBarAccordionViewPainter);
  if AHandled then
  begin
    Exclude(AStates, sSelected);  // let the skin draw the remaining (hot/pressed) state
    TdxNavBarAccordionViewPainter(AViewInfo.ViewInfo.Painter).DrawItemState(AViewInfo,
      AViewInfo.SelectionRect, AStates);
    R := AViewInfo.Rect;
    R.Right := R.Left + 3;
    ACanvas.Brush.Color := clHighlight;
    ACanvas.FillRect(R);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBar.hpp"
#include "dxSkinsdxNavBarAccordionViewPainter.hpp"

void __fastcall TForm1::nbMainCustomDrawLinkSelection(TObject *Sender, TCanvas *ACanvas,
  TdxNavBarLinkViewInfo *AViewInfo, bool &AHandled)
{
  TdxNavBarObjectStates AStates = AViewInfo->State;
  TdxNavBarAccordionViewPainter *APainter =
    dynamic_cast<TdxNavBarAccordionViewPainter*>(AViewInfo->ViewInfo->Painter);
  AHandled = AStates.Contains(sSelected) && (APainter != nullptr);
  if (AHandled)
  {
    AStates >> sSelected;
    APainter->DrawItemState(AViewInfo, AViewInfo->SelectionRect, AStates);
    TRect R = AViewInfo->Rect;
    R.Right = R.Left + 3;
    ACanvas->Brush->Color = clHighlight;
    ACanvas->FillRect(R);
  }
}
```

***

To match skin colors in your own drawing, read the current default style after `View`/skin changes, e.g.
`nbMain.OptionsStyle.DefaultStyles.Item.Font.Color`.

## Troubleshooting

| Symptom | Cause | Solution |
|---|---|---|
| Default style changes disappear after running the app | A new `View` was assigned after the styles were set (each View resets `OptionsStyle.DefaultStyles`) | Re-apply default style changes after setting `View`, or use a custom style instead |
| Background image not visible | `AlphaBlending`/`AlphaBlending2` left at 255 (opaque), or `Image` not assigned | Set the alpha-blending property to something less than 255 and confirm `Image` is loaded |
| Custom style has no effect | Style item created but never assigned to a `CustomStyles.*` property | Assign the `TdxNavBarStyleItem` returned by `CustomStyleRepository.Add` to `Group.CustomStyles.*` or `Item.CustomStyles.Item` |
| Compilation error referencing `TdxNavBarStyle`/`TdxNavBarStyleItem` | Missing unit | Add `dxNavBarStyles` to `uses` (or `#include "dxNavBarStyles.hpp"`) |
