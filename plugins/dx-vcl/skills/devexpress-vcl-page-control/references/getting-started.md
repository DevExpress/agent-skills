# Getting Started — DevExpress ExpressPageControl (VCL)

Units: see [Required Units](../SKILL.md#required-units). Code that adds pages:
[Quick Start](../SKILL.md#quick-start--add-pages-in-code). Pages and tabs declared in the `.dfm`:
[design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Choose a page control, a tab control, or a tabbed layout group
- Refresh a tab control's shared area in `OnChange`
- Create a page control in code

## Page Control or a Tabbed Layout Group?

If the tabs split a form of captioned editors and buttons into pages, prefer a **tabbed group of
`TdxLayoutControl`** (`devexpress-vcl-layout` skill): captions, alignment, and high-DPI sizing are handled for
all pages, and any control (a grid, a frame) can fill a page through a layout item with `ahClient`/`avClient`.
Its `TabbedOptions` (`TdxLayoutTabbedOptions`) share the tab engine with `TcxPageControl`: tab position,
rotation, multi-line rows, tab size, caption alignment, `Options`, `NavigatorPosition`, `HotTrack`,
`ShowFrame`, `CloseButtonMode`, `CloseTabWithMiddleClick`.

Use a separate `TcxPageControl` / `TcxTabControl` when you need what `TdxLayoutTabbedOptions` keeps protected:

| Feature | Members |
|---|---|
| A painting style of its own | `Properties.Style`, `SetStyleByStyleName` (a tabbed group follows the layout's look & feel) |
| Custom buttons, the New tab button | `Properties.CustomButtons`, `NewButtonMode` ([buttons-drag-and-hints.md](buttons-drag-and-hints.md)) |
| Tab drag and drop, tab hints | `AllowTabDragDrop`, `ShowTabHints` ([buttons-drag-and-hints.md](buttons-drag-and-hints.md)) |
| Owner-drawn tabs, hot images, slants | `OwnerDraw`, `OnDrawTabEx`, `HotImages`, `TabSlants` |
| Multi-select, per-tab color/enabled state | `MultiSelect`, `TcxTab.Color`, `TcxTab.Enabled` |
| Shrink tabs instead of scrolling | `TabsScroll` |
| One shared area for all tabs (tabs = records) | `TcxTabControl` — a tabbed group has no equivalent |

## Page Control vs. Tab Control

- **`TcxPageControl`**: each page is a `TcxTabSheet` with its own tab. A page's controls (nested in the
  sheet's `.dfm` block) are shown only when that page is active. Tab images: assign a `TImageList` to
  `Properties.Images` ([tab-appearance.md](tab-appearance.md#tab-images)).
- **`TcxTabControl`**: tabs are `Properties.Tabs`, one caption per line (`.dfm`: `Properties.Tabs.Strings`),
  over a single client area. Shared controls (for example, a `TLabel` and `TEdit`) are nested directly in the
  control. Handle `OnChange` to refresh them:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTabControl1Change(Sender: TObject);
begin
  Edit1.Text := IntToStr(cxTabControl1.Properties.TabIndex);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTabControl1Change(TObject *Sender)
{
  Edit1->Text = IntToStr(cxTabControl1->Properties->TabIndex);
}
```

***

Data-bound variant (tabs = dataset records): [managing-pages.md](managing-pages.md#display-dataset-records-in-a-tab-control).

## Create the Control Entirely in Code

`TcxPageControl` has only the inherited `Create(AOwner)` constructor. Set `Parent` (and usually
`Align := alClient`) so it appears; pages need only `PageControl` assigned, not `Parent`/`Align`.
Complete units: [examples/quickstart.pas](../examples/quickstart.pas) /
[examples/quickstart.cpp](../examples/quickstart.cpp). In C++Builder add `#pragma link "cxPC"`.
