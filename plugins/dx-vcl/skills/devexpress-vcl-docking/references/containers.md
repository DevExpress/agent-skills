# Containers and Sites — ExpressDockingLibrary (VCL)

Unit `dxDockControl` for all types/members below. All dock controls descend from `TdxCustomDockControl`.

## When You Need This

- Tab/side containers in code
- Active child, nesting
- Dock/layout/float sites
- Tab strips (`TabsProperties`)
- `TdxDockingManager.Options`

## Dock Control Hierarchy and Layout Rules

| Kind | Class | Created by | Notes |
|---|---|---|---|
| Dock panel | `TdxDockPanel` (`dxDockPanel`) | You | Holds VCL controls |
| Dock site | `TdxDockSite` | You (on the form) | At most two direct children: the docked control and its neighboring layout site. Provides auto hide |
| Layout site | `TdxLayoutDockSite` | Docking to a dock/layout site | Fills the space the docked control leaves; reach it via `Control.LayoutDockSite` |
| Float site | `TdxFloatDockSite` | `MakeFloating` / drag out | Single `Child`; destroyed when the control docks again |
| Tab container | `TdxTabContainerDockSite` | Docking to a panel/container center (`dtClient`) | One child visible at a time; users switch via tabs |
| Horizontal / vertical side container | `TdxHorizContainerDockSite` / `TdxVertContainerDockSite` (from `TdxSideContainerDockSite` ← `TdxContainerDockSite`) | Docking to a left/right or top/bottom edge of a panel/container | Children side by side / stacked |

- Docking to a dock site's edge when it already has docked controls moves those controls (with their layout
  site) into a new layout site next to the newly docked control.
- A new container takes the target's place in the tree and becomes the parent of both controls; docking to
  an existing container adds a child. A container left with one child is destroyed. Docking to a floating
  control always forms a container.
- Sites cannot be docked, resized, closed, show a caption, or auto hide. Never create or free sites/containers.

## Creating and Managing Containers at Runtime

Five existing panels: build a tab container of three and a vertical side container of two, dock both to a
site, then rearrange.

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ATabContainer: TdxTabContainerDockSite;
  ASideContainer: TdxSideContainerDockSite;
begin
  dxDockPanel2.DockTo(dxDockPanel1, dtClient, 1);       // creates a tab container
  ATabContainer := dxDockPanel1.TabContainer;
  if ATabContainer = nil then Exit;
  dxDockPanel3.DockTo(ATabContainer, dtClient, 2);      // add a third tab
  ATabContainer.ActiveChildIndex := dxDockPanel1.DockIndex;   // select the first panel's tab

  dxDockPanel4.DockTo(dxDockPanel5, dtTop, 0);          // creates a vertical side container
  ASideContainer := dxDockPanel4.SideContainer;
  if ASideContainer = nil then Exit;
  ASideContainer.ActiveChildIndex := dxDockPanel4.DockIndex;  // expand (maximize) the top panel

  ASideContainer.DockTo(dxDockSite1, dtRight, 0);
  ATabContainer.DockTo(dxDockSite1, dtBottom, 0);

  // Rearrange: panel 3 leaves the tabs and forms a horizontal side container with them
  dxDockPanel3.DockTo(ATabContainer, dtRight, 1);
  dxDockPanel1.DockTo(ATabContainer, dtClient, 1);      // move panel 1 to the second tab
  ASideContainer.ActiveChildIndex := -1;                // no expanded child
end;
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockPanel2->DockTo(dxDockPanel1, dtClient, 1);       // creates a tab container
TdxTabContainerDockSite *ATabContainer = dxDockPanel1->TabContainer;
if (ATabContainer == NULL) return;
dxDockPanel3->DockTo(ATabContainer, dtClient, 2);      // add a third tab
ATabContainer->ActiveChildIndex = dxDockPanel1->DockIndex;   // select the first panel's tab

dxDockPanel4->DockTo(dxDockPanel5, dtTop, 0);          // creates a vertical side container
TdxSideContainerDockSite *ASideContainer = dxDockPanel4->SideContainer;
if (ASideContainer == NULL) return;
ASideContainer->ActiveChildIndex = dxDockPanel4->DockIndex;  // expand (maximize) the top panel

