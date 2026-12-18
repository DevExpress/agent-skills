# Design Time: IDE-Style Form with Containers — DevExpress ExpressDocking Library (VCL)

A verified `.dfm` with side and tab containers. The minimal docking form and the docking `.dfm` rules are in [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Write side containers, tab containers, or a tabbed document area into a `.dfm`
- Compare a hand-written container block with a verified one

## IDE-Style Form with Containers (verified)

A RAD Studio/Visual Studio-style shell: a vertical side container on the left (Structure above Object
Inspector), a caption-less **tab container as the document area** (tabs on top, a close button on every
tab), and an **auto hidden tab container** at the bottom of the document area (Messages, Watches). Plus a
manager with the VS2005 dock style and a context-menu handler on every panel
([dock-context-menu.md](dock-context-menu.md#context-menu-for-dock-controls)). Form header as in the minimal
form; units `dxDockControl`, `dxDockPanel` (`cxPC` only when code uses `tp*`/`cbm*`/`pco*` values).

```dfm
  object dxDockSite1: TdxDockSite
    Left = 0
    Top = 0
    Width = 800
    Height = 500
    Align = alClient
    DockingType = 5
    OriginalWidth = 800
    OriginalHeight = 500
    object dxLayoutDockSite3: TdxLayoutDockSite
      DockingType = 0
      OriginalWidth = 300
      OriginalHeight = 200
      object dxLayoutDockSite2: TdxLayoutDockSite
        DockingType = 0
        OriginalWidth = 300
        OriginalHeight = 200
        object dxLayoutDockSite1: TdxLayoutDockSite
          DockingType = 0
          OriginalWidth = 300
          OriginalHeight = 200
        end
        object dxTabContainerDockSite1: TdxTabContainerDockSite
          ActiveChildIndex = 0
          ShowCaption = False
          TabsProperties.CloseButtonMode = cbmEveryTab
          TabsProperties.CloseTabWithMiddleClick = True
          TabsProperties.TabPosition = tpTop
          DockingType = 0
          OriginalWidth = 470
          OriginalHeight = 285
          object dpWelcome: TdxDockPanel
            Caption = 'Welcome Page'
            OnContextPopup = DockPanelContextPopup
            DockingType = 0
            OriginalWidth = 470
            OriginalHeight = 285
          end
          object dpUnit1: TdxDockPanel
            Caption = 'Unit1.pas'
            OnContextPopup = DockPanelContextPopup
            DockingType = 0
            OriginalWidth = 470
            OriginalHeight = 285
          end
        end
      end
      object dxTabContainerDockSite2: TdxTabContainerDockSite
        Height = 160
        ActiveChildIndex = 0
        AutoHide = True
        AutoHideBarExpandAllTabs = True
        AutoHidePosition = 3
        DockingType = 4
        OriginalWidth = 180
        OriginalHeight = 160
        object dpMessages: TdxDockPanel
          Caption = 'Messages'
          OnContextPopup = DockPanelContextPopup
          DockingType = 0
          OriginalWidth = 180
          OriginalHeight = 160
        end
        object dpWatches: TdxDockPanel
          Caption = 'Watches'
          OnContextPopup = DockPanelContextPopup
          DockingType = 0
          OriginalWidth = 180
          OriginalHeight = 160
        end
      end
    end
    object dxVertContainerDockSite1: TdxVertContainerDockSite
      Width = 220
      ActiveChildIndex = -1
      DockingType = 1
      OriginalWidth = 220
      OriginalHeight = 300
      object dpStructure: TdxDockPanel
        Height = 200
        Caption = 'Structure'
        OnContextPopup = DockPanelContextPopup
        DockingType = 2
        OriginalWidth = 220
        OriginalHeight = 200
      end
      object dpInspector: TdxDockPanel
        Height = 300
        Caption = 'Object Inspector'
        OnContextPopup = DockPanelContextPopup
        DockingType = 2
        OriginalWidth = 220
        OriginalHeight = 300
      end
    end
  end
  object dxDockingManager1: TdxDockingManager
    Color = clBtnFace
    DockStyle = dsVS2005
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = []
    Options = [doActivateAfterDocking, doDblClickDocking, doFloatingOnTop, doTabContainerHasCaption, doTabContainerCanAutoHide, doSideContainerCanClose, doSideContainerCanAutoHide, doRedrawOnResize, doFillDockingSelection]
    OnLayoutChanged = dxDockingManager1LayoutChanged
  end
```

Fields: `dxDockSite1`, `dxLayoutDockSite1`…`3`, `dxTabContainerDockSite1`/`2`, `dxVertContainerDockSite1`,
the six `dp*` panels, `dxDockingManager1`; handlers `DockPanelContextPopup(Sender: TObject; MousePos: TPoint;
var Handled: Boolean)` and `dxDockingManager1LayoutChanged(Sender: TdxCustomDockControl)`. Loads as left
column 220 px (Structure/Inspector split ≈ 200:300), document tabs filling the rest, and a bottom auto hide
bar with both tab captions. How the tree maps to docking: the container (not its panels) takes the edge
`DockingType`; panels of a vertical container use `DockingType = 2` and split the height by their `Height`;
panels of a tab container use `0`. Auto hide is set on the **container** (`AutoHide`, `AutoHidePosition`,
`AutoHideBarExpandAllTabs`), not on its panels. The IDE additionally writes `Visible = False`/`Width = 0` for
an auto hidden container and `AllowFloating = True`, `AutoHide = False`, `…Buttons = <>` defaults everywhere —
all optional.
