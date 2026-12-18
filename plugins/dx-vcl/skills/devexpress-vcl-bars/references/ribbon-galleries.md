# Ribbon Galleries — DevExpress ExpressBars (VCL)

In-Ribbon galleries, drop-down galleries attached to a button, and the color gallery. Each gallery is a bar
item: link it into a toolbar (Ribbon group, QAT, popup menu, Mini Toolbar) like any other item. Ribbon
basics: [ribbon.md](ribbon.md).

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxRibbonGalleryItem` | `dxRibbonGallery` | Gallery bar item: in a Ribbon group it shows items inline (with a scroll/drop-down button); in a menu it shows them in a submenu |
| `TdxRibbonGalleryGroup` / `TdxRibbonGalleryGroupItem` | `dxRibbonGallery` | A captioned group of the gallery / one clickable tile (`Caption`, `Description`, `Glyph`, `ImageIndex`, `Hint`, `Enabled`, `Selected`, `Action`, `OnClick`; public `Tag`, `Index`) |
| `TdxRibbonDropDownGallery` | `dxRibbonGallery` | Popup that shows a `TdxRibbonGalleryItem` plus extra item links below it; assigned to a button's `DropDownMenu` |
| `TdxRibbonColorGalleryItem` | `dxRibbonColorGallery` | Ready-made color picker gallery (theme + standard colors) |
| `TdxSkinChooserGalleryItem` | `dxSkinChooserGallery` | Skin picker gallery — [skins.md](skins.md#runtime-skin-picker-gallery) |

## When You Need This

- In-Ribbon and drop-down galleries (`.dfm`, fill and handle in code)

## In-Ribbon Gallery in the `.dfm` (verified)

Groups and group items are named components nested in the gallery item block (like bar items in the manager);
declare a form field for each (`rgiStylesGroup1: TdxRibbonGalleryGroup; rgiStylesGroup1Item1:
TdxRibbonGalleryGroupItem;`). Most galleries are filled in code instead — then write only the item block.

```dfm
    object rgiStyles: TdxRibbonGalleryItem
      Caption = 'Styles'
      Category = 0
      Visible = ivAlways
      GalleryOptions.ColumnCount = 4
      GalleryOptions.ItemSelectionMode = gsmSingle
      GalleryOptions.ItemTextKind = itkCaption
      GalleryFilter.Categories = <>
      GalleryInRibbonOptions.Collapsed = False
      GalleryInMenuOptions.DropDownGalleryResizing = gsrNone
      ItemLinks = <>
      OnGroupItemClick = rgiStylesGroupItemClick
      object rgiStylesGroup1: TdxRibbonGalleryGroup
        Header.Caption = 'Headings'
        Header.Visible = True
        Options.AssignedValues = [avItemTextKind]
        Options.ItemTextKind = itkCaptionAndDescription
        object rgiStylesGroup1Item1: TdxRibbonGalleryGroupItem
          Caption = 'Heading 1'
          Description = 'Large bold'
          Selected = True
        end
      end
    end