ASideContainer->DockTo(dxDockSite1, dtRight, 0);
ATabContainer->DockTo(dxDockSite1, dtBottom, 0);

// Rearrange: panel 3 leaves the tabs and forms a horizontal side container with them
dxDockPanel3->DockTo(ATabContainer, dtRight, 1);
dxDockPanel1->DockTo(ATabContainer, dtClient, 1);      // move panel 1 to the second tab
ASideContainer->ActiveChildIndex = -1;                 // no expanded child
```

***

**Merge docked side panels into the center panel's tabs** (verified, for example from a button on the center
panel — the handler may move the panel that holds the button): `LeftPanel.DockTo(CenterPanel, dtClient, 0)`,
then `RightPanel.DockTo(CenterPanel.TabContainer, dtClient, -1)` and
`CenterPanel.TabContainer.ActiveChildIndex := CenterPanel.DockIndex`. The left/right areas collapse and the tab
container takes the center panel's place (here: the whole site). Nothing happens if the center panel has
`AllowDockClients` without `dtClient` (Visual Studio-like recipe in getting-started.md).

| Member | Description |
|---|---|
| `TabContainer` / `SideContainer` | Container this control is a direct child of, or `nil` |
| `ParentDockControl` | Immediate parent dock control (site or container) |
| `DockIndex` (read-only) | Index within the parent; assign to `ActiveChildIndex` to activate the control |
| `Children[I]`/`ChildCount`, `ValidChildren[I]`/`ValidChildCount` | All direct children / only valid (for example, visible) ones |
| `TdxContainerDockSite.ActiveChild` / `ActiveChildIndex` | Selected tab or expanded side-container child; out-of-range index (such as `-1`) → none |
| `TdxContainerDockSite.OnActiveChildChanged` | Active child changed |

Calling `Activate` on a tab container's child activates the container and selects that tab.

## Tab Container Tabs (`TabsProperties`)

`TdxTabContainerDockSite.TabsProperties` (a `TdxDockingTabControlProperties`; value types in unit `cxPC`)
configures the tab strip. A caption-less tab container is the usual **tabbed document area** (verified `.dfm`:
[design-time-dfm-containers.md](design-time-dfm-containers.md#ide-style-form-with-containers-verified)).

| Member | Description |
|---|---|
| `TabPosition` | `tpBottom` (default for docking), `tpTop`, `tpLeft`, `tpRight` |
| `CloseButtonMode` | Close button **on tabs**: `cbmNone` (default), `cbmActiveTab`, `cbmEveryTab`, `cbmActiveAndHoverTabs` |
| `CloseTabWithMiddleClick` | Middle-click on a tab closes it |
| `Options` (`TcxPCOptions`) | Default `[pcoAlwaysShowGoDialogButton, pcoGradient, pcoGradientClientArea, pcoRedrawOnResize]`; `pcoCloseButton` = one close button in the tab strip's header (closes the active tab), `pcoGoDialog` = drop-down list of all tabs, `pcoNoArrows`, `pcoSort` |
| `MultiLine`, `HotTrack`, `TabWidth`/`TabHeight`, `Style` | Tab strip layout and look |
| Container `ShowCaption` | `False` = no caption bar above the tabs (document area) |
| Container `AutoHideBarExpandAllTabs` | Auto hidden container: the auto hide bar shows every tab's caption, not only the active one's |

A tab close button (and a middle click) calls the tab's panel **`Close`**: `OnCloseQuery`/`OnClose` fire and
the panel hides, or undocks/frees with `doUndockOnClose`/`doFreeOnClose` ([runtime-docking.md](runtime-docking.md#show-hide-close-create-and-destroy)).
`Visible := True` brings a closed (hidden) tab back into the same container (verified) — see
[runtime-docking.md](runtime-docking.md#show-and-activate-a-tool-window-view-menu).
For tab containers created later by docking, set the same members in
`TdxDockingManager.DefaultTabContainerSiteProperties` ([below](#default-settings-of-new-containers)).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxPC;

with dxTabContainerDockSite1 do
begin
  ShowCaption := False;                                    // document area: tabs only
  TabsProperties.TabPosition := tpTop;
  TabsProperties.CloseButtonMode := cbmEveryTab;
  TabsProperties.CloseTabWithMiddleClick := True;
  TabsProperties.Options := TabsProperties.Options + [pcoGoDialog];
end;
dxTabContainerDockSite2.AutoHideBarExpandAllTabs := True; // auto hidden group: all captions on the bar
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxPC.hpp"

dxTabContainerDockSite1->ShowCaption = false;              // document area: tabs only
TdxDockingTabControlProperties *ATabs = dxTabContainerDockSite1->TabsProperties;
ATabs->TabPosition = Cxpc::tpTop;                        // Vcl.ComCtrls also declares tpTop
ATabs->CloseButtonMode = cbmEveryTab;
ATabs->CloseTabWithMiddleClick = true;
ATabs->Options = ATabs->Options << pcoGoDialog;
dxTabContainerDockSite2->AutoHideBarExpandAllTabs = true;  // auto hidden group: all captions on the bar
```

