# Skin Colors and Skin/Palette Change Notifications

When you need to: color your own text or drawing to match the active skin and palette (hyperlink, content
text, background, "success/warning/danger" colors); recompute such colors, or swap SVG and raster image lists,
when the skin or palette changes at run time; detect whether the active skin is a vector skin with palettes.

Colors the controls draw themselves already follow the skin. These APIs are for **your** colors: a label's
`Style.TextColor`, a `TcxStyle.TextColor`, a custom-draw handler, a status indicator.

## Read Colors from the Active Skin

Three sources, all read from the active skin at the moment of the call (values verified under `WXI`
palettes `Default`, `Darkness`, `Sharpness` and the raster skin `Office2016Colorful`):

| Need | API (unit) | Notes |
|---|---|---|
| Standard UI colors | `RootLookAndFeel.Painter.DefaultXxx` (`cxLookAndFeels`, `cxLookAndFeelPainters`) | `DefaultHyperlinkTextColor`, `DefaultContentTextColor`, `DefaultContentColor`, `DefaultContentEvenColor`/`DefaultContentOddColor`, `DefaultControlColor`/`DefaultControlTextColor`, `DefaultHeaderColor`/`DefaultHeaderTextColor`, `DefaultInactiveColor`/`DefaultInactiveTextColor`, `DefaultGridLineColor`, `DefaultFooterColor`/`DefaultFooterTextColor`, `DefaultGroupColor`/`DefaultGroupTextColor`, `DefaultSearchResultHighlightColor`/`DefaultSearchResultHighlightTextColor` — all `TColor` functions with no parameters. Work for any look & feel, skin or not. A control's own painter: `<Control>.LookAndFeel.Painter` |
| Semantic palette colors (success, warning, danger, hyperlink, …) | `TdxSkinColorDataHelper.GetDisplayColor(TdxColorData.Create(TdxNamedColorKind.X))` (`dxColorEditor` for the helper, `dxCoreGraphics` for `TdxColorData`/`TdxNamedColorKind`) | Kinds and what they resolve to: below. Declared "for internal use" in the source but used this way by the DevExpress demo applications. **C++Builder Win64x has no `dxColorEditor.hpp`**: read the palette entry the kind resolves to instead (C++ sample below) |
| A named skin color | `ASkinInfo.Skin.GetColorByName(AName)` → `TdxSkinColor` (`.Value: TColor`), or `GetColorByName(AName, out AColor): Boolean` (`dxSkinsCore`, `dxSkinInfo`) | Returns `nil`/`False` for an unknown name — use only the names below. `ASkinInfo` comes from `RootLookAndFeel.Painter.GetPainterData(ASkinInfo)` (`False` = no skin is active) |

`TdxNamedColorKind` (scoped enum): `Default`, `Danger`, `Primary`, `Question`, `Success`, `Warning`,
`ControlText`, `Critical`, `DisabledText`, `Information`, `WindowText`, `Hyperlink`. Under a **vector** skin they
resolve to the active palette's colors — `Danger`/`Critical` → palette `Red`, `Success`/`Information` → `Green`,
`Warning` → `Yellow`, `Question` → `Blue`, `ControlText`/`WindowText` → `Black`, `DisabledText` → `Gray`,
`Primary`/`Hyperlink` → `Primary Background 0` (WXI: the same color as `DefaultHyperlinkTextColor`). Under a
**raster** skin they fall back to fixed colors (`clGreen`, `clYellow`, `clRed`, `$8B0000` for `Hyperlink`, …).
`Default` returns `clDefault` — "no color, keep the default".