```

The item block sits inside the `TdxBarManager` block and is linked into a group's toolbar by
`ItemName = 'rgiStyles'`. A group option overrides the gallery-wide one only when its flag is in
`Options.AssignedValues` (`avItemTextKind`, `avItemSize`, `avImages`, ...). Units: `dxRibbonGallery`.

## Gallery Options

| Property | Values / notes |
|---|---|
| `GalleryOptions.ColumnCount`, `RowCount`, `MinColumnCount` | Layout of the drop-down/in-menu gallery |
| `GalleryOptions.ItemSelectionMode` | `gsmNone` (command gallery — nothing stays selected), `gsmSingle`, `gsmMultiple`, `gsmSingleInGroup` |
| `GalleryOptions.ItemTextKind` | `itkNone` (glyph only), `itkCaption`, `itkCaptionAndDescription` |
| `GalleryOptions.ItemSize.Width/Height`, `ItemImageSize`, `ItemImagePosition` (`gipLeft`/`gipRight`/`gipTop`/`gipBottom`), `Images` | Tile and image size; `Images` lets group items use `ImageIndex` |
| `GalleryOptions.SpaceBetweenItemsAndBorder`, `SpaceBetweenItemsHorizontally/Vertically`, `SpaceBetweenGroups` | Spacing |
| `GalleryOptions.SubmenuResizing` | `gsrNone`, `gsrHeight`, `gsrWidthAndHeight` — size grip of the drop-down |
| `GalleryOptions.ItemPullHighlighting.Active` | Highlights every item from the first one up to the hovered one ("undo N actions" lists) |
| `GalleryInRibbonOptions.Collapsed` / `CanCollapse` / `MinColumnCount` / `AlwaysShowItemCaption` | `Collapsed = True` shows the gallery in the group as one large button that drops the gallery down |
| `GalleryInMenuOptions.CollapsedInSubmenu` (default `True`), `DropDownGalleryResizing`, `RowCount`, `ItemTextKind` | Look when the gallery is linked into a menu/submenu |
| `GalleryFilter.Visible`, `GalleryFilter.Categories` | Filter drop-down above the items (categories: use MCP) |
| `TdxRibbonGalleryGroup.Header.Caption` / `Header.Visible` (default `False`), `Visible` | Group title row |

## Fill and Handle a Gallery in Code

`GalleryGroups` (public; the `.dfm` streams the same collection as `GalleryCategories`) holds the groups.
`Group.Items.Add`/`Insert(I)`/`Clear` manage tiles. Wrap bulk changes in `GalleryGroups.BeginUpdate`/`EndUpdate`
(or `BarManager.BeginUpdate`/`EndUpdate`).

**Create a gallery item in code through the bar manager**:
`AGallery := dxBarManager1.AddItem(TdxRibbonGalleryItem) as TdxRibbonGalleryItem;` (C++:
`static_cast<TdxRibbonGalleryItem*>(dxBarManager1->AddItem(__classid(TdxRibbonGalleryItem)))`). A bare
`TdxRibbonGalleryItem.Create(Self)` has no bar manager and raises an access violation when it is linked (verified).

**Where a gallery item may be linked (verified):** only into a toolbar that is already a **Ribbon group's toolbar**
(or the QAT), a `TdxBarSubItem`, or a popup menu. Linking it into any other toolbar raises
`EdxBarCustomizationException` "You can place TdxRibbonGalleryItem into a submenu or Ribbon control" — also when that
toolbar is still hidden and docked into a group only afterwards. In code, dock first, then link:
`Tab.Groups.Add.ToolBar := ABar;` → `ABar.ItemLinks.Add(AGallery);` (`TdxRibbonSkinSelector`,
`TdxSkinChooserGalleryItem`, and color galleries follow the same rule).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbonGallery;

procedure TMainForm.FillSymbols;
var
  AGroup: TdxRibbonGalleryGroup;
  AItem: TdxRibbonGalleryGroupItem;
begin
  rgiSymbol.GalleryOptions.ItemSelectionMode := gsmNone;   // command gallery
  rgiSymbol.GalleryGroups.BeginUpdate;
  try
    rgiSymbol.GalleryGroups.Clear;
    AGroup := rgiSymbol.GalleryGroups.Add;
    AGroup.Header.Caption := 'Currency';
    AGroup.Header.Visible := True;
    AItem := AGroup.Items.Add;
    AItem.Caption := 'Euro';
    AItem.Tag := $20AC;                       // any per-tile data
    AItem.ImageIndex := 0;                    // needs GalleryOptions.Images (or assign AItem.Glyph)
  finally
    rgiSymbol.GalleryGroups.EndUpdate;
  end;
end;

// OnGroupItemClick: TdxRibbonGalleryGroupItemClickEvent
procedure TMainForm.rgiSymbolGroupItemClick(Sender: TdxRibbonGalleryItem; AItem: TdxRibbonGalleryGroupItem);
begin
  InsertChar(WideChar(AItem.Tag));
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonGallery.hpp"

void __fastcall TMainForm::FillSymbols()
{
  rgiSymbol->GalleryOptions->ItemSelectionMode = gsmNone;
  rgiSymbol->GalleryGroups->BeginUpdate();
  try {
    rgiSymbol->GalleryGroups->Clear();
    TdxRibbonGalleryGroup *AGroup = rgiSymbol->GalleryGroups->Add();
    AGroup->Header->Caption = "Currency";
    AGroup->Header->Visible = true;
    TdxRibbonGalleryGroupItem *AItem = AGroup->Items->Add();
    AItem->Caption = "Euro";
    AItem->Tag = 0x20AC;
    AItem->ImageIndex = 0;
  }
  __finally {
    rgiSymbol->GalleryGroups->EndUpdate();
  }
}

void __fastcall TMainForm::rgiSymbolGroupItemClick(TdxRibbonGalleryItem *Sender, TdxRibbonGalleryGroupItem *AItem)
{
  InsertChar((System::WideChar)AItem->Tag);
}
```