***

## Docking Manager Options

`TdxDockingManager.Options: TdxDockingOptions` (set of `TdxDockingOption`). ✓ = in the default set.

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockingManager1.Options := dxDockingManager1.Options + [doSideContainerCanInSideContainer] - [doDblClickDocking];
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockingManager1->Options = dxDockingManager1->Options << doSideContainerCanInSideContainer >> doDblClickDocking;
```

***

| Option | Default | Effect |
|---|:---:|---|
| `doTabContainerCanInSideContainer` | ✓ | A tab container can be a side container's child |
| `doSideContainerCanInSideContainer` | | A side container can be a child of a side container of the other orientation (same-orientation docking always merges children; without this option, mixed ones merge into the target's kind) |
| `doSideContainerCanInTabContainer` | | A side container can be a tab container's child |
| `doTabContainerHasCaption` | ✓ | Docked tab container shows a caption if its `ShowCaption = True` (users drag a container only by its caption; floating containers always show one) |
| `doSideContainerHasCaption` | | A side container nested in a side container of the other orientation shows a caption |
| `doTabContainerCanClose` / `doSideContainerCanClose` | – / ✓ | Close button closes the whole container; otherwise only the active child (side container with none expanded: first valid child) |
| `doTabContainerCanAutoHide` / `doSideContainerCanAutoHide` | ✓ | Auto Hide button hides the whole container; otherwise only the active child |
| `doDblClickDocking` | ✓ | Caption/tab double-click floats and restores |
| `doActivateAfterDocking` | ✓ | A control is activated after it is docked |
| `doFloatingOnTop` | ✓ | Float forms stay on top (`fsStayOnTop`) |
| `doRedrawOnResize` | ✓ | Redraw container children on resize (transparent controls) |
| `doImmediatelyHideOnAutoHide` / `doHideAutoHideIfActive` | | Hide at once (no slide) when auto hide is enabled / hide an active auto hidden control when the mouse leaves |
| `doUseCaptionAreaToClientDocking` | | Form tabs by dropping on the target's caption instead of its center |
| `doFillDockingSelection` | | Fill the docking frame with `clHighlight` |
| `doUndockOnClose` / `doFreeOnClose` | | Close button / `Close` undocks / frees the control instead of hiding it — use `doFreeOnClose` for dynamic panels |

## Default Settings of New Containers

`TdxDockingManager.DefaultTabContainerSiteProperties`, `DefaultHorizContainerSiteProperties`,
`DefaultVertContainerSiteProperties`, `DefaultLayoutSiteProperties`, and `DefaultFloatSiteProperties` apply only
to sites/containers created afterwards, and only while `UseDefaultSitesProperties = True` (default). Example —
tabs on top (`tpTop` needs unit `cxPC`): `DefaultTabContainerSiteProperties.TabsProperties.TabPosition := tpTop`
(full sample in [runtime-docking.md](runtime-docking.md#create-document-panels-dynamically-and-close-them)).

## Troubleshooting

- **Panels merge into tabs instead of side by side**: you docked to the center (`dtClient`); dock to an edge.
- **`TabContainer`/`SideContainer` is `nil`**: the control is not a container's direct child — inspect `ParentDockControl`.
- **A container vanished after `UnDock`/`Close`**: expected when only one child remained.
