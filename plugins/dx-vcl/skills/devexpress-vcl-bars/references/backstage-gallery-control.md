# Backstage View Gallery Control — DevExpress ExpressBars (VCL)

`TdxRibbonBackstageViewGalleryControl` (unit `dxRibbonBackstageViewGalleryControl`): the item list of a Backstage
View tab — recent files, places, or commands such as export formats. The Backstage View itself:
[ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md).

## When You Need This

- Recent-files/command list on a Backstage tab (`TdxRibbonBackstageViewGalleryControl`)

## Recent Files List on a Backstage Tab (verified)

The Office "Open"/"Recent" page is a gallery control placed on a tab sheet: groups of items with caption,
description (second line), image, hint, and an optional pin. It is a control — nest its block in the tab
sheet (or in a panel on it); groups and items are named components nested in it (declare a field for each,
or create them in code). Set `Ribbon` so it uses the Ribbon's colors.

```dfm
    object bvtsRecent: TdxRibbonBackstageViewTabSheet
      Left = 132
      Top = 0
      Active = True
      Caption = 'Recent'
      KeyTip = 'R'
      object bvgcRecent: TdxRibbonBackstageViewGalleryControl
        Left = 0
        Top = 0
        Width = 218
        Height = 250
        Align = alClient
        OptionsBehavior.ItemShowHint = True
        OptionsView.ColumnAutoWidth = True
        OptionsView.ColumnCount = 1
        OptionsView.Item.Text.AlignHorz = taLeftJustify
        OptionsView.Item.Text.AlignVert = vaCenter
        OptionsView.Item.Text.Position = posRight
        OptionsView.Item.PinMode = bgipmTag
        Ribbon = dxRibbon1
        TabOrder = 0
        OnItemClick = bvgcRecentItemClick
        object bvgcRecentGroup1: TdxRibbonBackstageViewGalleryGroup
          ShowCaption = False
          object bvgcRecentItem1: TdxRibbonBackstageViewGalleryItem
            Caption = 'Report.rtf'
            Description = 'C:\Docs'
            Hint = 'C:\Docs\Report.rtf'
            Pinned = True
          end
        end
      end
    end
```

| Member | Notes |
|---|---|
| `Gallery.Groups.Add` / `Groups[i]`; group `Caption`, `ShowCaption`, `Visible`, `Items` | Groups (`BeginUpdate`/`EndUpdate`/`Clear` on `Gallery.Groups` or `Group.Items`) |
| Item `Caption`, `Description`, `Hint`, `ImageIndex` (into the control's `Images`), `Glyph`, `Checked`, `Enabled`, `KeyTip`, public `Index` | Store the full path in `Hint`; show it as a tooltip with `OptionsBehavior.ItemShowHint = True` |
| Item `Pinned`, `AllowChangePinnedState`; `OptionsView.Item.PinMode` (`bgipmNone`, `bgipmTag`, `bgipmButton`); `OptionsView.Group.PinnedItemSeparator` | Pin glyph per item; event `OnItemPinClick` |
| `OptionsBehavior.ItemCheckMode = icmSingleRadio` | Use the gallery as a selector (a "Places" list that switches the right-hand pane) — read `Item.Checked` |
| `OptionsView.ColumnCount`, `ColumnAutoWidth`, `Item.Text.Position` (`posRight` = text right of the image), `Item.Image.ShowFrame`, `AutoSizeMode` (`asAutoHeight`) | Layout |
| `OptionsView.ContentOffset` (`.All`), `ContentOffsetGroups`, `ContentOffsetItems` (`.Left`/`.Top`/`.Right`/`.Bottom`) | Padding around the gallery, each group, each item — e.g. `OptionsView.ContentOffsetItems.Left = 8`, `ContentOffsetGroups.Bottom = 5` in the `.dfm` (verified) |
| `OnItemClick(Sender: TObject; AItem: TdxRibbonBackstageViewGalleryItem)` | Open the file, then close the view: `dxRibbonBackstageView1.ClosePopup` |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbonBackstageViewGalleryControl;

procedure TMainForm.AddRecentFile(const AFileName: string);
var
  AItem: TdxRibbonBackstageViewGalleryItem;
begin
  AItem := bvgcRecent.Gallery.Groups[0].Items.Add;
  AItem.Caption := ExtractFileName(AFileName);
  AItem.Description := ExtractFileDir(AFileName);
  AItem.Hint := AFileName;
  AItem.Index := 0;                               // newest first
end;

procedure TMainForm.bvgcRecentItemClick(Sender: TObject; AItem: TdxRibbonBackstageViewGalleryItem);
begin
  OpenFile(AItem.Hint);
  dxRibbonBackstageView1.ClosePopup;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonBackstageViewGalleryControl.hpp"

void __fastcall TMainForm::AddRecentFile(const String AFileName)
{
  TdxRibbonBackstageViewGalleryItem *AItem = bvgcRecent->Gallery->Groups->Items[0]->Items->Add();
  AItem->Caption = ExtractFileName(AFileName);
  AItem->Description = ExtractFileDir(AFileName);
  AItem->Hint = AFileName;
  AItem->Index = 0;
}

void __fastcall TMainForm::bvgcRecentItemClick(TObject *Sender, TdxRibbonBackstageViewGalleryItem *AItem)
{
  OpenFile(AItem->Hint);
  dxRibbonBackstageView1->ClosePopup();
}
```

***

Persist the list yourself (for example, `Hint` + `Pinned` per item in an INI file). Units:
`dxRibbonBackstageViewGalleryControl` (+ `dxGalleryControl`, `dxGallery` for the base classes). To refresh tab
content each time the view opens, handle `OnPopup`; `OnTabChanged` + `ActiveTab` let one header panel be
re-parented to the active tab (`APanel.Parent := dxRibbonBackstageView1.ActiveTab`). Hide a tab with
`TabVisible := False` (make another tab `Active` first).
