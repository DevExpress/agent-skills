# Galleries, Sliders & Visual Utilities — DevExpress ExpressEditors (VCL)

Gallery and image slider controls, range control, and spin buttons. UI adorners (badges/guides) →
[ui-adorners.md](ui-adorners.md); callout popup, screen tips, and hint styles → [callout-and-hints.md](callout-and-hints.md).

## When You Need This

- `TdxGalleryControl`, `TdxImageSlider`, `TdxRangeControl`, `TcxSpinButton`

## Other Components

| Component / function | Unit | Purpose |
|---|---|---|
| `TdxColorGallery` | `dxColorGallery` | Color palette gallery (`TdxColorEdit` hosts it in a drop-down) |

## TdxGalleryControl (unit `dxGalleryControl`)

Groups (`Gallery.Groups`) contain items (`Group.Items`); `Images` supplies item images (e.g. a `TcxImageList`).
Key options: `OptionsView.ColumnCount`/`ColumnAutoWidth`, `OptionsBehavior.ItemCheckMode` (`icmMultiple` for
multi-select; enum in unit `dxGallery`), `OnItemClick(Sender, AItem)`; `Controller.DragCopy` copies (instead of moves) dragged items.
(The control-level `ColumnCount`/`ItemCheckMode`/... properties are deprecated — use `OptionsView`/`OptionsBehavior`.)

| Member | Description |
|---|---|
| Item `Caption`, `Description`, `Hint`, `Glyph` (`TdxSmartGlyph`), `ImageIndex`, `Tag`, `Checked` | Item content; `Glyph` holds its own image (`AItem.Glyph.Assign(ASmartGlyph)`; `TdxSmartGlyph.Resize(W, H)` scales a photo) |
| `OptionsBehavior.ItemCheckMode` | `icmNone` (default), `icmSingleCheck`, `icmSingleRadio`, `icmMultiple` (`TdxGalleryItemCheckMode`, unit `dxGallery`) |
| `OptionsBehavior.ItemMultiSelectKind` / `ItemShowHint` | `imskGallery` (default) or `imskListView` (Ctrl/Shift like a list view) / show item `Hint`s |
| `OptionsView.Item.Text.Position` / `.AlignHorz` / `.AlignVert` | Caption placement relative to the image: `posNone` (default), `posLeft`, `posRight`, `posTop`, `posBottom` (`TcxPosition`, unit `cxClasses`); `TAlignment`; `vaTop`/`vaBottom`/`vaCenter` |
| `MakeItemVisible(AItem)` | Scroll to an item |
| `DragMode := dmAutomatic` + `OnDragOver` | Drag items to reorder; the source is a `TdxGalleryControlDragObject` (`SelectedItems`), the drop target is `Controller.DropTargetInfo.TargetObject` (a group or an item) |

