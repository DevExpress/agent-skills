# Design Time: Child Groups, Separator, Hosted Nav Bar — DevExpress ExpressNavBar (VCL)

A verified `.dfm` with child groups, a separator, and a nav bar hosted in a group control. The minimal form and the NavBar `.dfm` rules are in [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Write child groups, separators, or a bottom-docked group into a `.dfm`
- Host a control (another nav bar) in a group control in a `.dfm`

## Child Groups, Separator, Hosted Nav Bar (verified)

A Hamburger Menu with a child-group hierarchy, a bottom-docked caption-less "Settings" group, and a Navigation
Pane with an Explorer Bar nav bar hosted in a group control (all lines below loaded without errors):

```dfm
  object nbHam: TdxNavBar
    Left = 0
    Top = 0
    Width = 250
    Height = 559
    Align = alLeft
    ActiveGroupIndex = 0
    TabOrder = 0
    View = 21
    OptionsBehavior.Common.AllowChildGroups = True
    OptionsBehavior.Common.AllowSelectLinks = True
    OptionsBehavior.Common.DragDropFlags = []
    OptionsBehavior.HamburgerMenu.DisplayMode = dmOverlay
    OptionsView.HamburgerMenu.ChildLevelIndent = 0
    OptionsView.HamburgerMenu.SpaceBetweenGroups = 5
    OnCustomDraw.LinkSelection = nbHamCustomDrawLinkSelection
    OnGetOverlaySize = nbHamGetOverlaySize
    object nbgMail: TdxNavBarGroup
      Caption = 'Mail'
      OnClick = nbgMailClick
      Links = <
        item
          Item = nbiNewMail
          Position = 0
        end>
      ParentGroupIndex = -1
      Position = 0
    end
    object nbgSettings: TdxNavBarGroup
      Align = vaBottom
      Caption = 'Settings'
      ShowCaption = False
      Links = <
        item
          Item = nbiSettings
          Position = 0
        end>
      ParentGroupIndex = -1
      Position = 1
    end
    object nbgFolders: TdxNavBarGroup
      Caption = 'Folders'
      OptionsExpansion.AllowMultipleGroupExpansion = False
      OptionsExpansion.ShowExpandButton = False
      Links = <
        item
          Item = nbiInbox
          Position = 0
        end>
      ParentGroupIndex = 0
      Position = 1
    end
    object nbgFilter: TdxNavBarGroup
      Caption = 'Filter'
      OptionsExpansion.Expandable = False
      OptionsGroupControl.ShowControl = True
      OptionsGroupControl.UseControl = True
      Links = <>
      ParentGroupIndex = 0
      Position = 2
    end
    object nbiNewMail: TdxNavBarItem
      Caption = 'New mail'
    end
    object nbiSettings: TdxNavBarItem
      Caption = 'Settings'
    end
    object nbiInbox: TdxNavBarItem
      Caption = 'Inbox'
      Enabled = False
    end
    object nbgFilterControl: TdxNavBarGroupControl
      TabOrder = 0
      UseStyle = True
      GroupIndex = 3
      OriginalHeight = 60
      object cbUnread: TCheckBox
        Left = 8
        Top = 8
        Width = 120
        Height = 17
        Caption = 'Unread only'
        TabOrder = 0
      end
    end
  end
  object nbPane: TdxNavBar
    Left = 250
    Top = 0
    Width = 260
    Height = 559
    Align = alLeft
    ActiveGroupIndex = 0
    TabOrder = 1
    View = 15
    OptionsBehavior.NavigationPane.AllowCustomizing = False
    OptionsBehavior.NavigationPane.Collapsible = True
    OptionsView.NavigationPane.MaxVisibleGroups = 2
    object bgComputer: TdxNavBarGroup
      Caption = '&My Computer'
      OptionsGroupControl.ShowControl = True
      OptionsGroupControl.UseControl = True
      Links = <>
    end
    object bgActions: TdxNavBarGroup
      Caption = '&Actions'
      Links = <
        item
          Item = nbiRefresh
        end
        item
          Item = nbSep1
        end
        item
          Item = nbiAbout
        end>
    end
    object nbiRefresh: TdxNavBarItem
      Action = actRefresh
    end
    object nbSep1: TdxNavBarSeparator
    end
    object nbiAbout: TdxNavBarItem
      Caption = 'About'
    end
    object bgComputerControl: TdxNavBarGroupControl
      TabOrder = 0
      UseStyle = True
      GroupIndex = 0
      OriginalHeight = 200
      object nbInner: TdxNavBar
        Left = 0
        Top = 0
        Width = 258
        Height = 200
        Align = alClient
        ActiveGroupIndex = 0
        TabOrder = 0
        View = 14
        OptionsView.ExplorerBar.SpaceBetweenGroups = 4
        object nbInnerGroup1: TdxNavBarGroup
          Caption = 'Tree'
          UseRestSpace = True
          OptionsGroupControl.AllowControlResizing = True
          OptionsGroupControl.ShowControl = True
          OptionsGroupControl.UseControl = True
          Links = <>
        end
        object nbInnerGroup1Control: TdxNavBarGroupControl
          TabOrder = 0
          UseStyle = True
          GroupIndex = 0
          OriginalHeight = 100
          object TreeView1: TTreeView
            Left = 0
            Top = 0
            Width = 200
            Height = 100
            Align = alClient
            TabOrder = 0
          end
        end
      end
    end
  end
  object dxNavBarOfficeNavigationBar1: TdxNavBarOfficeNavigationBar
    Left = 0
    Top = 559
    Width = 900
    Height = 41
    ItemProvider = nbPane
    Items = <>
    TabOrder = 2
    OnQueryPeekFormContent = dxNavBarOfficeNavigationBar1QueryPeekFormContent
  end
  object ActionList1: TActionList
    object actRefresh: TAction
      Caption = 'Refresh'
      OnExecute = actRefreshExecute
    end
  end
```

Form unit additions: `uses … dxNavBarGroupItems, dxNavBarOfficeNavigationBar, Vcl.ActnList, System.Actions, cxControls`
(`IdxNavigationItem` in the peek-form handler); fields for every block (`nbSep1: TdxNavBarSeparator;`,
`dxNavBarOfficeNavigationBar1: TdxNavBarOfficeNavigationBar;`, …). Handler signatures:
[groups-items-and-views.md](groups-items-and-views.md) (`OnGetOverlaySize`), [office-navigation-bar.md](office-navigation-bar.md) (`OnQueryPeekFormContent`) and
[classic-styles.md](classic-styles.md#custom-drawing-oncustomdraw) (`OnCustomDraw.LinkSelection`). C++Builder:
`#include`/`#pragma link` the same units.

The handlers in this form: `nbgMailClick`/`actRefreshExecute(Sender: TObject)`; the other three are shown in
the referenced files.
