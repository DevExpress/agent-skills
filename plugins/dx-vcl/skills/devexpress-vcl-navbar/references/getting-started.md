# Getting Started — DevExpress ExpressNavBar (Delphi & C++Builder)

Code equivalent of the whole layout: [SKILL.md Quick Start](../SKILL.md#quick-start--groups-items-links-images-view); complete
runtime-created units: [quickstart.pas](../examples/quickstart.pas) / [quickstart.cpp](../examples/quickstart.cpp).

## When You Need This

- A typical layout (groups, items, links, view, image lists)
- The control in code
- A panel per clicked item

## Typical Layout

Each row is a `.dfm` setting ([design-time-dfm.md](design-time-dfm.md)) or the equivalent code.

| # | Setting |
|---|---|
| 1 | One `TdxNavBar` on the form, `Align = alLeft`. |
| 2 | One `TdxNavBarGroup` per group, with its `Caption` (and `Name`). |
| 3 | One `TdxNavBarItem` per item, linked into groups (`.dfm`: the group's `Links`; code: `Group.CreateLink`). One item may be linked into several groups. |
| 4 | `View` — for example `HamburgerMenu` (`.dfm`: `View = 21`; code: `dxNavBarViewsFactory.GetIDFromName('HamburgerMenu')`), optionally with `OptionsView.HamburgerMenu.NavigationPaneMode := npmFull` (see [Hamburger Menu options](groups-items-and-views.md#hamburger-menu--accordion)). |
| 5 | Two `TImageList`s: 16x16 → `OptionsImage.SmallImages`; 32x32 (`Width`/`Height` = 32) → `OptionsImage.LargeImages`. |
| 6 | Set items' `SmallImageIndex`/`LargeImageIndex`. For a group whose links should show 32x32 icons, set `LinksUseSmallImages := False`; for a group header with a large icon, `UseSmallImages := False` + `LargeImageIndex`. |
| 7 | `ActiveGroupIndex` selects the initially active group (Side Bar / Navigation Pane / Hamburger views). |
| 8 | Handle each item's `OnClick` (below); set `OptionsBehavior.Common.AllowSelectLinks := True` to highlight the clicked item. |

## Creating the control in code

`TdxNavBar` is a visual control: besides `Create(Self)` / `new TdxNavBar(this)`, assign `Parent` (and usually
`Align`/`Width`) or it never appears — see the examples. In C++Builder add `#pragma link "dxNavBar"` and
`#pragma link "dxNavBarCollns"` when the control is not declared in the `.dfm` (or on linker errors).

## Show a panel when an item is clicked

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AVisiblePanel: TPanel;

procedure MakeVisible(APanel: TPanel);
begin
  if AVisiblePanel <> APanel then
  begin
    if AVisiblePanel <> nil then
      AVisiblePanel.Visible := False;
    APanel.Visible := True;
    AVisiblePanel := APanel;
  end;
end;

procedure TForm3.ProductsClick(Sender: TObject); // Products item's OnClick
begin
  MakeVisible(pnlProducts);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TPanel *AVisiblePanel = nullptr;

void __fastcall MakeVisible(TPanel *APanel)
{
  if (AVisiblePanel != APanel)
  {
    if (AVisiblePanel != nullptr)
      AVisiblePanel->Visible = false;
    APanel->Visible = true;
    AVisiblePanel = APanel;
  }
}

void __fastcall TForm3::ProductsClick(TObject *Sender) // Products item's OnClick
{
  MakeVisible(pnlProducts);
}
```

***

In code, wire it with `Products.OnClick := ProductsClick;` (C++: `Products->OnClick = ProductsClick;`). One
handler for all links instead: `OnLinkClick` — see [groups-items-and-views.md](groups-items-and-views.md#clicking-and-selecting-links).