***

- Selection: `SelectedGroupItem` (public; `nil` with `gsmNone`) or `AItem.Selected := True`.
- `OnHotTrackedItemChanged(APrevHotTrackedGroupItem, ANewHotTrackedGroupItem: TdxRibbonGalleryGroupItem)` — no
  `Sender`; `ANewHotTrackedGroupItem` is `nil` when the mouse leaves the items (live preview, "Undo N actions" text).
- A tile can run a `TAction` (`AItem.Action`) or its own `OnClick` instead of the gallery-wide `OnGroupItemClick`.
- Glyphs built at run time: `AItem.Glyph.Assign(ABitmap)` (`TdxSmartGlyph`); set `Glyph.SourceDPI` when the bitmap
  is drawn for the current DPI.

## Drop-Down Gallery on a Button (verified)

A split button whose arrow opens a gallery (Word's Undo list): a `TdxRibbonDropDownGallery` names the
gallery in `GalleryItem` and may add ordinary links below it (`ItemLinks`); the button uses
`ButtonStyle = bsDropDown` and `DropDownMenu = <drop-down gallery>`. Refill the gallery in the drop-down's `OnPopup`.

```dfm
    object btnUndo: TdxBarLargeButton
      Caption = 'Undo'
      Category = 0
      ButtonStyle = bsDropDown
      DropDownMenu = UndoDropDownGallery
      OnClick = btnUndoClick
    end
    object rgiUndo: TdxRibbonGalleryItem
      Caption = 'Undo'
      Category = 0
      GalleryFilter.Categories = <>
      ItemLinks = <>
      OnGroupItemClick = rgiUndoGroupItemClick
      OnHotTrackedItemChanged = rgiUndoHotTrackedItemChanged
    end
    object bsUndoInfo: TdxBarStatic
      Caption = 'Cancel'
      Category = 0
    end
  ...
  object UndoDropDownGallery: TdxRibbonDropDownGallery
    BarManager = dxBarManager1
    GalleryItem = rgiUndo
    ItemLinks = <
      item
        Visible = True
        ItemName = 'bsUndoInfo'
      end>
    Ribbon = dxRibbon1
    UseOwnFont = False
    OnPopup = UndoDropDownGalleryPopup
  end
```

The three item blocks go inside the `TdxBarManager` block (`rgiUndo` and `bsUndoInfo` need no link in any
toolbar — the drop-down shows them); `UndoDropDownGallery` is a top-level block of the form, like a popup menu.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.FormCreate(Sender: TObject);
begin
  rgiUndo.GalleryOptions.ColumnCount := 1;
  rgiUndo.GalleryOptions.ItemPullHighlighting.Active := True;
  rgiUndo.GalleryOptions.SubmenuResizing := gsrNone;
end;

procedure TMainForm.UndoDropDownGalleryPopup(Sender: TObject);   // TNotifyEvent
var
  I: Integer;
  AGroup: TdxRibbonGalleryGroup;
begin
  rgiUndo.GalleryGroups.BeginUpdate;
  try
    rgiUndo.GalleryGroups.Clear;
    AGroup := rgiUndo.GalleryGroups.Add;
    for I := 0 to FUndoActions.Count - 1 do
      AGroup.Items.Add.Caption := FUndoActions[I];
  finally
    rgiUndo.GalleryGroups.EndUpdate;
  end;
end;

procedure TMainForm.rgiUndoHotTrackedItemChanged(APrevHotTrackedGroupItem,
  ANewHotTrackedGroupItem: TdxRibbonGalleryGroupItem);
begin
  if ANewHotTrackedGroupItem <> nil then
    bsUndoInfo.Caption := Format('Undo %d actions', [ANewHotTrackedGroupItem.Index + 1])
  else
    bsUndoInfo.Caption := 'Cancel';
end;

procedure TMainForm.rgiUndoGroupItemClick(Sender: TdxRibbonGalleryItem; AItem: TdxRibbonGalleryGroupItem);
begin
  Undo(AItem.Index + 1);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  rgiUndo->GalleryOptions->ColumnCount = 1;
  rgiUndo->GalleryOptions->ItemPullHighlighting->Active = true;
  rgiUndo->GalleryOptions->SubmenuResizing = gsrNone;
}