Skin color names (`GetColorByName`; the same 26 names in `WXI` and `Office2016Colorful`):
`ContentColor`, `ContentEvenColor`, `ContentOddColor`, `ContentTextColor`, `ContainerBorderColor`,
`ContainerHighlightBorderColor`, `GridLikeControlContentColor`, `GridLikeControlContentEvenColor`,
`GridLikeControlContentOddColor`, `GridLikeControlContentTextColor`, `HeaderBackgroundColor`,
`HeaderBackgroundTextColor`, `InactiveColor`, `InactiveTextColor`, `LayoutControlColor`,
`SearchResultHighlightColor`, `SearchResultHighlightTextColor`, `SelectionColor`, `SelectionTextColor`,
`SpreadSheetContentColor`, `SpreadSheetContentTextColor`, `SpreadSheetFrozenPaneSeparatorColor`,
`SpreadSheetGroupLineColor`, `SpreadSheetSelectionColor`, `TreeListGridLineColor`, `TreeListTreeLineColor`.
Names such as `HyperLinkTextColor`, `Success`, `Warning`, or `Danger` do not exist as skin colors — use the
painter and the named-color helper above. Raw palette entries (vector skins): `ASkinInfo.Skin.ActiveColorPalette[I].Name` /
`.Value` (`Count` entries; WXI: `Red`, `Green`, `Blue`, `Yellow`, `Black`, `White`, `Gray`, `Purple`,
`Background 0`, `Foreground 100`, `Primary Background 0`, …).

## Detect a Vector Skin (Palettes Available)

A vector skin has several palettes; a raster skin has one (`Default`). Use this to choose SVG image lists (which
follow the palette) for vector skins and raster (PNG) lists for raster skins:

```delphi
uses cxLookAndFeels, cxLookAndFeelPainters, dxSkinsCore, dxSkinInfo;

function IsVectorSkinActive: Boolean;
var
  ASkinInfo: TdxSkinInfo;
begin
  Result := (RootLookAndFeel.ActiveStyle = lfsSkin) and
    RootLookAndFeel.Painter.GetPainterData(ASkinInfo) and
    (ASkinInfo.Skin.ColorPalettes.Count > 1);
end;
```

(`WXI` → `True` with 9 palettes; `Office2016Colorful` → `False`.) C++:
`TdxSkinInfo *ASkinInfo; RootLookAndFeel()->ActiveStyle == lfsSkin && RootLookAndFeel()->Painter->GetPainterData(&ASkinInfo) && ASkinInfo->Skin->ColorPalettes->Count > 1`.
Keep the SVG and raster lists in the same image order so `ImageIndex` values stay valid, and reassign the
controls' `Images`/`LargeImages` from the change handler below.

## React When the Skin or Palette Changes

`TdxSkinController` has **no** skin-changed event (`OnSkinForm`/`OnSkinControl` decide *whether* a form/control
is skinned). Listen to the root look & feel instead. Both ways below were verified: each fires once per
`SkinName`, `SkinPaletteName`, `SetSkin` change (a palette-only change reports every `TcxLookAndFeelValue` in
`AChangedValues`), and the new skin/palette is already active inside the handler.

**Option A — a private `TcxLookAndFeel` that follows the root (Delphi and C++).** A `TcxLookAndFeel` created in
code follows `RootLookAndFeel` and raises its public `OnChanged` event
(`procedure(Sender: TcxLookAndFeel; AChangedValues: TcxLookAndFeelValues) of object`).

`TcxLookAndFeel` is a persistent, not a component: the form passed to its constructor does **not** free it.
`FormDestroy` must free it, and the form's `.dfm` object must contain `OnCreate = FormCreate` and
`OnDestroy = FormDestroy`. A watcher that is never freed stays subscribed to the root look & feel and runs
`ApplySkinColors` on destroyed controls when the application closes (access violation on exit).

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxLookAndFeels, cxLookAndFeelPainters, dxCoreGraphics, dxColorEditor;

type
  TForm1 = class(TForm)
    // ...
    procedure FormCreate(Sender: TObject);   // .dfm, form object: OnCreate = FormCreate
    procedure FormDestroy(Sender: TObject);  // .dfm, form object: OnDestroy = FormDestroy
  private
    FSkinWatcher: TcxLookAndFeel;  // not owned by the form: FormDestroy frees it
    procedure SkinChanged(Sender: TcxLookAndFeel; AChangedValues: TcxLookAndFeelValues);
    procedure ApplySkinColors;
  end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FSkinWatcher := TcxLookAndFeel.Create(Self);
  FSkinWatcher.OnChanged := SkinChanged;
  ApplySkinColors;  // initial values
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FSkinWatcher);
end;

