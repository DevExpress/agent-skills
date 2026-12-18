# Color Gallery — DevExpress ExpressBars (VCL)

`TdxRibbonColorGalleryItem` (unit `dxRibbonColorGallery`): a font/highlight color picker for a Ribbon group, submenu,
or Mini Toolbar. Linking rules and other galleries: [ribbon-galleries.md](ribbon-galleries.md).

## When You Need This

- Color gallery item and its current-color bar

## Color Gallery (verified)

A complete color picker (theme colors with tints, standard colors, custom colors). Read the choice in
`OnColorChanged` (`TNotifyEvent`); set `Color` from code to reflect the current selection (e.g. the font
color under the caret).

```dfm
    object cgiFontColor: TdxRibbonColorGalleryItem
      Caption = 'Font Color'
      Category = 0
      Color = clRed
      Theme = rcptTheme1
      OnColorChanged = cgiFontColorColorChanged
    end
```

| Property | Notes |
|---|---|
| `Color` | Selected color (default `clDefault`) |
| `Theme` | `rcptDefault`, `rcptTheme1` .. `rcptTheme5` — palette of the theme-color section |
| `AutoMenuItemColor` | Color of the "Automatic" entry (default `clDefault`) |
| `CustomColors` (`TStrings`), `ShowItemBorders` | Extra colors; tile borders |

Unit `dxRibbonColorGallery`. The item's `Glyph` is not recolored automatically. To show the current color as a
bar under the icon, compose a 32-bit glyph in `OnColorChanged` (and once at startup). **Draw the bar into an
alpha bitmap and make it opaque**: GDI drawing (`Canvas.FillRect` on a `pf32bit` `TBitmap`) leaves alpha = 0, so the
bar is invisible on the button although the icon shows (verified: icon + opaque bar pixels in the resulting glyph).
`Glyph` overrides `ImageIndex`; leave the item's `ImageIndex` at `-1`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGraphics, dxRibbonColorGallery;

procedure TMainForm.UpdateColorGlyph(AItem: TdxRibbonColorGalleryItem; AImages: TCustomImageList; AImageIndex: Integer);
var
  AGlyph, ALine: TcxAlphaBitmap;
  AColor: TColor;
begin
  AGlyph := TcxAlphaBitmap.CreateSize(16, 16, True);      // 32-bit, fully transparent
  try
    AImages.Draw(AGlyph.Canvas, 0, 0, AImageIndex);        // base icon (SVG or PNG list) keeps its alpha
    AColor := AItem.Color;
    if AColor = clDefault then
      AColor := clWindowText;                              // "Automatic"
    if AColor <> clNone then
    begin
      ALine := TcxAlphaBitmap.CreateSize(12, 3);
      try
        ALine.cxCanvas.FillRect(Rect(0, 0, 12, 3), AColor);
        ALine.MakeOpaque;                                   // alpha = 255, otherwise the bar is invisible
        cxBitBlt(AGlyph.Canvas.Handle, ALine.Canvas.Handle, Rect(2, 13, 14, 16), Point(0, 0), SRCCOPY);
      finally
        ALine.Free;
      end;
    end;
    AItem.Glyph.Assign(AGlyph);
  finally
    AGlyph.Free;
  end;
end;

procedure TMainForm.cgiFontColorColorChanged(Sender: TObject);
begin
  UpdateColorGlyph(cgiFontColor, dxBarManager1.ImageOptions.Images, 5);   // 5: the "font color" icon
  ApplyFontColor(cgiFontColor.Color);                                   // your code
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) — written by analogy with the Delphi sample.
#include "cxGraphics.hpp"
#include "dxRibbonColorGallery.hpp"

void __fastcall TMainForm::UpdateColorGlyph(TdxRibbonColorGalleryItem *AItem, TCustomImageList *AImages, int AImageIndex)
{
  std::unique_ptr<TcxAlphaBitmap> AGlyph(new TcxAlphaBitmap(16, 16, true));
  AImages->Draw(AGlyph->Canvas, 0, 0, AImageIndex);
  TColor AColor = AItem->Color;
  if (AColor == clDefault)
    AColor = clWindowText;
  if (AColor != clNone) {
    std::unique_ptr<TcxAlphaBitmap> ALine(new TcxAlphaBitmap(12, 3));
    ALine->cxCanvas->FillRect(Rect(0, 0, 12, 3), AColor);
    ALine->MakeOpaque();
    cxBitBlt(AGlyph->Canvas->Handle, ALine->Canvas->Handle, Rect(2, 13, 14, 16), Point(0, 0), SRCCOPY);
  }
  AItem->Glyph->Assign(AGlyph.get());
}
```

***

On a per-monitor-DPI form, scale the sizes with the form's `ScaleFactor.Apply(16)` and redraw in an override of the
form's protected `ScaleFactorChanged(M, D: Integer)` (call `inherited` first).