void __fastcall TMainForm::UndoDropDownGalleryPopup(TObject *Sender)
{
  rgiUndo->GalleryGroups->BeginUpdate();
  try {
    rgiUndo->GalleryGroups->Clear();
    TdxRibbonGalleryGroup *AGroup = rgiUndo->GalleryGroups->Add();
    for (int I = 0; I < FUndoActions->Count; I++)
      AGroup->Items->Add()->Caption = FUndoActions->Strings[I];
  }
  __finally {
    rgiUndo->GalleryGroups->EndUpdate();
  }
}

void __fastcall TMainForm::rgiUndoHotTrackedItemChanged(TdxRibbonGalleryGroupItem *APrevHotTrackedGroupItem,
  TdxRibbonGalleryGroupItem *ANewHotTrackedGroupItem)
{
  if (ANewHotTrackedGroupItem != nullptr)
    bsUndoInfo->Caption = Format("Undo %d actions", ARRAYOFCONST((ANewHotTrackedGroupItem->Index + 1)));
  else
    bsUndoInfo->Caption = "Cancel";
}

void __fastcall TMainForm::rgiUndoGroupItemClick(TdxRibbonGalleryItem *Sender, TdxRibbonGalleryGroupItem *AItem)
{
  Undo(AItem->Index + 1);
}
```

***

`TdxRibbonDropDownGallery` also has `ItemOptions.Size` (`misLarge`), `PopupAlignment`, `OnCloseUp`. Fields:
`UndoDropDownGallery: TdxRibbonDropDownGallery; rgiUndo: TdxRibbonGalleryItem; bsUndoInfo: TdxBarStatic;`
(`TdxBarStatic`: unit `dxBarExtItems`).

## Color Gallery (`TdxRibbonColorGalleryItem`)

Color picker item (theme/standard/custom colors), its `.dfm`, and a current-color bar under the button icon:
[ribbon-color-gallery.md](ribbon-color-gallery.md).

## Troubleshooting

- **Access violation at form creation after linking a gallery made in code**: it was created with `Create(Self)` —
  create it with `BarManager.AddItem(TdxRibbonGalleryItem)`.
- **Gallery shows nothing**: no groups — add a group (`GalleryGroups.Add`) before adding items; a group with
  only hidden items is not drawn.
- **"You can place TdxRibbonGalleryItem into a submenu or Ribbon control"**: the gallery was linked into a toolbar that is not (yet) a Ribbon group's toolbar — assign `Group.ToolBar` first, then add the link.
- **Color bar under a color-gallery icon not visible**: the bar was drawn with GDI on a 32-bit bitmap (alpha 0) — use `TcxAlphaBitmap` + `MakeOpaque` as in [ribbon-color-gallery.md](ribbon-color-gallery.md).
- **Tiles stay highlighted after a click** in a command gallery: set `GalleryOptions.ItemSelectionMode = gsmNone`.
- **`Error reading ...: Class TdxRibbonGalleryGroup not found`**: declare a form field for every nested group/group
  item block (or add the unit `dxRibbonGallery` to `uses`).
- **Drop-down arrow opens an empty popup**: `GalleryItem` of the `TdxRibbonDropDownGallery` is not set, or the
  button's `ButtonStyle` is not `bsDropDown`.
- **Undo-style gallery highlights only the hovered tile**: `GalleryOptions.ItemPullHighlighting.Active := True`.
