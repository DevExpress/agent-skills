# Skins & Ribbon Color Schemes — DevExpress ExpressBars (VCL)

The app-wide skin and palette (DevExpress Project Settings files; `TdxSkinController` only for run-time
switching), skin registration units, custom skins, and DPI belong to the **`devexpress-vcl-appearance`** skill.
This file covers only what is specific to ExpressBars: whether bars follow that skin, a Ribbon's own color
scheme, manager/toolbar appearance, and the run-time skin picker.

**Whether bars follow the global skin is a project setting, not a per-control one.** DevExpress Project
Settings decide it for the whole application (without them, the library default applies). Leave `UseGlobalSkin`/`DefaultUseGlobalSkin` at `bDefault` — that is the
default, and it follows the project setting. Do not add `UseGlobalSkin := bTrue` "just in case". Touch the
flags only for an exception (one Ribbon with its own color scheme), and only **in code**:
`TdxCustomRibbon.UseGlobalSkin` is public, not published — it must never be written to a `.dfm` (the form
fails to load).

| Member | Notes |
|---|---|
| `TdxCustomRibbon.UseGlobalSkin` | Per Ribbon, `TdxDefaultBoolean` (unit `dxCore`), **code only**. `bDefault` (default) = follow the Project Settings choice; `bFalse` = own `Style` + `ColorSchemeName`/`ColorSchemeAccent`; `bTrue` = force the global skin |
| `TdxBarManager.DefaultUseGlobalSkin` (`dxBar`), `TdxCustomRibbon.DefaultUseGlobalSkin` (`dxRibbon`), `TdxCustomStatusBar.DefaultUseGlobalSkin` (`dxStatusBar`) | **Class** properties, `bDefault` by default (= the Project Settings choice, via `cxDefaultUseGlobalSkin` in `cxLookAndFeels`). Set them only to override the project setting for every instance of a class — in the project source, before `Application.CreateForm` |
| `TdxBarManager.Style` | Keep `bmsUseLookAndFeel` (other `TdxBarManagerStyle` values are deprecated); then `LookAndFeel.SkinName`/`NativeStyle` give the manager an individual skin (its `dxSkin<Name>` unit must be linked). With `DefaultUseGlobalSkin = bFalse`, the manager follows global settings only in `bmsUseLookAndFeel` |
| `TdxBarManager.Backgrounds`, `Font`, `ImageOptions`, `SunkenBorder` | Manager-wide non-skin appearance |
| `TdxBar.Font` + `UseOwnFont`, `Color`, `BackgroundBitmap`, `BorderStyle`, `AlphaBlendValue` | Per-toolbar overrides (`UseOwnFont` picks the bar's or the manager's `Font`) |
| `TdxCustomStatusBar.PaintStyle` | Deprecated styles used when the status bar does not follow the global skin; `TdxRibbonStatusBar.Ribbon` syncs with the Ribbon |

# [Delphi](#tab/tabid-delphi)
```delphi
// One Ribbon with its own scheme — in code (FormCreate), never in the .dfm
// (rs*/rcsa* values: unit dxRibbonSkins)
dxRibbon1.UseGlobalSkin := bFalse;
dxRibbon1.Style := rsOffice365;
dxRibbon1.ColorSchemeName := 'Colorful';
dxRibbon1.ColorSchemeAccent := rcsaGreen;
```

# [C++](#tab/tabid-cpp)
```cpp
// One Ribbon with its own scheme — in code, never in the .dfm
dxRibbon1->UseGlobalSkin = bFalse;               // #include "dxRibbonSkins.hpp"
dxRibbon1->Style = rsOffice365;
dxRibbon1->ColorSchemeName = "Colorful";
dxRibbon1->ColorSchemeAccent = rcsaGreen;
```

***

Built-in `ColorSchemeName` values (no skin needed); any included skin name also works:

| `Style` | Values |
|---|---|
| `rsOffice365`, `rs2019` | `Colorful`, `White`, `DarkGray`, `Black` |
| `rs2016` | `Colorful`, `White`, `LightGray`, `MediumGray`, `DarkGray` |
| `rs2016Tablet` | `Colorful` |
| `rs2013` | `White`, `LightGray`, `DarkGray` |
| `rs2010`, `rs2007` | `Black`, `Blue`, `Silver` |

`ColorSchemeAccent` (built-in schemes only, not `rs2007`): `rcsaYellow` (default), `rcsaBlue`, `rcsaGreen`, `rcsaOrange`, `rcsaPurple`.

## When You Need This

