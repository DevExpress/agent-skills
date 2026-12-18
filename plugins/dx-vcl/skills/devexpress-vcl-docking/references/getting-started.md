# Getting Started — ExpressDockingLibrary (Delphi and C++Builder)

Units/includes: [Required Units](../SKILL.md#required-units). Complete units that create a site and two
panels in code: [examples/quickstart.pas](../examples/quickstart.pas), [examples/quickstart.cpp](../examples/quickstart.cpp).

## When You Need This

- A form in the `.dfm` or in code
- A Visual-Studio-like main form
- Docking in an MDI parent

## Form Setup

1. (Optional) A `TdxDockingManager` for centralized settings — one manager serves its own form, and the first
   one registered is the default for forms without a manager.
2. A `TdxDockSite` with `Align = alClient` (or an edge site, see the MDI recipe).
3. `TdxDockPanel`s docked to the site, with VCL controls placed on them as on a form. A panel with no dock site
   on its form floats.

In the `.dfm`, declare the complete docked tree as the IDE writes it — [design-time-dfm.md](design-time-dfm.md).
In code, all three use the plain `Create(AOwner)` constructor; set the site's `Parent`/`Align` yourself, then
dock panels with `DockTo` (a `dtClient` panel first). A manager creates no sites by itself. Use one approach
per form — see [SKILL.md Core Rules](../SKILL.md#core-rules).

## Recipe: Visual Studio-like Main Form

A dock site fills the form; one caption-less panel docked to its client area holds the document (e.g. a
memo with `Align = alClient`) and accepts no docking, so tool panels dock only to the site's edges, form
containers among themselves, float, and auto hide. The site also blocks its top edge:

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockSite1.Align := alClient;
DocPanel.DockTo(dxDockSite1, dtClient, 0);   // before any other panel: dtClient needs an empty site
DocPanel.ShowCaption := False;
DocPanel.AllowDockClients := [];   // no containers with the document panel
dxDockSite1.AllowDockClients := dxDockSite1.AllowDockClients - [dtTop];
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockSite1->Align = alClient;
DocPanel->DockTo(dxDockSite1, dtClient, 0);   // before any other panel: dtClient needs an empty site
DocPanel->ShowCaption = false;
DocPanel->AllowDockClients = TdxDockingTypes();   // no containers with the document panel
dxDockSite1->AllowDockClients = dxDockSite1->AllowDockClients >> dtTop;
```

***

## Recipe: MDI Parent Form

A client-aligned dock site would hide MDI child windows. Use a zero-width edge site with `AutoSize`
instead: it stretches to fit the controls docked to it (docking works through its dock zones even at
width 0) and shrinks back when they auto hide. Add more such sites at other edges as needed. This also
works for non-MDI forms.

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockSite1.Align := alLeft;
dxDockSite1.AutoSize := True;   // set while nothing is docked to the site
dxDockSite1.Width := 0;
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockSite1->Align = alLeft;
dxDockSite1->AutoSize = true;   // set while nothing is docked to the site
dxDockSite1->Width = 0;
```

***

Next: dock/float panels in code — [runtime-docking.md](runtime-docking.md); tabs and side-by-side groups —
[containers.md](containers.md).
