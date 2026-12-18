# Office Navigation Bar — `TdxNavBarOfficeNavigationBar`

When you need to: add an Outlook-style module switcher (horizontal bar at the bottom, or a vertical compact icon
strip on the left joined with the Ribbon); fill it with its own `Items` or mirror a `TdxNavBar`'s root groups
(`ItemProvider`); read/set the selected item and react to a selection; set orientation, item order, alignment,
spacing, compact (icon-only) mode, the customization button; show a peek form on hover.

`TdxNavBarOfficeNavigationBar` (unit `dxNavBarOfficeNavigationBar`; `IdxNavigationItem` in `cxControls`) is a
separate control, not a `TdxNavBar` view. Default `Align = alBottom`, horizontal.

## Two Item Sources

| Mode | Set up | Selected item / selection event |
|---|---|---|
| **Own items** | `ItemProvider` empty; `Items` collection — each item has `Text`, `ImageIndex` (in `Images`), `Visible` | `Items.SelectedItem` (`TdxNavBarOfficeNavigationBarItem`, read/write; `nil` until something is selected — select the first item in `FormCreate`); `.Index` identifies the module. `OnSelectionChanged` |
| **Mirror a nav bar** | `ItemProvider := nbMain` (any `IdxNavigationClient`; `Items` is then ignored) — one button per root group, text = group `Caption`, image = `SmallImageIndex` if the group's `UseSmallImages`, else `LargeImageIndex` | Clicking a button sets `nbMain.ActiveGroup`; setting `nbMain.ActiveGroup` in code selects the button. Read `nbMain.ActiveGroup` in the bar's `OnSelectionChanged` (or the nav bar's `OnActiveGroupChanged`) |

`ItemProvider := nil` detaches the bar (for example, while it is hidden). In mirror mode use a Navigation Pane
view and **detach the bar before switching the nav bar's `View` to a non-Navigation-Pane view** (verified:
`SkinNavigationPaneView` → `VistaExplorerBarView` with `ItemProvider` attached raised an access violation;
`→ Office12NavigationPaneView` did not).

## Events (verified order)

| Event | Signature | When |
|---|---|---|
| `OnSelectionChanging` | `procedure(ASender: TObject; ANavigationItem: IdxNavigationItem; var AAllow: Boolean)` | User clicks an item — also when it is already selected. Set `AAllow := False` to keep the current item. Not raised when code sets `SelectedItem` |
| `OnSelectionChanged` | `TNotifyEvent` | The selected item actually changed — by a click **or** by code (`Items.SelectedItem := …`, `nbMain.ActiveGroup := …`). **Use this to switch modules** |
| `OnClick` | `TNotifyEvent` | After the two above on every click, including a click on the empty background or on the already-selected item |
| `OnQueryPeekFormContent` | `procedure(ASender: TObject; ANavigationItem: IdxNavigationItem; var AControl: TWinControl)` | Hover; assign a control to show it in the peek form |

`IdxNavigationItem` has `Text`, `ID` (own items: the item index; mirror mode: the group position) and
`ImageIndex`. The bar's `SortedItems[I]` / `SortedItemCount` list the items as `IdxNavigationItem`s.

## `OptionsView` and `OptionsBehavior`

| Member | Values / default | Notes |
|---|---|---|
| `Orientation` | `TdxOrientation` (unit `dxCore`): `orHorizontal` (default), `orVertical` | Vertical: set `Align = alLeft`/`alRight` and a `Width` |
| `ItemReverseOrder` | `Boolean`, `False` | Horizontal items run left → right; **vertical items run bottom → top** — set `True` for a top → bottom vertical list |
| `ItemRotation` | `TdxDefaultBoolean`, `bDefault` | Rotate item text by 90°; `bFalse` keeps vertical-bar text/icons upright |
| `ItemAlignment` | `TcxAlignment`: `.Horz` (`TAlignment`: `taLeftJustify`/`taCenter`/`taRightJustify`), `.Vert` (`vaTop`/`vaCenter`/`vaBottom`) | Position of the item block in the bar |
| `ItemSpacing` | `Integer`, `4` | Gap between items (DPI-scaled) |
| `CompactNavigation` | `Boolean`, `False` | Icons from `Images` instead of text (no effect without `Images`) |
| `ShowItemsAsButtons` | `Boolean`, `False` | Items drawn as buttons |
| `MaxVisibleItemCount` | `Integer`, `0` (= as many as fit) | |
| `CustomizationButtonVisibility` | `cbvShowAfterItems` (default), `cbvShowBeforeItems`, `cbvHidden` | The "…" button that opens the Navigation Options dialog |
| `UseRibbonArea` | `Boolean`, `False` | Vertical bar only, on a `TdxRibbonForm` with a `TdxRibbon`: the bar extends up through the Ribbon area to the form caption (verified with `Align = alLeft`) |
| `DrawParentBackground` | `Boolean`, `True` | `False` = the bar paints its own (skin) background |
| `Paddings` | `TcxMargin` (`All`, `Left`, …) | Space around the items; `0` = 2 px |
| `OptionsBehavior.AllowDragDrop` / `Animation` / `ShowPeekFormOnItemHover` | `Boolean`, all `True` | End-user reordering; animation; peek form on hover |

