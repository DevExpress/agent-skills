# Image Editor (TcxImage / TcxDBImage) — DevExpress ExpressEditors (VCL)

`TcxImage` (unit `cxImage`) shows, zooms, and scrolls a picture; `TcxDBImage` (unit `cxDBEdit`) binds it to a
BLOB field.

## When You Need This

- `TcxImage`/`TcxDBImage`: fit, zoom, centering, BLOB binding

## TcxImage (unit `cxImage`)

The image is the `Picture` (`TPicture`) property; load from code via `Picture.LoadFromFile`.
`LoadFromFile`/`SaveToFile` (no parameters) show Open/Save dialogs.

| Member | On | Description |
|---|---|---|
| `Picture` | editor (from `TcxCustomImage`) | Image container (`TPicture`) |
| `LoadFromFile` / `SaveToFile` | editor | Show the Open / Save As dialog (no parameters); load from code via `Picture.LoadFromFile` |
| `Properties.FitMode` | `TcxImageProperties` | `ifmNormal`, `ifmStretch`, `ifmProportionalStretch`, `ifmFit` (default), `ifmFill` (`TcxImageFitMode`, unit `cxGraphics`) |
| `Properties.Proportional` / `.Stretch` | `TcxImageProperties` | Legacy aliases of `FitMode` (not stored; older `.dfm` files still contain them and load). Write `FitMode` instead |
| `Properties.Center` (default `True`) | `TcxImageProperties` | Center the picture in the editor (see [Zoom, center, and scroll](#zoom-center-and-scroll)) |
| `Properties.GraphicClass` / `.GraphicClassName = 'TdxSmartImage'` | `TcxImageProperties` | Graphic container class; the `.dfm` form is required for PNG/JPEG/SVG data (unit `dxGDIPlusClasses`) |
| `Properties.PopupMenuLayout` | `TcxImageProperties` | Run-time context menu: `MenuItems` set of `pmiCut`, `pmiCopy`, `pmiPaste`, `pmiDelete`, `pmiLoad`, `pmiWebCam`, `pmiSave`, `pmiEdit`, `pmiCustom` (`[]` = no menu); `CustomMenuItemCaption` / `CustomMenuItemGlyph` |
| `ZoomingOptions.ZoomPercent` (default 100) / `.ShowZoomTrackBar` / `.MinZoom` (0) / `.MaxZoom` (500) | editor | Zoom (only with `FitMode = ifmNormal`; Ctrl+wheel zooms at run time) and the built-in zoom slider |
| `Properties.OnCustomClick` / `OnAssignPicture(Sender; const Picture: TPicture)` / `OnChange` | `TcxImageProperties` | The `pmiCustom` item was clicked / a picture was loaded or pasted / the image changed |
| `Properties.ReadOnly`, `Properties.ShowFocusRect` | `TcxImageProperties` | Block load/paste/delete; focus rectangle |
| `Transparent` | editor | Transparent background (shows the parent) |
| `Style.HotTrack` (default `True`) | `TcxEditStyle` | `False` = no hot-tracked border/background when the mouse is over the editor |

Verified `.dfm`:

```dfm
object cxImage1: TcxImage
  Left = 16
  Top = 16
  Properties.FitMode = ifmNormal
  Properties.GraphicClassName = 'TdxSmartImage'
  Properties.PopupMenuLayout.CustomMenuItemCaption = 'About...'
  Properties.PopupMenuLayout.MenuItems = [pmiCopy, pmiPaste, pmiLoad, pmiSave, pmiCustom]
  Properties.OnCustomClick = cxImage1PropertiesCustomClick
  Style.HotTrack = False
  TabOrder = 0
  Transparent = True
  ZoomingOptions.ShowZoomTrackBar = True
  Height = 200
  Width = 300
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxImage;
FImage := TcxImage.Create(Self);
FImage.Parent := Self;
FImage.Picture.LoadFromFile('logo.png');
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxImage.hpp"
#pragma link "cxImage"
FImage = new TcxImage(this);
FImage->Parent = this;
FImage->Picture->LoadFromFile("logo.png");
```
***

### Zoom, Center, and Scroll

`TcxImage` has no `CenterImage` method. With `FitMode = ifmNormal`:

- **`Properties.Center = True`** (default): the picture is always drawn centered — also when the zoomed picture is
  larger than the editor (its edges are clipped). The editor shows **no scroll bars** in this mode.
- **`Properties.Center = False`**: the zoomed picture can be scrolled (scroll bars, panning). A new `Picture` resets
  the scroll position to the top-left corner; a zoom change keeps the visible center.

To scroll a zoomed picture to its center (`Center = False`), use the editor's `IdxScrollingControl` interface and
`TdxScrollHelper` (both unit `cxControls`) — call it after the picture and zoom are set, and only once the form is
shown (before that the editor's client size is 0×0 and the result is wrong; from `OnShow`, queue the call with
`TThread.ForceQueue(nil, procedure begin CenterImage(Image1) end)`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxControls, cxImage;

procedure CenterImage(AImage: TcxImage);
var
  AScroll: IdxScrollingControl;
  AContent, AClient: TSize;
begin
  AScroll := AImage as IdxScrollingControl;
  AContent := AScroll.GetContentSize;               // zoomed picture size
  AClient := TdxScrollHelper.GetClientSize(AScroll);
  TdxScrollHelper.SetPos(AScroll, (AContent.cx - AClient.cx) div 2, (AContent.cy - AClient.cy) div 2);
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"
#include "cxImage.hpp"

void CenterImage(TcxImage *AImage)
{
  _di_IdxScrollingControl AScroll;
  if (!Supports(AImage, __uuidof(IdxScrollingControl), &AScroll))
    return;
  TSize AContent = AScroll->GetContentSize();
  TSize AClient = TdxScrollHelper::GetClientSize(AScroll);
  TdxScrollHelper::SetPos(AScroll, (AContent.cx - AClient.cx) / 2, (AContent.cy - AClient.cy) / 2);
}
```
***

`AScroll.GetLeftPos` / `GetTopPos` read the current scroll offset. With `Center = True` the call has no effect.

### Customize the image context menu

```delphi
var
  AMenuLayout: TcxPopupMenuLayout;
begin
  AMenuLayout := cxImage1.Properties.PopupMenuLayout;
  AMenuLayout.MenuItems := AMenuLayout.MenuItems - [pmiWebCam]; // Removes the "Assign from Camera..." item
  AMenuLayout.MenuItems := AMenuLayout.MenuItems + [pmiCustom]; // Adds a custom menu item at the bottom
  AMenuLayout.CustomMenuItemCaption := 'Custom Menu Item';
end;
```

```cpp
  TcxPopupMenuLayout *AMenuLayout;
  // ...
  AMenuLayout = cxImage1->Properties->PopupMenuLayout;
  // Redefines all available menu items
  AMenuLayout->MenuItems = TcxPopupMenuItems() << pmiCut << pmiCopy << pmiPaste << pmiDelete << pmiLoad << pmiSave << pmiEdit << pmiCustom;
  AMenuLayout->CustomMenuItemCaption = "Custom Menu Item";
```

---

## Data-Bound Image: TcxDBImage (units `cxDBEdit`, image support units)

`TcxDBImage` is the data-aware image editor. The following examples bind it to a BLOB field
and load an image into that field.

### Bind to a data field

```delphi
uses
  dxGDIPlusClasses;  // Declares the TdxSmartImage class
// ...
var
  AFieldDef: TFieldDef;
begin
  if dxMemData1.Active then
    dxMemData1.Close;
  AFieldDef := dxMemData1.FieldDefs.AddFieldDef;
  AFieldDef.Name := 'MyImageField';
  AFieldDef.DataType := ftBlob;
  AFieldDef.CreateField(dxMemData1);
  DataSource1.DataSet := dxMemData1;
  DataSource1.Enabled := True;
  cxDBImage1.DataBinding.DataSource := DataSource1;
  cxDBImage1.DataBinding.DataField := 'MyImageField';
  cxDBImage1.Properties.GraphicClass := TdxSmartImage;  // Selects the universal container
  dxMemData1.Open;
end;
```

```cpp
#include "dxGDIPlusClasses.hpp"  // Declares the TdxSmartImage class
// ...
  TFieldDef *AFieldDef;
  // ...
  if(dxMemData1->Active) { dxMemData1->Close(); }
  AFieldDef = dxMemData1->FieldDefs->AddFieldDef();
  AFieldDef->Name = "MyImageField";
  AFieldDef->DataType = ftBlob;
  AFieldDef->CreateField(dxMemData1);
  DataSource1->DataSet = dxMemData1;
  DataSource1->Enabled = true;
  cxDBImage1->DataBinding->DataSource = DataSource1;
  cxDBImage1->DataBinding->DataField = "MyImageField";
  cxDBImage1->Properties->GraphicClass = __classid(TdxSmartImage);  // Selects the universal container
  dxMemData1->Open();
```

### Load an image into the bound field (adapted from the docs)

```delphi
var
  ADataBinding: TcxDBEditDataBinding;
  AField: TBlobField;
begin
  ADataBinding := cxDBImage1.DataBinding;
  if not dxOpenPictureDialog1.Execute(Handle) or not ADataBinding.CanModify then Exit;
  dxMemData1.DisableControls;
  try
    dxMemData1.Append;
    AField := ADataBinding.Field as TBlobField;
    AField.LoadFromFile(dxOpenPictureDialog1.FileName);
    dxMemData1.Post;
  finally
    dxMemData1.EnableControls;
  end;
end;
```

```cpp
  TcxDBEditDataBinding *ADataBinding;
  TBlobField *AField;
  // ...
  ADataBinding = cxDBImage1->DataBinding;
  if (!dxOpenPictureDialog1->Execute(Handle) || !ADataBinding->CanModify()) return;
  dxMemData1->DisableControls();
  try
  {
    dxMemData1->Append();
    AField = dynamic_cast<TBlobField*>(ADataBinding->Field);
    AField->LoadFromFile(dxOpenPictureDialog1->FileName);
    dxMemData1->Post();
  }
  __finally
  {
    dxMemData1->EnableControls();
  }
```

## Troubleshooting

- **Image not shown**: assign `Picture` (e.g. `Picture.LoadFromFile`), or bind `DataBinding.DataSource`/`DataField` for `TcxDBImage`.
- **`TcxDBImage` shows nothing, no error raised**: both `DataBinding.DataSource` and `DataBinding.DataField` must be set.
- **PNG/JPEG data in a BLOB field is not shown**: set `Properties.GraphicClassName = 'TdxSmartImage'` and add `dxGDIPlusClasses` to `uses`.
- **Zoom has no effect**: `ZoomingOptions` apply only with `Properties.FitMode = ifmNormal`.
- **Zoomed picture cannot be scrolled / `TdxScrollHelper.SetPos` does nothing**: `Properties.Center` is `True` — set it to `False`.
