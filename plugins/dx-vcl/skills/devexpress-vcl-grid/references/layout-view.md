# Layout View — DevExpress ExpressQuantumGrid (VCL)

`TcxGridLayoutView` / `TcxGridDBLayoutView` (units `cxGridLayoutView` / `cxGridDBLayoutView`). Other View types:
[views-overview.md](views-overview.md).

When you need to: pick a Layout View mode or carousel, size/scroll cards, show field values in the card caption, set
item captions, write the Layout View `.dfm` (items, layout items, groups), or regroup items in code.

## Modes and Options

Card-style View built on ExpressLayoutControl: items can be grouped (tabbed/vertical/horizontal),
spanned, and rearranged by users via the Customization Form. Create items with `CreateItem`
(`TcxGridDBLayoutViewItem`, bind `DataBinding.FieldName`) or `DataController.CreateAllItems`.
`OptionsView.ViewMode`: `lvvmSingleRecord` (default; stretch via `OptionsView.SingleRecordStretch`),
`lvvmSingleRow`, `lvvmMultiRow`, `lvvmSingleColumn`, `lvvmMultiColumn`, `lvvmCarousel` (cards on an
ellipse; tune with `OptionsView.CarouselMode`).

Other options: `OptionsView.RecordSize.Width`/`Height` (fixed card size; a
group with `ScrollOptions.Horizontal`/`Vertical = smAuto` then scrolls inside the card), `OptionsView.CenterRecords`,
`OptionsView.ShowOnlyEntireRecords`, `OptionsView.MinValueWidth`, `OptionsView.ShowItemFilterButtons = sfbAlways`,
`OptionsCustomize.RecordExpanding` (collapse button per card), `OptionsSelection.MultiSelect`,
`OptionsSelection.HideSelection`, `OptionsData.Editing`/`Inserting`/`Deleting`; scrolling:
`OptionsBehavior.RecordScrollMode` (`rsmDefault`/`rsmByRecord`/`rsmByPixel`; enum in unit `cxControls`);
`OptionsBehavior.ItemHotTrack = False` turns off item hot-tracking (`Styles.ItemHotTrack` styles it); carousel:
`OptionsView.CarouselMode.AutoPitchAngle`/`PitchAngle`/`RollAngle`/`RecordCount`/`BackgroundRecordAlphaLevel`/
`BackgroundRecordStartScale`/`BackgroundRecordEndScale`/`InterpolationMode`. Users rearrange the card template in
the Customization Form: `LayoutView.Controller.Customization := True`. Styles: `Styles.Content`, `Item` (item
captions), `RecordCaption`, `Group`, `RecordBorder`, `Selection`, `Inactive` (selection when the grid is not focused).