- Global skin use
- Ribbon color scheme
- Runtime skin pickers

## Runtime Skin Picker Gallery

For a user-selectable skin (unit `dxSkinChooserGallery`; a `TdxSkinController` on the main form):

- `TdxRibbonSkinSelector` — a Ribbon-only item (skin gallery + "Color Palette" gallery); applies the skin itself and
  stays in sync with the skin controller — [details below](#tdxribbonskinselector-ribbon-only-verified).
- `TdxSkinChooserGalleryItem` — a gallery bar item usable on a Ribbon **or** in a classic menu/toolbar. It only
  reports the choice: **apply it in `OnSkinChanged`** (`procedure(Sender: TObject; const ASkinName: string)`).

```dfm
    object scgiSkins: TdxSkinChooserGalleryItem
      Caption = 'Skins'
      Category = 0
      GalleryInMenuOptions.CollapsedInSubmenu = True
      ItemLinks = <>
      OnSkinChanged = scgiSkinsSkinChanged
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.FormCreate(Sender: TObject);
begin
  scgiSkins.SelectedSkinName := dxSkinController1.SkinName;   // highlight the current skin
end;

procedure TMainForm.scgiSkinsSkinChanged(Sender: TObject; const ASkinName: string);
begin
  scgiSkins.SelectedGroupItem.ApplyToRootLookAndFeel;   // = the skin controller's skin for the app
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  scgiSkins->SelectedSkinName = dxSkinController1->SkinName;
}

void __fastcall TMainForm::scgiSkinsSkinChanged(TObject *Sender, const String ASkinName)
{
  scgiSkins->SelectedGroupItem->ApplyToRootLookAndFeel();
}
```

***

| Member | Notes |
|---|---|
| `VisibleLookAndFeelStyles` | Default `[lfsSkin]`; add `lfsFlat`, `lfsStandard`, `lfsUltraFlat`, `lfsNative`, `lfsOffice11` to also offer non-skin styles |
| `GalleryInMenuOptions.CollapsedInSubmenu` | `False` shows the whole gallery inline when linked into a submenu (classic menu "Look and Feel"); `True` = one entry that drops it down |
| `OnPopulate` (`TNotifyEvent`) + `AddSkin(ASkinName, AGroupName)`, `AddSkinsFromFile(AFileName)` (`.skinres`), `PopulateGallery` | Add skins beyond the linked `dxSkin<Name>` units; `PopulateGallery` rebuilds the list (e.g. after `Ribbon.Style` changes) |
| `SelectedSkinName`, `SelectedGroupItem`, `FindSkin(AName, out AItem)` | Current selection |

Skin palettes of the active skin: fill a `TdxBarListItem` in `OnGetData` with
`TdxSkinController.PopulateSkinColorPalettes(AList.Items)` and set `dxSkinController1.SkinPaletteName` in its
`OnClick` (`TdxSkinController` itself: `devexpress-vcl-appearance` skill, which also covers the Skin Editor,
custom skins, DPI, and form styling).

### `TdxRibbonSkinSelector` (Ribbon only, verified)

A composite item: an in-Ribbon skin gallery plus a "Color Palette" drop-down for the active skin's palettes. It
sets the application skin/palette itself (the `TdxSkinController`'s `SkinName`/`SkinPaletteName` follow).
Its link must be in a toolbar **docked in a Ribbon group**; any other toolbar raises
`EdxBarCustomizationException` "You can place a TdxRibbonSkinSelector component only into a Ribbon control".
Only skins whose `dxSkin<Name>` units are linked (or loaded from a `.skinres`) are listed.

`.dfm` — an item of the bar manager, linked from a group's toolbar (`ViewLevels` keeps it large in a narrow Ribbon):

```dfm
    object rssSkins: TdxRibbonSkinSelector
      Caption = 'Skins'
      Category = 0
      Visible = ivAlways
      PaletteChooserOptions.InRibbon.Collapsed = True
      SkinChooserOptions.InRibbon.Collapsed = False
      OnPaletteChanged = rssSkinsPaletteChanged
      OnSkinChanged = rssSkinsSkinChanged
    end
    ...
      ItemLinks = <
        item
          ViewLevels = [ivlLargeIconWithText, ivlSmallIconWithText]
          Visible = True
          ItemName = 'rssSkins'
        end>
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinChooserGallery;

type   // implementation section: exposes a protected option
  TdxRibbonSkinSelectorInRibbonPaletteOptionsAccess = class(TdxRibbonSkinSelectorInRibbonPaletteOptions);

procedure TMainForm.FormCreate(Sender: TObject);
var
  ASelector: TdxRibbonSkinSelector;
begin
  // barSkins: a TdxBar already docked in a Ribbon group; creates the item and its link
  ASelector := TdxRibbonSkinSelector.CreateSkinSelector(barSkins);   // 2nd param: optional .skinres file
  ASelector.Links[0].Index := 0;                                     // first in the group
  // show the current palette's swatch in the Ribbon (protected option)
  TdxRibbonSkinSelectorInRibbonPaletteOptionsAccess(ASelector.PaletteChooserOptions.InRibbon).ShowCurrentPaletteInRibbon := True;
  ASelector.OnSkinChanged := SkinSelectorSkinChanged;
  ASelector.OnPaletteChanged := SkinSelectorPaletteChanged;
  ASelector.SetSkin('WXI');                                         // SetSkin(ASkinName, APaletteName = '')
end;

procedure TMainForm.SkinSelectorSkinChanged(Sender: TObject; const AArgs: TdxRibbonSkinSelectorSkinChangedArgs);
begin
  Caption := 'Skin: ' + AArgs.SkinName;
end;

procedure TMainForm.SkinSelectorPaletteChanged(Sender: TObject; const AArgs: TdxRibbonSkinSelectorPaletteChangedArgs);
begin
  UpdatePaletteDependentColors(AArgs.SkinName, AArgs.PaletteName);   // your code
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) — written by analogy with the Delphi sample.
#include "dxSkinChooserGallery.hpp"
class TInRibbonPaletteOptionsAccess : public TdxRibbonSkinSelectorInRibbonPaletteOptions
{
public:
  __property ShowCurrentPaletteInRibbon;
};

void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  TdxRibbonSkinSelector *ASelector = TdxRibbonSkinSelector::CreateSkinSelector(barSkins);
  ASelector->Links->Items[0]->Index = 0;
  static_cast<TInRibbonPaletteOptionsAccess*>(ASelector->PaletteChooserOptions->InRibbon)->ShowCurrentPaletteInRibbon = true;
  ASelector->OnSkinChanged = SkinSelectorSkinChanged;
  ASelector->OnPaletteChanged = SkinSelectorPaletteChanged;
  ASelector->SetSkin("WXI");
}

void __fastcall TMainForm::SkinSelectorSkinChanged(TObject *Sender, TdxRibbonSkinSelectorSkinChangedArgs* const AArgs)
{
  Caption = "Skin: " + AArgs->SkinName;
}

void __fastcall TMainForm::SkinSelectorPaletteChanged(TObject *Sender, TdxRibbonSkinSelectorPaletteChangedArgs* const AArgs)
{
  UpdatePaletteDependentColors(AArgs->SkinName, AArgs->PaletteName);
}
```

***

| Member | Notes |
|---|---|
| `OnSkinChanged` / `OnPaletteChanged` | `procedure(Sender: TObject; const AArgs: TdxRibbonSkinSelectorSkinChangedArgs)` (`AArgs.SkinName`) / `…PaletteChangedArgs` (`SkinName`, `PaletteName`). Both fire after a user pick **and** after `SetSkin` from code — the place to recolor anything that depends on the skin palette |
| `ActiveSkinName`, `ActivePaletteName`, `SetSkin(ASkinName, APaletteName = '')` | Current choice / apply from code (palette `''` = the skin's default) |
| `SkinChooserOptions.VisibleGroups` (`TdxSkinGroups`, unit `dxSkinNames`, default `[TdxSkinGroup.Vector]`), `VisibleLookAndFeelStyles` (default `[lfsSkin]`) | Which skins/styles are listed |
| `SkinChooserOptions.InRibbon` / `InMenu`, `PaletteChooserOptions.InRibbon` / `InMenu` | Look of each gallery: `Collapsed` (one drop-down button instead of an in-Ribbon gallery), `ColumnCount`, `MinColumnCount`, `ItemSize`, `ShowItemCaption`, `ItemIconSize`; skin `InMenu.SearchBoxVisible`; palette `InRibbon.CollapsedGlyph`. Also `Hint`, `KeyTip`, `ScreenTip`, `Visible` per chooser |
| `OnAddSkin` / `OnAddPalette` (`AArgs.Accepted := False` hides one), `LoadFromFile(.skinres)`, `AddFromFile` | Filter or extend the list |
| `ShowCurrentPaletteInRibbon` (palette `InRibbon` options) | **Protected** — set through a descendant class as above |
