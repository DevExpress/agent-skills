# Bar Item Types, Common Properties & End-User Customization — DevExpress ExpressBars (VCL)

Which `TdxBarItem` descendant to use, properties every item shares, categories/item groups, and how
end-users customize (or are locked out of customizing) bars at runtime.

## When You Need This

- Pick an item class
- Common item properties
- Toggle groups
- `TAction`
- Option lists
- Items on the manager

## Bar Item Type Catalog

| Class | Unit | Use for |
|---|---|---|
| `TdxBarButton` | `dxBar` | Button; toggle (`ButtonStyle := bsChecked`); with dropdown (`bsDropDown`/`bsCheckedDropDown`, menu in `DropDownMenu`); radio group via `GroupIndex` |
| `TdxBarLargeButton` | `dxBar` | Button + hover highlight and `GlyphLayout`; typical in Ribbon groups. Descends from `TdxBarCustomButton`, **not** from `TdxBarButton` (matters where a property is typed `TdxBarButton`, e.g. `TdxBarApplicationMenu.Buttons[i].Item`). `SyncImageIndex` (default `True`) keeps `ImageIndex` = `LargeImageIndex`; set `False` to use different indexes |
| `TdxBarSubItem` | `dxBar` | Submenu with its own `ItemLinks` ([popup-menus-and-persistence.md](popup-menus-and-persistence.md#add-a-drop-down-submenu-tdxbarsubitem)) |
| `TcxBarEditItem` | `cxBarEditItem` | Any ExpressEditors in-place editor ([bar-in-place-editors.md](bar-in-place-editors.md)) |
| `TdxBarListItem` | `dxBar` | String list expanded in place in its menu (`Items: TStrings`, `ItemIndex`, `ShowNumbers` (default `True`), `ShowCheck`, `OnClick`, `OnGetData`); e.g., MDI window list ([example](toolbars-and-buttons.md#mdi-applications)), recent files, or a one-of-N option list ([below](#option-list-tdxbarlistitem)) |
| `TdxBarContainerItem` | `dxBar` | Has a submenu's `ItemLinks` (descends from `TCustomdxBarSubItem`) but expands **in place** into its links at run time; fill in code or in `OnGetData` ([popup-menus-and-persistence.md](popup-menus-and-persistence.md#insert-a-variable-list-of-items-into-a-menu-tdxbarcontaineritem)) |
| `TdxBarSeparator` | `dxBar` | Divider in menus/submenus; with a `Caption` it is a section title (e.g. in an Application Menu side pane; `ShowCaption`). On toolbars use `ItemLink.BeginGroup` |
| `TdxBarStatic` | `dxBarExtItems` | Text label; `AllowClick := True` + `OnClick` makes it clickable |
| `TdxBarControlContainerItem` | `dxBarExtItems` | Hosts any `TControl` (`Control`); only windowless controls in submenus |
| `TdxBarMRUListItem` | `dxBarExtItems` | MRU file list: `AddItem`/`RemoveItem`, `MaxItemCount`, `RemoveItemOnClick` |
| `TdxBarToolbarsListItem` | `dxBarExtItems` | Checked list of toolbars (not for the Ribbon) |
| `TdxBarInPlaceSubItem` | `dxBarExtItems` | Submenu that expands inside its parent menu (`Expanded`, `OnAfterExpand`, `OnBeforeCollapse`) |
| `TdxRibbonGalleryItem` | `dxRibbonGallery` | In-Ribbon gallery ([ribbon-galleries.md](ribbon-galleries.md)) |
| `TdxRibbonColorGalleryItem` | `dxRibbonColorGallery` | Color-picker gallery ([ribbon-color-gallery.md](ribbon-color-gallery.md)) |
| `TdxRibbonDropDownGallery` | `dxRibbonGallery` | Not an item: popup with a gallery, for a button's `DropDownMenu` ([ribbon-galleries.md](ribbon-galleries.md#drop-down-gallery-on-a-button-verified)) |
| `TdxSkinChooserGalleryItem` / `TdxRibbonSkinSelector` | `dxSkinChooserGallery` | Runtime skin picker ([skins.md](skins.md)) |

`dxBarExtItems` also has native editor items (`TdxBarSpinEdit`, `TdxBarDateCombo`, ...) — prefer
`TcxBarEditItem` ([why](bar-in-place-editors.md#tcxbaredititem-vs-the-native-dxbarextitems-editor-bar-items)).

## Common Bar Item Properties

| Property | Description |
|---|---|
| `Caption` | Text; `&` marks the Alt accelerator |
| `Hint`, `ScreenTip` | Tooltip / rich ScreenTip |
| `ShortCut` | `TShortCut` that clicks the item |
| `Glyph`/`LargeGlyph` (`TdxSmartGlyph`) or `ImageIndex`/`LargeImageIndex` | Images (index into `TdxBarManager.ImageOptions.Images`/`LargeImages`) |
| `PaintStyle` (`psStandard`, `psCaption`, `psCaptionGlyph`, `psCaptionInMenu`) | Caption/glyph combination — public on `TdxBarButton`/`TdxBarLargeButton` only (cast a `TdxBarItem`); per link: `UserPaintStyle` |
| `Enabled`, `ShowCaption`, `Align` | Disable everywhere; hide caption; horizontal alignment on a toolbar (`iaLeft`, `iaCenter`, `iaRight`, `iaClient`; `iaRight` puts, for example, a zoom indicator at the right end of a status toolbar) |
| `Visible` | `TdxBarItemVisible`: `ivAlways`, `ivNever`, `ivInCustomizing`, `ivNotInCustomizing` — hides **all** links of the item; from a Boolean: `Item.Visible := VisibleTodxBarVisible(ACondition)` (`dxBar`) |
| `Action` | A `TAction`/`TBasicAction` that drives the item ([below](#bind-items-to-actions-taction)) |
| `Style` | A `TcxStyle` (from a `TcxStyleRepository`, unit `cxStyles`) for the item's text/background color, e.g. a highlighted link-like button |
| `Description`, `Category` | Customization Form text; category index |
| `UnclickAfterDoing` | Button pops back up after the action |
| `OnClick` | The action (`TNotifyEvent`); `ClickItemLink` = link that was clicked. `Item.Click` runs the command from code (fires `OnClick`; `ClickItemLink` is `nil` then) |
| `KeyTip` | Ribbon KeyTip |
| `TdxBarItemLink.Visible` | Visibility is per **link** |

**Toggle groups**: buttons with `ButtonStyle := bsChecked` and the same non-zero `GroupIndex` act as radio
buttons; `Down` is the pressed state. `AllowAllUp` (default `False`) keeps one button always down — set
`True` to allow none.

## Bind Items to Actions (`TAction`)

When the app keeps its commands in a `TActionList`, link each bar item to an action instead of writing
`OnClick`: the item then takes `Caption`, `Hint`, `ImageIndex`, `ShortCut`, `Enabled`, `Visible`, and `Checked`
(as `Down`) from the action and runs `OnExecute` when clicked. Enable/disable or check commands by changing the
**action** — every item and menu entry linked to it follows. Set `ImageIndex` on the actions (indexes into the
bar manager's `ImageOptions.Images`; the action list's own `Images` should be the same list); a large button's
`LargeImageIndex` is set on the item. Verified `.dfm`:

```dfm
  object ActionList1: TActionList
    object acSave: TAction
      Caption = '&Save'
      Hint = 'Save'
      ImageIndex = 2
      ShortCut = 16467
      OnExecute = acSaveExecute
    end
    object acBold: TAction
      AutoCheck = True
      Caption = 'Bold'
      ShortCut = 16450
      OnExecute = acBoldExecute
    end
    object acAlignLeft: TAction
      AutoCheck = True
      Caption = 'Align &Left'
      GroupIndex = 1
      OnExecute = acAlignExecute
    end
  end
  object dxBarManager1: TdxBarManager
    ...
    object btnSave: TdxBarLargeButton
      Action = acSave
      Category = 0
      LargeImageIndex = 2
    end
    object btnBold: TdxBarButton
      Action = acBold
      Category = 0
      ButtonStyle = bsChecked
    end
    object btnAlignLeft: TdxBarButton
      Action = acAlignLeft
      Category = 0
      ButtonStyle = bsChecked
    end
  end
```

- A checkable command: `AutoCheck = True` on the action **and** `ButtonStyle = bsChecked` on the item; read
  `acBold.Checked` in `OnExecute`. Radio commands: the same non-zero `GroupIndex` on the **actions**.
- Do not also set `Caption`/`OnClick` on the item — the action overwrites them.
- Code: `btnSave.Action := acSave;` (C++: `btnSave->Action = acSave;`). Units: `Vcl.ActnList` (+ `System.Actions`).
- Update state centrally (e.g. in an "UpdateControls" method or `TActionList.OnUpdate`):
  `acCopy.Enabled := Editor.SelLength > 0;`.

## Option List (`TdxBarListItem`)

A `TdxBarListItem` expands into one menu entry per string — a compact one-of-N option inside a submenu
(zoom levels, palettes, form-corner styles). `ShowCheck = True` marks `ItemIndex`; `OnClick` reads the new
`ItemIndex`. Attach data per string with `Items.AddObject`. Verified `.dfm` (link it from a `TdxBarSubItem`'s
`ItemLinks`):

```dfm
    object liZoom: TdxBarListItem
      Caption = 'Zoom'
      Category = 0
      OnClick = liZoomClick
      ItemIndex = 1
      Items.Strings = (
        '50 %'
        '100 %'
        '200 %')
      ShowCheck = True
      ShowNumbers = False
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
// fill with data instead of Items.Strings
for I := Low(ZoomValues) to High(ZoomValues) do
  liZoom.Items.AddObject(IntToStr(ZoomValues[I]) + ' %', TObject(ZoomValues[I]));
liZoom.ItemIndex := liZoom.Items.IndexOfObject(TObject(100));

procedure TMainForm.liZoomClick(Sender: TObject);
begin
  SetZoom(Integer(liZoom.Items.Objects[liZoom.ItemIndex]));
  siZoom.Caption := liZoom.Items[liZoom.ItemIndex];   // show the value on the submenu button
end;
```

# [C++](#tab/tabid-cpp)
```cpp
for (int I = 0; I < ZoomCount; I++)
  liZoom->Items->AddObject(IntToStr(ZoomValues[I]) + " %", (TObject*)(NativeInt)ZoomValues[I]);
liZoom->ItemIndex = liZoom->Items->IndexOfObject((TObject*)(NativeInt)100);

void __fastcall TMainForm::liZoomClick(TObject *Sender)
{
  SetZoom((int)(NativeInt)liZoom->Items->Objects[liZoom->ItemIndex]);
  siZoom->Caption = liZoom->Items->Strings[liZoom->ItemIndex];
}
```

***

Fill a list that depends on current state (e.g. the active skin's palettes) in `OnGetData` — it fires right
before the list is shown. A recent-files list is the same item without `ShowCheck`: keep `Items` newest-first
(`Items.Move(AIndex, 0)` for a reopened file, `Items.Delete` beyond the limit) and open
`Items[ItemIndex]` in `OnClick`.

## Creating a Bar Item Directly on the Manager

`ItemLinks.AddButton`/`AddSubItem`/`AddItem(AClass)` create item + link. To create only the item, use the
manager, then link it:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar;
var
  ALargeButton: TdxBarItem;
begin
  ALargeButton := dxBarManager1.AddItem(TdxBarLargeButton);   // item only, no link yet
  ALargeButton.Caption := '&New';
  ALargeButton.LargeImageIndex := 0;
  dxBarManager1.Bars[0].ItemLinks.Add(ALargeButton).UserCaption := 'NewFile';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
TdxBarItem *ALargeButton = dxBarManager1->AddItem(__classid(TdxBarLargeButton));
ALargeButton->Caption = "&New";
ALargeButton->LargeImageIndex = 0;
dxBarManager1->Bars->Items[0]->ItemLinks->Add(ALargeButton)->UserCaption = "NewFile";
```

***

`TdxBarManager.AddButton`/`AddSubItem` return a typed `TdxBarButton`/`TdxBarSubItem`. Generating a `.dfm`
instead? See [generating-components-in-dfm.md](generating-components-in-dfm.md).

End-user customization, categories and item groups, keyboard and hint options: [bar-manager-customization.md](bar-manager-customization.md).

## Ribbon Application Button & Menu

See [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md#application-menu--backstage-view): `Ribbon.ApplicationButton.Menu` takes a
`TdxBarApplicationMenu` (`rs2007`) or a `TdxRibbonBackstageView` (`rs2010`+).

## Troubleshooting

| Symptom | Cause | Solution |
|---|---|---|
| End-user cannot customize a toolbar | `CanCustomize = False` or the bar's `AllowCustomizing = False` | Set to `True` (or keep `False` to lock the UI) |
| Alt+letter does nothing | No `&` in `Caption`, or item not on the active bar | Add `&` before the letter |
| `ShortCut` never fires | Collides with another item, or the manager's bars are not on a visible form | Make it unique; check the form |
| Floating toolbar still movable after `AllowCustomizing := False` | That blocks customization only | Include `dsNone` in `NotDocking` |
| Item created with `AddItem`/`AddButton`/`AddSubItem` on the manager never appears | No link exists yet | `ItemLinks.Add(TheItem)` on the target bar/menu |
| Application Button does nothing | `ApplicationButton.Menu` not assigned | Assign a `TdxBarApplicationMenu` or `TdxRibbonBackstageView` |
| Commands still shown after hiding a category | Toolbars keep links visible | Use `CategoryItemsVisible[i] := ivNever` (+ `AutoHideEmptyBars`) |

## Advanced / Deferred to MCP

Gallery filters/filter categories, custom `TdxBarItemControl` view levels
(`GetPossibleViewLevels` override), Ribbon fading animation, the Enter Value Dialog, drag-and-drop
end-user details, the full keyboard navigation table, `dxBarExtItems` native editor items' member sets,
`dxBarDBNav`/`dxBarExtDBItems` data-aware items, owner-draw/custom paint, and Customization Form page-by-page details.
