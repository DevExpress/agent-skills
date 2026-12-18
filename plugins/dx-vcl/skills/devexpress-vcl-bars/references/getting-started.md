# Getting Started with DevExpress ExpressBars (VCL)

## When You Need This

- Start a form: the `.dfm` path, or the manager and status bar in code
- C++ idioms

## Design Time (the `.dfm`)

Write the components into the form's `.dfm` — verified form (format rules:
[dfm-format-rules.md](dfm-format-rules.md)):
[design-time-dfm.md](design-time-dfm.md); managers, bars, items, Ribbon tabs/groups, status bar panels:
[generating-components-in-dfm.md](generating-components-in-dfm.md).

1. One `TdxBarManager` per form/frame; its toolbars and items are nested component blocks inside it.
2. Ribbon UI: also a `TdxRibbon` with `BarManager` set to the manager — see [ribbon.md](ribbon.md#design-time-setup-the-dfm).
   The form **must** derive from `TdxRibbonForm`: write `SupportNonClientDrawing = True` in the Ribbon's block, and
   in the same change set `DisableAero` to true in the form's `FormCreate` (public, so code only). If the form has no
   `FormCreate`, add the handler and `OnCreate = FormCreate` to the form's `.dfm` block
   ([checklist](ribbon.md#ribbon-form--required-for-every-ribbon)).
   - Delphi: change `class(TForm)` to `class(TdxRibbonForm)`, add `dxRibbonForm` to `uses`; `DisableAero := True;`.
   - C++Builder: `#include "dxRibbonForm.hpp"` + `class TMainForm : public TdxRibbonForm` in the `.h`;
     `: TdxRibbonForm(Owner)` + `#pragma link "dxRibbonForm"` in the `.cpp`; `DisableAero = true;`. A new handler is
     declared `void __fastcall FormCreate(TObject *Sender);` in `__published`.
3. Status bar: a `TdxStatusBar`, or a `TdxRibbonStatusBar` on Ribbon forms ([status-bar.md](status-bar.md)).

The IDE adds the units of dropped components to `uses` (C++Builder: `#include` + `#pragma link`); when you write
the `.dfm` yourself, add every unit yourself ([Required Units](../SKILL.md#required-units)).

## In Code

`TdxBarManager.Create(Self)` (form as owner) is all the setup needed: the manager creates its dock controls
on the owner's edges immediately, so `DockingStyle := dsTop` works right away. A code-created `TdxStatusBar`
needs only `Parent := Self` — its constructor already sets `Align := alBottom` (bottom edge, height 20).

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxBar;

ABarManager := TdxBarManager.Create(Self);   // Self = owner form; dock controls are created automatically
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#pragma link "dxBar"       // required when no .dfm in the project declares a TdxBarManager
TdxBarManager *ABarManager = new TdxBarManager(this);   // this = owner form; dock controls are created automatically
```

***

C++Builder: add `#include` + `#pragma link` for every unit whose classes you create only at runtime (`dxRibbon`,
`dxStatusBar`, `dxRibbonStatusBar`, `cxBarEditItem`, the editor's unit, `dxOfficeSearchBox`, ...). C++ idioms
used throughout this skill: `->` access, `__classid(TClass)` for class references (`PanelStyleClass`,
`PropertiesClass`, `ItemLinks->AddItem`), set syntax `TdxStatusBarKeyboardStates() << dxksCapsLock`,
`Bars->Items[i]` instead of Delphi's default-indexer `Bars[i]`, and `__fastcall` event handlers.

Complete units (manager, toolbar, button with `OnClick`, status bar): [examples/quickstart.pas](../examples/quickstart.pas),
[examples/quickstart.cpp](../examples/quickstart.cpp). Toolbar/button snippet:
[SKILL.md Quick Start](../SKILL.md#quick-start--toolbar-with-a-button).

## Related References

- Reuse one command in several places, main menu, positioning: [toolbars-and-buttons.md](toolbars-and-buttons.md)
- Ribbon: [ribbon.md](ribbon.md) · Status bar panels: [status-bar.md](status-bar.md)
- Context menus and saving layout: [popup-menus-and-persistence.md](popup-menus-and-persistence.md)