**Card caption** (`OptionsView.RecordCaption`): `Visible`, `Height`, `TextAlignmentHorz`/`TextAlignmentVert`,
`ExpandButtonAlignment` (`rebaLeft`/`rebaRight`), `DisplayMask` (default `'[RecordIndex] of [RecordCount]'`; only those
two tokens). Field values in the caption: set `AViewInfo.Text` in `OnCustomDrawRecordCaption` and leave `ADone`
`False` so the default painting draws it (verified; `.dfm` line `OnCustomDrawRecordCaption = lvEmpCustomDrawRecordCaption`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.lvEmpCustomDrawRecordCaption(Sender: TcxGridLayoutView; ACanvas: TcxCanvas;
  AViewInfo: TcxGridLayoutViewRecordCaptionViewInfo; var ADone: Boolean);
begin
  // lvEmpFullName can be a hidden item (Visible = False); DB View lookup: lvEmp.GetItemByFieldName('FullName')
  AViewInfo.Text := VarToStr(AViewInfo.GridRecord.Values[lvEmpFullName.Index]);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::lvEmpCustomDrawRecordCaption(TcxGridLayoutView *Sender, TcxCanvas *ACanvas,
  TcxGridLayoutViewRecordCaptionViewInfo *AViewInfo, bool &ADone)
{
  AViewInfo->Text = VarToStr(AViewInfo->GridRecord->Values[lvEmpFullName->Index]);
}
```

***

## Layout View in the `.dfm` (verified)

Every item needs a layout item: `LayoutItem = <name>` in the item block, plus a `TcxGridLayoutItem` block whose
`Parent` is a `TdxLayoutGroup` — all inside the View block. The root group (`<View>Group_Root`) is `Hidden`, has no
`Parent`, and `Index = -1`. Items without `LayoutItem` load but are not shown; a hidden item (`Visible = False`) keeps
a parentless layout item with `Index = -1`. Declare a field for every block (groups and layout items too); units
`cxGridLayoutView`, `cxGridDBLayoutView`, `cxGridViewLayoutContainer`, `dxLayoutContainer`.

**Captions**: the caption text is the View item's `Caption` (defaults to the field's display label). The
`TcxGridLayoutItem` has `CaptionOptions.Layout` (`clLeft`/`clTop`/`clRight`/`clBottom`), `CaptionOptions.Visible`,
`AlignHorz`/`AlignVert`, `SizeOptions.Width`/`Height` — but **no** `CaptionOptions.Text` (unlike a layout-control
item; writing it fails with "Property Text does not exist").

```dfm
    object lvEmp: TcxGridDBLayoutView
      DataController.DataSource = dsEmp
      OptionsBehavior.ItemHotTrack = False
      OptionsBehavior.RecordScrollMode = rsmByPixel
      OptionsData.Deleting = False
      OptionsData.Editing = False
      OptionsData.Inserting = False
      OptionsView.RecordCaption.Height = 30
      OptionsView.RecordCaption.TextAlignmentHorz = taCenter
      OptionsView.ViewMode = lvvmMultiRow
      Styles.Inactive = stSelection
      Styles.Item = stCaption
      OnCustomDrawRecordCaption = lvEmpCustomDrawRecordCaption
      object lvEmpFullName: TcxGridDBLayoutViewItem
        DataBinding.FieldName = 'FullName'
        Visible = False
        LayoutItem = lvEmpLayoutItem1
      end
      object lvEmpPhone: TcxGridDBLayoutViewItem
        Caption = 'PHONE'
        DataBinding.FieldName = 'Phone'
        LayoutItem = lvEmpLayoutItem2
      end
      object lvEmpPhoto: TcxGridDBLayoutViewItem
        DataBinding.FieldName = 'Photo'
        PropertiesClassName = 'TcxImageProperties'
        Properties.FitMode = ifmProportionalStretch
        Properties.GraphicClassName = 'TdxSmartImage'
        LayoutItem = lvEmpLayoutItem3
      end
      object lvEmpGroup_Root: TdxLayoutGroup
        AlignHorz = ahLeft
        AlignVert = avTop
        CaptionOptions.Text = 'Template Card'
        Hidden = True
        LayoutDirection = ldHorizontal
        ShowBorder = False
        Index = -1
      end
      object lvEmpLayoutItem1: TcxGridLayoutItem
        CaptionOptions.Visible = False
        Index = -1
      end
      object lvEmpLayoutItem3: TcxGridLayoutItem
        Parent = lvEmpGroup_Root
        AlignVert = avClient
        CaptionOptions.Visible = False
        SizeOptions.Width = 100
        Index = 0
      end
      object lvEmpLayoutItem2: TcxGridLayoutItem
        Parent = lvEmpGroup_Root
        AlignHorz = ahClient
        CaptionOptions.Layout = clTop
        Index = 1
      end
    end
```

Image items: `Properties.FitMode` = `ifmNormal`/`ifmStretch`/`ifmProportionalStretch`/`ifmFit`/`ifmFill` (enum in unit `cxGraphics`; properties class in `cxImage`).

More groups: further `TdxLayoutGroup` blocks with `Parent = <group>`, `Index`, `LayoutDirection = ldHorizontal`
(or `ldTabbed` for tabs), `CaptionOptions.Text`. **In code**, `CreateItem` places a new item into the root
automatically; regroup items through the container (the View's `Root` property is protected):

# [Delphi](#tab/tabid-delphi)
```delphi
// uses dxLayoutContainer, cxGridLayoutView;
var
  AGroup: TdxLayoutGroup;
begin
  AGroup := lvCars.Container.Root.CreateGroup;
  AGroup.Caption := 'Engine';
  AGroup.LayoutDirection := ldHorizontal;
  lvCarsHP.LayoutItem.Parent := AGroup;
  lvCarsTorque.LayoutItem.Parent := AGroup;
  // An item loaded without a layout item:
  // lvCarsX.LayoutItem := lvCars.Container.CreateItem(TcxGridLayoutItem, lvCars.Container.Root) as TcxGridLayoutItem;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "dxLayoutContainer.hpp", "cxGridLayoutView.hpp" (+ #pragma link)
TdxLayoutGroup *AGroup = lvCars->Container->Root->CreateGroup();
AGroup->Caption = "Engine";
AGroup->LayoutDirection = ldHorizontal;
lvCarsHP->LayoutItem->Parent = AGroup;
lvCarsTorque->LayoutItem->Parent = AGroup;
```

***