Methods: `HidePeekForm`, `ShowCustomizationForm`.

## Vertical Compact Module Bar Joined with the Ribbon (verified `.dfm`)

On a `TdxRibbonForm` (the Ribbon block comes first). `ilModules` is a 32×32 `TcxImageList`; the bar's own
items are the modules:

```dfm
  object onbModules: TdxNavBarOfficeNavigationBar
    Left = 0
    Top = 127
    Width = 56
    Height = 292
    Align = alLeft
    Images = ilModules
    Items = <
      item
        ImageIndex = 0
        Text = 'Mail'
        Visible = True
      end
      item
        ImageIndex = 1
        Text = 'Calendar'
        Visible = True
      end
      item
        ImageIndex = 2
        Text = 'Contacts'
        Visible = True
      end>
    OptionsBehavior.AllowDragDrop = False
    OptionsView.CompactNavigation = True
    OptionsView.CustomizationButtonVisibility = cbvHidden
    OptionsView.DrawParentBackground = False
    OptionsView.ItemAlignment.Horz = taCenter
    OptionsView.ItemAlignment.Vert = vaTop
    OptionsView.ItemReverseOrder = True
    OptionsView.ItemRotation = bFalse
    OptionsView.ItemSpacing = 1
    OptionsView.Orientation = orVertical
    OptionsView.UseRibbonArea = True
    OptionsView.ShowItemsAsButtons = True
    TabOrder = 1
    OnSelectionChanged = onbModulesSelectionChanged
  end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxControls, dxNavBarOfficeNavigationBar;

procedure TForm1.FormCreate(Sender: TObject);
begin
  onbModules.Items.SelectedItem := onbModules.Items[0];  // raises OnSelectionChanged
end;

procedure TForm1.onbModulesSelectionChanged(Sender: TObject);
begin
  ShowModule(onbModules.Items.SelectedItem.Index);  // your code
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"
#include "dxNavBarOfficeNavigationBar.hpp"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  onbModules->Items->SelectedItem = onbModules->Items->Items[0];
}

void __fastcall TForm1::onbModulesSelectionChanged(TObject *Sender)
{
  ShowModule(onbModules->Items->SelectedItem->Index);
}
```

***

## Mirror a Nav Bar with a Peek Form

`.dfm` shape in mirror mode: `ItemProvider = nbPane` and `Items = <>`
([design-time-dfm.md](design-time-dfm.md)). Hovering a button shows a *peek form* only if
`OnQueryPeekFormContent` returns a control for it (no handler or `AControl = nil` → no peek form):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxControls, dxNavBarOfficeNavigationBar;

procedure TForm1.OfficeNavBarQueryPeekFormContent(ASender: TObject;
  ANavigationItem: IdxNavigationItem; var AControl: TWinControl);
begin
  if ANavigationItem.Text = '&Search' then  // the group's Caption, '&' included
    AControl := pnlSearchPeek;              // a panel that is not parented anywhere visible
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"
#include "dxNavBarOfficeNavigationBar.hpp"

void __fastcall TForm1::OfficeNavBarQueryPeekFormContent(TObject *ASender,
  _di_IdxNavigationItem ANavigationItem, TWinControl *&AControl)
{
  if (ANavigationItem->Text == "&Search")
    AControl = pnlSearchPeek;
}
```

***

The peek control is reparented into the peek form while shown, so use a dedicated control (set its
`Parent := nil` in `FormCreate` if it is designed on the form), not one that is visible elsewhere.
