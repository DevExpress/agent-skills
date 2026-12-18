# Loading Icons at Run Time — Resources, Files, and Image Lists in Code

Use this when you need to:
- pick or change icons at run time, or give icons to components you create in code;
- compile Icon Library SVGs into the executable as resources and load them;
- fill a `TcxImageList` in code, or load a single glyph;
- load a user-supplied image file.

For icons known at design time, the `.dfm` route ([design-time-dfm.md](design-time-dfm.md)) is simpler: no `.rc`
file, no build step. Never load icons from the Icon Library folder at run time — it does not exist on end-user
machines.

## Icons as Resources

1. Copy the chosen `.svg` files (from `find-icon.ps1` output) into the project, e.g. an `Icons\` folder.
2. Write a resource script — one `RCDATA` entry per icon (paths relative to the `.rc`; `/` or `\` both work):

   ```
   ICON_SAVE    RCDATA "Icons/Save.svg"
   ICON_REFRESH RCDATA "Icons/Refresh.svg"
   ```

3. Compile it **before building** — `dcc32` does not compile `.rc` files (`E1026 File not found: 'Icons.res'`):

   ```powershell
   # in the .rc folder; writes Icons.res. <RAD Studio> = e.g. C:\Program Files (x86)\Embarcadero\Studio\37.0
   & "<RAD Studio>\bin\brcc32.exe" Icons.rc
   ```

   Rerun it whenever an icon or the `.rc` changes; keep `Icons.rc`, `Icons\*.svg`, and `Icons.res` in the project.
4. Link the `.res`: Delphi `{$R Icons.res}` in the form unit (after `{$R *.dfm}`); C++Builder
   `#pragma resource "Icons.res"` in the form `.cpp`.

### Load into an Image List (verified)

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, cxGraphics, cxImageList, dxGDIPlusClasses;

procedure TMyForm.LoadIcons;
var
  AImage: TdxSmartImage;
begin
  // Way 1: one call per icon; returns the new index
  FSaveIndex := ilIcons.AddImageFromResource(HInstance, 'ICON_SAVE', RT_RCDATA);
  // Way 2: through a TdxSmartImage (also works for streams/blob fields)
  AImage := TdxSmartImage.Create;
  try
    AImage.LoadFromResource(HInstance, 'ICON_REFRESH', RT_RCDATA);
    FRefreshIndex := ilIcons.Add(AImage);  // the list copies the image and keeps it as SVG
  finally
    AImage.Free;
  end;
  dxBarManager1.ImageOptions.Images := ilIcons;
  btnSave.LargeImageIndex := FSaveIndex;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGraphics.hpp"
#include "cxImageList.hpp"
#include "dxGDIPlusClasses.hpp"
#pragma link "cxGraphics"
#pragma link "cxImageList"
#pragma link "dxGDIPlusClasses"
#pragma resource "Icons.res"

void __fastcall TMyForm::LoadIcons()
{
  // Way 1: one call per icon; returns the new index
  FSaveIndex = ilIcons->AddImageFromResource(reinterpret_cast<THandle>(HInstance), "ICON_SAVE", RT_RCDATA);
  // Way 2: through a TdxSmartImage
  TdxSmartImage *AImage = new TdxSmartImage();
  try
  {
    AImage->LoadFromResource(reinterpret_cast<THandle>(HInstance), "ICON_REFRESH", RT_RCDATA);
    FRefreshIndex = ilIcons->Add(AImage);  // the list copies the image and keeps it as SVG
  }
  __finally
  {
    delete AImage;
  }
  dxBarManager1->ImageOptions->Images = ilIcons;
  btnSave->LargeImageIndex = FSaveIndex;
}
```

***

Images in a list take the list's `Width`/`Height` (SVG scales without loss). Appending to a list that already has
`.dfm` items keeps their indexes.

### Load a Single Glyph (verified)

```delphi
btnRefresh.OptionsImage.Glyph.LoadFromResource(HInstance, 'ICON_REFRESH', RT_RCDATA);
btnRefresh.OptionsImage.Glyph.SourceWidth := 16;   // library SVGs are 32x32; draw at 16x16 (DPI-scaled)
btnRefresh.OptionsImage.Glyph.SourceHeight := 16;
```

```cpp
btnRefresh->OptionsImage->Glyph->LoadFromResource(reinterpret_cast<THandle>(HInstance), "ICON_REFRESH", RT_RCDATA);
btnRefresh->OptionsImage->Glyph->SourceWidth = 16;
btnRefresh->OptionsImage->Glyph->SourceHeight = 16;
```

The same works for any `TdxSmartGlyph` property (`TdxBarItem.Glyph`/`LargeGlyph`, `TdxRibbon.ApplicationButton.Glyph`,
layout `CaptionOptions.Glyph`, ...). Skip `SourceWidth`/`SourceHeight` where the control sizes the glyph itself
(Ribbon large items, application button).

## Files (User-Supplied Images Only)

```delphi
AGlyph := TdxSmartGlyph.Create;
try
  AGlyph.LoadFromFile(AFileName);      // .svg, .png, .bmp, .jpg, .gif, .tif, .emf, .wmf
  AIndex := ilIcons.Add(AGlyph);
finally
  AGlyph.Free;
end;
```

```cpp
TdxSmartGlyph *AGlyph = new TdxSmartGlyph();
try
{
  AGlyph->LoadFromFile(AFileName);
  AIndex = ilIcons->Add(AGlyph);
}
__finally
{
  delete AGlyph;
}
```

## Creating an Image List in Code

```delphi
ilIcons := TcxImageList.Create(Self);   // owner frees it
ilIcons.SetSize(16, 16);                 // SVG images scale to this size
```

```cpp
ilIcons = new TcxImageList(this);
ilIcons->SetSize(16, 16);
```

Then fill it as above and assign it before setting any `ImageIndex`.