`.dfm`: `OptionsBehavior.ItemCheckMode = icmSingleCheck`, `OptionsView.Item.Text.Position = posBottom`,
`OnItemClick = GalleryControlItemClick`. Groups and items are usually added in code. To show details next to the
clicked item, see [TdxCalloutPopup](callout-and-hints.md#tdxcalloutpopup-unit-dxcalloutpopup).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxGalleryControl;
var
  AGroup: TdxGalleryControlGroup;
  AItem: TdxGalleryControlItem;
  AChecked: TList;
  I: Integer;
begin
  dxGalleryControl1.Images := ilImages;
  dxGalleryControl1.BeginUpdate;
  try
    AGroup := dxGalleryControl1.Gallery.Groups.Add;
    AGroup.Caption := 'Align';
    AItem := AGroup.Items.Add;
    AItem.Caption := 'Top';
    AItem.ImageIndex := 0;
  finally
    dxGalleryControl1.EndUpdate;
  end;
  // Copy checked items into another gallery
  AChecked := TList.Create;
  try
    dxGalleryControl1.Gallery.GetCheckedItems(AChecked);
    for I := 0 to AChecked.Count - 1 do
      gcDestination.Gallery.Groups[0].Items.Add.Assign(AChecked[I]);
  finally
    AChecked.Free;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxGalleryControl.hpp"
#pragma link "dxGalleryControl"
dxGalleryControl1->Images = ilImages;
dxGalleryControl1->BeginUpdate();
try
{
  TdxGalleryControlGroup *AGroup = dxGalleryControl1->Gallery->Groups->Add();
  AGroup->Caption = "Align";
  TdxGalleryControlItem *AItem = AGroup->Items->Add();
  AItem->Caption = "Top";
  AItem->ImageIndex = 0;
}
__finally
{
  dxGalleryControl1->EndUpdate();
}
TList *AChecked = new TList();
try
{
  dxGalleryControl1->Gallery->GetCheckedItems(AChecked);
  for (int i = 0; i < AChecked->Count; i++)
    gcDestination->Gallery->Groups->Groups[0]->Items->Add()->Assign((TPersistent*)AChecked->Items[i]);
}
__finally
{
  delete AChecked;
}
```
***

---

## TdxImageSlider (unit `dxImageSlider`)

Shows images from a `TcxImageCollection` (unit `cxGraphics`) assigned to `Images` (type `TcxImageCollection`, so
a `TcxImageList` cannot be assigned); the user flips images with
built-in buttons. `ItemIndex` = current image; `GoToImage(Index)`, `GoToNextImage`/`GoToPrevImage`;
`TransitionEffect` (`isteNone`, `isteFade`, `isteSlide`, `isteSegmentedFade`, `isteRandomSegmentedFade`),
`AnimationTime`, `ImageFitMode` (`TcxImageFitMode` in `cxGraphics`: `ifmNormal`, `ifmStretch`,
`ifmProportionalStretch`, `ifmFit`, `ifmFill`), `ScrollMode`, `PreviewOptions` (thumbnails); `OnChange` fires when the image changes.
Each `TcxImageCollectionItem` holds one image in `Picture` (`TPicture`).

**`.dfm`**: `TdxImageSlider` does **not** publish `TabOrder`. Writing it fails form loading with
`Property TabOrder does not exist`. Write only `Left`/`Top`/`Width`/`Height` (or `Align`), `Images = cxImageCollection1`
and the properties above. Put the `TcxImageCollection` in the `.dfm` as an empty component block
(`object cxImageCollection1: TcxImageCollection` … `end`). Never hand-write `Picture.Data` binary; fill the
items in code.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGraphics, dxImageSlider;
cxImageCollection1.Items.Add.Picture.LoadFromFile('Plan1.png');  // populate the collection
dxImageSlider1.Images := cxImageCollection1;
if dxImageSlider1.ItemIndex <> 0 then
  dxImageSlider1.GoToImage(0);
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxGraphics.hpp"
#include "dxImageSlider.hpp"
#pragma link "dxImageSlider"
cxImageCollection1->Items->Add()->Picture->LoadFromFile("Plan1.png");
dxImageSlider1->Images = cxImageCollection1;
if (dxImageSlider1->ItemIndex != 0)
  dxImageSlider1->GoToImage(0);
```
***

### Show a `TcxImageList`'s images in the slider (and a gallery)

`TdxGalleryControl.Images` accepts the image list directly; the slider needs a copy of each image in a
`TcxImageCollection`. Copy with the standard `TCustomImageList.GetBitmap`. Use a new bitmap per image, because
`GetBitmap` draws over the bitmap's previous content. Image-list images are icon-sized, so set `ImageFitMode` to
scale them up.

# [Delphi](#tab/tabid-delphi)
```delphi
uses Vcl.Graphics, cxGraphics, dxGalleryControl, dxImageSlider;

procedure TForm2.FormCreate(Sender: TObject);
var
  ABitmap: TBitmap;
  AGroup: TdxGalleryControlGroup;
  I: Integer;
begin
  // Gallery: one item per image-list image
  dxGalleryControl1.Images := cxImageList1;
  dxGalleryControl1.BeginUpdate;
  try
    AGroup := dxGalleryControl1.Gallery.Groups.Add;
    for I := 0 to cxImageList1.Count - 1 do
      AGroup.Items.Add.ImageIndex := I;
  finally
    dxGalleryControl1.EndUpdate;
  end;
  // Slider: copy every image-list image into the image collection
  cxImageCollection1.Items.Clear;
  for I := 0 to cxImageList1.Count - 1 do
  begin
    ABitmap := TBitmap.Create;
    try
      cxImageList1.GetBitmap(I, ABitmap);
      cxImageCollection1.Items.Add.Picture.Assign(ABitmap);  // the item keeps its own copy
    finally
      ABitmap.Free;
    end;
  end;
  dxImageSlider1.Images := cxImageCollection1;
  dxImageSlider1.ImageFitMode := ifmProportionalStretch;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxGraphics.hpp"
#include "dxGalleryControl.hpp"
#include "dxImageSlider.hpp"
#pragma link "dxGalleryControl"
#pragma link "dxImageSlider"

void __fastcall TForm2::FormCreate(TObject *Sender)
{
  dxGalleryControl1->Images = cxImageList1;
  dxGalleryControl1->BeginUpdate();
  try
  {
    TdxGalleryControlGroup *AGroup = dxGalleryControl1->Gallery->Groups->Add();
    for (int I = 0; I < cxImageList1->Count; I++)
      AGroup->Items->Add()->ImageIndex = I;
  }
  __finally
  {
    dxGalleryControl1->EndUpdate();
  }
  cxImageCollection1->Items->Clear();
  for (int I = 0; I < cxImageList1->Count; I++)
  {
    TBitmap *ABitmap = new TBitmap();
    try
    {
      cxImageList1->GetBitmap(I, ABitmap);
      cxImageCollection1->Items->Add()->Picture->Assign(ABitmap);
    }
    __finally
    {
      delete ABitmap;
    }
  }
  dxImageSlider1->Images = cxImageCollection1;
  dxImageSlider1->ImageFitMode = ifmProportionalStretch;
}
```
***

---

## TdxRangeControl (unit `dxRangeControl`)

The control is unusable until a data range model is assigned via `ClientPropertiesClass`:
`TdxRangeControlNumericClientProperties` (`ClientProperties.RangeValueType`), `TdxRangeControlDateTimeClientProperties`
(`ClientProperties.Scale`), `TdxRangeControlDateTimeHeaderClientProperties` (`ClientProperties.Scales`), or —
automatically — the Scheduler model when `Client` is a `TcxScheduler`. Common: `ClientProperties.MinValue`/
`MaxValue` (`ScaleInterval` requires a cast to the concrete class, e.g.
`(dxRangeControl1.ClientProperties as TdxRangeControlNumericClientProperties).ScaleInterval`), `SelectedRangeMinValue`/`SelectedRangeMaxValue`, `VisibleRangeMinValue`/`MaxValue`,
`OnSelectedRangeChanged`, `ShowRuler`, `ShowZoomScrollBar`, `Animation`.

In the `.dfm` the model is `ClientPropertiesClassName` followed by `ClientProperties.*` lines. Date-time models store
dates as `<n>d` values. Scales of the header model are switched on with `ClientProperties.Scales.<Unit>.Visible`
(`Day`, `Week`, `Month`, `Quarter`, `Year`, ...) and `.Active` (the unit used for selection) (verified):

```dfm
object dxRangeControl1: TdxRangeControl
  Left = 16
  Top = 16
  Width = 500
  Height = 120
  ClientPropertiesClassName = 'TdxRangeControlNumericClientProperties'
  ClientProperties.MaxValue = 10
  ClientProperties.MinValue = 0
  ClientProperties.ScaleInterval = 1
  OnDrawContent = dxRangeControl1DrawContent
end
```

`TdxRangeControlDateTimeHeaderClientProperties`: `Scales.GetScale(rcduDay).Visible := True` (`TdxRangeControlDateTimeScaleUnit`:
`rcduSecond`..`rcduYear`), `AutoFormatScaleCaptions`. In code set dates such as `ClientProperties.MinValue := Date - 5`.

**Chart content**: the control draws only the ruler; paint your data in `OnDrawContent(Sender: TdxCustomRangeControl;
ACanvas: TcxCanvas; AViewInfo: TdxRangeControlCustomClientViewInfo; var AHandled: Boolean)`. Paint into
`AViewInfo.Content.Bounds`, map a value to an X coordinate with `Sender.GetPositionFromValue(AValue)`, skip values
outside `Sender.VisibleRangeMinValue`..`VisibleRangeMaxValue`, and call `ContentChanged` to repaint after the data changes:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.dxRangeControl1DrawContent(Sender: TdxCustomRangeControl; ACanvas: TcxCanvas;
  AViewInfo: TdxRangeControlCustomClientViewInfo; var AHandled: Boolean);
var
  R: TRect;
  I, X: Integer;
begin
  R := AViewInfo.Content.Bounds;
  for I := 0 to High(FValues) do                      // FValues: array of Integer (0..100), one per X = I
  begin
    X := Sender.GetPositionFromValue(I);
    ACanvas.FillRect(Rect(X - 2, R.Bottom - FValues[I] * R.Height div 100, X + 2, R.Bottom), clSkyBlue);
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::dxRangeControl1DrawContent(TdxCustomRangeControl *Sender, TcxCanvas *ACanvas,
  TdxRangeControlCustomClientViewInfo *AViewInfo, bool &AHandled)
{
  TRect R = AViewInfo->Content->Bounds;
  for (int I = 0; I < FValues.Length; I++)
  {
    int X = Sender->GetPositionFromValue(I);
    ACanvas->FillRect(Rect(X - 2, R.Bottom - FValues[I] * R.Height() / 100, X + 2, R.Bottom), clSkyBlue);
  }
}
```
***

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRangeControl;
dxRangeControl1.ClientPropertiesClass := TdxRangeControlNumericClientProperties;
dxRangeControl1.ClientProperties.MinValue := 0;
dxRangeControl1.ClientProperties.MaxValue := 100;
dxRangeControl1.SelectedRangeMinValue := 20;
dxRangeControl1.SelectedRangeMaxValue := 60;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxRangeControl.hpp"
#pragma link "dxRangeControl"
dxRangeControl1->ClientPropertiesClass = __classid(TdxRangeControlNumericClientProperties);
dxRangeControl1->ClientProperties->MinValue = 0;
dxRangeControl1->ClientProperties->MaxValue = 100;
dxRangeControl1->SelectedRangeMinValue = 20;
dxRangeControl1->SelectedRangeMaxValue = 60;
```
***

---

## TcxSpinButton with another editor

Assign the editor to `Associate` (the spin button docks next to it and drives its value); configure steps via
`Properties.Increment`/`LargeIncrement` and `Properties.SpinButtons.ShowFastButtons` (fast buttons use
`LargeIncrement`). Example: a `TcxComboBox` listing 10, 20, 30… + spin button with `Increment = 1`, `LargeIncrement = 5`.

## Troubleshooting

- **Range control shows nothing**: assign `ClientPropertiesClass` (or a `Client`).
- **Image slider empty**: `Images` must be a `TcxImageCollection` (not a `TcxImageList`) with items — copy an image list's images as shown in [Show a `TcxImageList`'s images in the slider](#show-a-tcximagelists-images-in-the-slider-and-a-gallery).
- **`Error reading dxImageSlider1.TabOrder: Property TabOrder does not exist`**: remove the `TabOrder` line — the slider does not publish it.