procedure TForm1.SkinChanged(Sender: TcxLookAndFeel; AChangedValues: TcxLookAndFeelValues);
begin
  ApplySkinColors;
end;

procedure TForm1.ApplySkinColors;
begin
  lblLink.Style.TextColor := RootLookAndFeel.Painter.DefaultHyperlinkTextColor;
  stCompleted.TextColor := TdxSkinColorDataHelper.GetDisplayColor(
    TdxColorData.Create(TdxNamedColorKind.Success));  // stCompleted: TcxStyle
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "dxSkinsCore.hpp"
#include "dxSkinInfo.hpp"
#pragma link "dxSkinsCore"
#pragma link "dxSkinInfo"
// dxColorEditor (TdxSkinColorDataHelper) has no Win64x header, so read the palette entry that the
// named color resolves to (Success -> "Green", Danger -> "Red", ...; see the list above).
// In the form class (header):
//   void __fastcall FormCreate(TObject *Sender);    // .dfm, form object: OnCreate = FormCreate
//   void __fastcall FormDestroy(TObject *Sender);   // .dfm, form object: OnDestroy = FormDestroy
//   TcxLookAndFeel *FSkinWatcher;                   // not owned by the form: FormDestroy deletes it
//   void __fastcall SkinChanged(TcxLookAndFeel *Sender, TcxLookAndFeelValues AChangedValues);
//   void __fastcall ApplySkinColors();
//   TColor PaletteColor(const String AName, TColor ADefault);

TColor TForm1::PaletteColor(const String AName, TColor ADefault)
{
  TdxSkinInfo *ASkinInfo = nullptr;
  if (RootLookAndFeel()->Painter->GetPainterData(&ASkinInfo) && ASkinInfo && ASkinInfo->Skin &&
      ASkinInfo->Skin->ActiveColorPalette)
  {
    TdxSkinColorPalette *APalette = ASkinInfo->Skin->ActiveColorPalette;
    for (int I = 0; I < APalette->Count; I++)
      if (APalette->Items[I]->Name == AName)
        return APalette->Items[I]->Value;
  }
  return ADefault;  // no skin, or a raster skin without that entry
}

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  FSkinWatcher = new TcxLookAndFeel(this);
  FSkinWatcher->OnChanged = SkinChanged;
  ApplySkinColors();
}

void __fastcall TForm1::FormDestroy(TObject *Sender)
{
  delete FSkinWatcher;
  FSkinWatcher = nullptr;
}

void __fastcall TForm1::SkinChanged(TcxLookAndFeel *Sender, TcxLookAndFeelValues AChangedValues)
{
  ApplySkinColors();
}

void __fastcall TForm1::ApplySkinColors()
{
  lblLink->Style->TextColor = RootLookAndFeel()->Painter->DefaultHyperlinkTextColor();
  stCompleted->TextColor = PaletteColor("Green", clGreen);  // = TdxNamedColorKind::Success
}
```

***

**Option B — implement `IcxLookAndFeelNotificationListener` (Delphi).** Add the interface to the form class and
register it with `RootLookAndFeel.AddChangeListener(Self)` in `FormCreate`; call
`RootLookAndFeel.RemoveChangeListener(Self)` in `FormDestroy`. Members: `function GetObject: TObject` (return
`Self`), `procedure MasterLookAndFeelChanged(Sender: TcxLookAndFeel; AChangedValues: TcxLookAndFeelValues)`,
`procedure MasterLookAndFeelDestroying(Sender: TcxLookAndFeel)` (may be empty). `AddChangeListener` finds the
interface through Delphi RTTI, so use Option A in C++Builder.

`TcxLookAndFeelValue`: `lfvKind`, `lfvNativeStyle`, `lfvSkinName`, `lfvScrollbarMode`, `lfvRenderMode`,
`lfvScrollMode`. Do not use a timer that polls `SkinName`/`SkinPaletteName`.

**Read the active skin and palette**: `dxSkinController1.SkinName` / `dxSkinController1.SkinPaletteName` return the
live application-wide values, including changes made at run time by a skin selector. `RootLookAndFeel.SkinName`
works too, but `RootLookAndFeel` (a `TcxLookAndFeel`) has no `SkinPaletteName` (E2003).
