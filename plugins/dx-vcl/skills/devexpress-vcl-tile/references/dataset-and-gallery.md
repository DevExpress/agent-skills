# Dataset-Driven Tiles & Tile Galleries — DevExpress ExpressTileControl (VCL)

All classes are in `dxCustomTileControl` unless noted. Tile content members (`Text1`..`Text4`, `Glyph`, `Style`):
[groups-and-items.md](groups-and-items.md#tile-content-and-appearance).

## When You Need This

- Tiles and frames from a dataset
- A tile gallery
- Gallery synced with an image slider

## Populate from a Dataset

Helper that styles a text block (reused below):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.AssignTileText(ATextBlock: TdxTileControlItemText;
  AAlign: TdxTileItemInnerObjectAlignment; ABackgroundColor, AFontColor: TColor;
  AFontHeight: Integer; const AText: string);
begin
  ATextBlock.Align := AAlign;
  ATextBlock.IndentHorz := 0;
  ATextBlock.IndentVert := 0;
  ATextBlock.Transparent := False;      // show the block's background Color
  ATextBlock.Color := ABackgroundColor;
  ATextBlock.Font.Color := AFontColor;
  ATextBlock.Font.Height := AFontHeight;
  ATextBlock.Value := AText;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::AssignTileText(TdxTileControlItemText *ATextBlock,
  TdxTileItemInnerObjectAlignment AAlign, TColor ABackgroundColor, TColor AFontColor,
  int AFontHeight, const UnicodeString AText)
{
  ATextBlock->Align = AAlign;
  ATextBlock->IndentHorz = 0;
  ATextBlock->IndentVert = 0;
  ATextBlock->Transparent = false;      // show the block's background Color
  ATextBlock->Color = ABackgroundColor;
  ATextBlock->Font->Color = AFontColor;
  ATextBlock->Font->Height = AFontHeight;
  ATextBlock->Value = AText;
}
```

***

One loop that adds a **frame** per record to a live tile (`HouseDetailPage`) **and** a tile per record to a
gallery Tile Control (`Gallery`). Use either half alone as needed.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxGDIPlusClasses, dxSkinsCore;

procedure TForm1.FormCreate(Sender: TObject);
var
  AImage: TdxSmartImage;
  AFrame: TdxTileControlItemFrame;
  ATile: TdxTileControlItem;
  AGroup: TdxTileControlGroup;
  AText1, AText2: string;
begin
  AImage := TdxSmartImage.Create;
  MainTileControl.BeginUpdate;
  Gallery.BeginUpdate;
  try
    AGroup := Gallery.Groups.Add;
    Houses.First;
    while not Houses.Eof do
    begin
      AImage.LoadFromFieldValue(HousesAppearance.Value);   // image from a BLOB field
      AText1 := IntToStr(HousesBeds.Value) + ' Beds';
      AText2 := CurrToStrF(HousesPrice.Value, ffCurrency, 0);
      // live-tile frame
      AFrame := HouseDetailPage.Frames.Add;
      AFrame.ParentStyle := False;                           // don't use the tile's empty background
      AFrame.Style.Texture := AImage;
      AFrame.Style.Stretch := smNoResize;
      AssignTileText(AFrame.Text1, oaTopRight, clWebLimeGreen, clWhite, -18, AText1);
      AssignTileText(AFrame.Text2, oaBottomLeft, clWebLimeGreen, clWhite, -18, AText2);
      // gallery tile
      ATile := Gallery.CreateItem(tcisLarge, AGroup);
      ATile.Style.Texture := AImage;
      ATile.Style.Stretch := smNoResize;
      AssignTileText(ATile.Text1, oaTopRight, clWebLimeGreen, clWhite, -18, AText1);
      ATile.OnClick := GalleryTileClick;
      Houses.Next;
    end;
  finally
    Gallery.EndUpdate;
    MainTileControl.EndUpdate;
    AImage.Free;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxGDIPlusClasses.hpp"
#include "dxSkinsCore.hpp"
#include <memory>

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  TdxSmartImage *AImage = new TdxSmartImage();
  MainTileControl->BeginUpdate();
  Gallery->BeginUpdate();
  try {
    TdxTileControlGroup *AGroup = Gallery->Groups->Add();
    Houses->First();
    while (!Houses->Eof) {
      std::unique_ptr<TStream> AStream(Houses->CreateBlobStream(HousesAppearance, bmRead));
      AImage->LoadFromStream(AStream.get());                 // image from a BLOB field
      UnicodeString AText1 = IntToStr(HousesBeds->Value) + " Beds";
      UnicodeString AText2 = CurrToStrF(HousesPrice->Value, ffCurrency, 0);
      // live-tile frame
      TdxTileControlItemFrame *AFrame = HouseDetailPage->Frames->Add();
      AFrame->ParentStyle = false;                           // don't use the tile's empty background
      AFrame->Style->Texture = AImage;
      AFrame->Style->Stretch = smNoResize;
      AssignTileText(AFrame->Text1, oaTopRight, (TColor)clWebLimeGreen, clWhite, -18, AText1);
      AssignTileText(AFrame->Text2, oaBottomLeft, (TColor)clWebLimeGreen, clWhite, -18, AText2);
      // gallery tile
      TdxTileControlItem *ATile = Gallery->CreateItem(tcisLarge, AGroup);
      ATile->Style->Texture = AImage;
      ATile->Style->Stretch = smNoResize;
      AssignTileText(ATile->Text1, oaTopRight, (TColor)clWebLimeGreen, clWhite, -18, AText1);
      ATile->OnClick = GalleryTileClick;
      Houses->Next();
    }
  }
  __finally {
    Gallery->EndUpdate();
    MainTileControl->EndUpdate();
    delete AImage;
  }
}
```

***

### Tile gallery / list-box-style Tile Control

A second `TdxTileControl` (on a form or detail-page frame) configured as a scrollable column:
`Align := alLeft`, `AutoSize := True` (the width follows the tile column), `BorderStyle := cxcbsDefault`;
`OptionsView.GroupLayout := TdxTileControlGroupLayout.glVertical`, `GroupMaxRowCount := 1024`, and **one tile per
row**: either `GroupBlockMaxColumnCount := 1` with `tcisRegular` tiles, or the default block of 2 columns with
`tcisLarge` tiles (a large tile spans both). Regular tiles in the default block show two per row. Then
`IndentHorz`/`IndentVert := 8`, `ItemWidth`/`ItemHeight`; `OptionsBehavior.ItemMoving := False` (and
`GroupMoving := False`) to stop accidental rearranging, `ItemCheckMode := tcicmNone`. Layout model and the
verified `.dfm`: [layout-and-behavior.md](layout-and-behavior.md#group-layout-blocks-rows-and-columns).

### Sync a gallery with other controls

Select the gallery tile that matches the live tile's current frame (in the live tile's `OnActivateDetail`),
and drive another control from a gallery click (`Index` = position in the control's `Items`):

# [Delphi](#tab/tabid-delphi)
```delphi
// in HouseDetailPage.OnActivateDetail (Sender: TdxTileControlItem)
Gallery.Groups[0].Items[Sender.ActiveFrameIndex].MakeVisible;
Gallery.Groups[0].Items[Sender.ActiveFrameIndex].Click;

procedure TForm1.GalleryTileClick(Sender: TdxTileControlItem);
begin
  if Slider.ItemIndex <> Sender.Index then   // Slider: TdxImageSlider (unit dxImageSlider)
    Slider.GoToImage(Sender.Index);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// in HouseDetailPage->OnActivateDetail (TdxTileControlItem *Sender)
Gallery->Groups->Items[0]->Items[Sender->ActiveFrameIndex]->MakeVisible();
Gallery->Groups->Items[0]->Items[Sender->ActiveFrameIndex]->Click();

void __fastcall TForm1::GalleryTileClick(TdxTileControlItem *Sender)
{
  if (Slider->ItemIndex != Sender->Index)    // Slider: TdxImageSlider (dxImageSlider.hpp)
    Slider->GoToImage(Sender->Index);
}
```

***

The reverse direction (slider `OnChange` → `Gallery.Items[Slider.ItemIndex].MakeVisible` / `.Click`) uses the
same calls. Slider setup (ExpressEditors, unit `dxImageSlider`): `Images` takes a `TcxImageCollection` (unit
`cxGraphics`; `Items.Add.Picture`), `ItemIndex` = shown image, `GoToImage(Index)` animates to it, `OnChange`
(`TNotifyEvent`) fires on sliding, `TransitionEffect` = `isteNone`/`isteFade`/`isteSlide`/`isteSegmentedFade`/
`isteRandomSegmentedFade`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxImageSlider, cxGraphics;

cxImageCollection1.Items.Add.Picture.LoadFromFile('house1.png');
Slider.Images := cxImageCollection1;
Slider.TransitionEffect := isteSlide;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxImageSlider.hpp"
#include "cxGraphics.hpp"

cxImageCollection1->Items->Add()->Picture->LoadFromFile("house1.png");
Slider->Images = cxImageCollection1;
Slider->TransitionEffect = isteSlide;
```

***
