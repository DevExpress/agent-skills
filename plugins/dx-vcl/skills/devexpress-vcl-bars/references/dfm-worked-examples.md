# ExpressBars `.dfm` Worked Examples — DevExpress ExpressBars (VCL)

Complete `.dfm` blocks for toolbars, Ribbons, status bars, and bar edit items, plus form-load troubleshooting. The rules these blocks follow are in [generating-components-in-dfm.md](generating-components-in-dfm.md).

## When You Need This

- Copy a complete toolbar, Ribbon, status bar, or `TcxBarEditItem` block into a `.dfm`
- Find which reference holds another verified ExpressBars block
- Fix a form-load error in a hand-written ExpressBars `.dfm`

## Worked Examples

Each snippet below omits the enclosing `object FormN: TFormN ... end` block for brevity — in a real
`.dfm`, `dxBarManager1`/`dxRibbon1`/`dxStatusBar1` are themselves nested one level further in, as owned
components of the form.

### A toolbar with two buttons

Verified `.dfm`:

```dfm
object dxBarManager1: TdxBarManager
  Left = 40
  Top = 40
  PopupMenuLinks = <>
  object dxBar1: TdxBar
    Caption = 'Standard'
    DockingStyle = dsTop
    Visible = True
    ItemLinks = <
      item
        Visible = True
        ItemName = 'dxBarButton1'
      end
      item
        Visible = True
        ItemName = 'dxBarButton2'
      end>
  end
  object dxBarButton1: TdxBarButton
    Caption = '&New'
    Category = 0
    OnClick = dxBarButton1Click
  end
  object dxBarButton2: TdxBarButton
    Caption = '&Open'
    Category = 0
    OnClick = dxBarButton2Click
  end
end
```

These samples are minimal. A `TdxBar` saved by the IDE carries more published properties, all valid in a
hand-written `.dfm` and all optional: `CaptionButtons = <>` (caption buttons; on a Ribbon toolbar, the
group's dialog launcher), `DockedLeft`/`DockedTop`, `FloatLeft`/`FloatTop`/`FloatClientWidth`/
`FloatClientHeight`, `OneOnRow`, `Row`, `UseOwnFont`, `WholeRow`. Seeing one of them in an existing form is
not a sign of an error — keep it.

### A Ribbon with one tab, one group, one toolbar

Verified `.dfm`:

```dfm
object dxBarManager1: TdxBarManager
  Left = 40
  Top = 40
  PopupMenuLinks = <>
  object dxBarManager1Bar1: TdxBar
    Caption = 'Home'
    Visible = True
    ItemLinks = <
      item
        Visible = True
        ItemName = 'dxBarLargeButton1'
      end>
  end
  object dxBarManager1Bar2: TdxBar
    Caption = 'Quick Access Toolbar'
    Visible = True
    ItemLinks = <
      item
        Visible = True
        ItemName = 'dxBarLargeButton1'
      end>
  end
  object dxBarLargeButton1: TdxBarLargeButton
    Caption = '&New'
    Category = 0
    OnClick = dxBarLargeButton1Click
  end
end
object dxRibbon1: TdxRibbon
  Left = 0
  Top = 0
  BarManager = dxBarManager1
  Style = rsOffice365
  SupportNonClientDrawing = True
  QuickAccessToolbar.Toolbar = dxBarManager1Bar2
  object dxRibbon1Tab1: TdxRibbonTab
    Active = True
    Caption = 'Home'
    Index = 0
    Groups = <
      item
        ToolbarName = 'dxBarManager1Bar1'
      end>
  end
end
```

`Style = rsOffice365` is what a design-time drop saves; without the line the Ribbon loads as `rs2007`. The QAT
bar links the same item as the group (one command, two links).

A toolbar shown in a Ribbon group, the QAT, or a tab-area container is written with `Visible = True` — that is
what the IDE saves. (The `Visible := False` … `Visible := True` sequence in [ribbon.md](ribbon.md) is a
*code-only* trick against flicker while docking at run time; it has no `.dfm` equivalent — see
[A `.dfm` Stores Final State](generating-components-in-dfm.md#a-dfm-stores-final-state--do-not-transcribe-code-steps).) DFM text has no
comment syntax. The form that contains this `.dfm` must be declared `class(TdxRibbonForm)` in its
`.pas`/`.h` (`uses dxRibbonForm`), with `DisableAero := True` in its `FormCreate` (public — never in the
`.dfm`) — the `.dfm` itself does not name the ancestor, so this change lives in the
source file, not here ([Ribbon Form](ribbon.md#ribbon-form--required-for-every-ribbon)).

### A status bar with a text panel and a state-indicator panel

Verified `.dfm`:

```dfm
object dxStatusBar1: TdxStatusBar
  Left = 0
  Top = 300
  Width = 635
  Panels = <
    item
      PanelStyleClassName = 'TdxStatusBarStateIndicatorPanelStyle'
      PanelStyle.Indicators = <
        item
          IndicatorType = sitRed
        end>
      Width = 20
    end
    item
      PanelStyleClassName = 'TdxStatusBarTextPanelStyle'
      Text = 'Ready'
      Fixed = False
    end>
end
```

### A Ribbon status bar with a toolbar panel (verified)

The Toolbar Panel style exists only on `TdxRibbonStatusBar` (unit `dxRibbonStatusBar`, which also declares
`TdxStatusBarToolbarPanelStyle`); a `TdxRibbon` is optional (`Ribbon = dxRibbon1` only syncs the paint style).
Three parts, all required:

- the panel names its toolbar by string: `PanelStyle.ToolbarName = '<bar Name>'` — not `PanelStyle.Toolbar`
  (the code-time object property), unlike the container panel's `PanelStyle.Container = <name>` reference;
- the `TdxBar` is an `object` block inside the `TdxBarManager` block with **no `DockingStyle`/`DockControl`
  line** — the status bar docks it — and `Visible = True`; it must not be docked anywhere else;
- every item is its own block in the manager; the bar and a submenu (`TdxBarSubItem`) reach items through
  `ItemLinks` by `ItemName`.

A toolbar with a **Reset** button, a **State** submenu, and a spin editor (`TcxBarEditItem`):

```dfm
  object dxRibbonStatusBar1: TdxRibbonStatusBar
    Left = 0
    Top = 277
    Width = 600
    Height = 23
    Panels = <
      item
        PanelStyleClassName = 'TdxStatusBarTextPanelStyle'
        Text = 'Ready'
        Fixed = False
      end
      item
        PanelStyleClassName = 'TdxStatusBarToolbarPanelStyle'
        PanelStyle.ToolbarName = 'tbStatus'
        Width = 260
      end>
  end
  object dxBarManager1: TdxBarManager
    Left = 24
    Top = 40
    PopupMenuLinks = <>
    object tbStatus: TdxBar
      Caption = 'Status'
      CaptionButtons = <>
      DockedLeft = 0
      DockedTop = 0
      FloatLeft = 0
      FloatTop = 0
      FloatClientWidth = 0
      FloatClientHeight = 0
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnReset'
        end
        item
          Visible = True
          ItemName = 'siState'
        end
        item
          Visible = True
          ItemName = 'beiQuantity'
        end>
      OneOnRow = True
      Row = 0
      UseOwnFont = False
      Visible = True
      WholeRow = False
    end
    object btnReset: TdxBarButton
      Caption = 'Reset'
      Category = 0
      OnClick = btnResetClick
    end
    object siState: TdxBarSubItem
      Caption = 'California'
      Category = 0
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnCalifornia'
        end
        item
          Visible = True
          ItemName = 'btnTexas'
        end>
    end
    object btnCalifornia: TdxBarButton
      Caption = 'California'
      Category = 0
      OnClick = StateClick
    end
    object btnTexas: TdxBarButton
      Caption = 'Texas'
      Category = 0
      OnClick = StateClick
    end
    object beiQuantity: TcxBarEditItem
      Caption = 'Qty'
      Category = 0
      ShowCaption = True
      Width = 60
      PropertiesClassName = 'TcxSpinEditProperties'
    end
  end
```

Form class: one field per block (`dxRibbonStatusBar1: TdxRibbonStatusBar; dxBarManager1: TdxBarManager;
tbStatus: TdxBar; btnReset, btnCalifornia, btnTexas: TdxBarButton; siState: TdxBarSubItem;
beiQuantity: TcxBarEditItem;`) and the two handlers (`procedure btnResetClick(Sender: TObject);`,
`procedure StateClick(Sender: TObject);` — for example, `siState.Caption := (Sender as TdxBarButton).Caption`).
Units: `dxBar`, `dxStatusBar`, `dxRibbonStatusBar`, `cxBarEditItem`, `cxSpinEdit`, `cxEdit`, `cxClasses`
(C++: `#include`/`#pragma link` each). Without `dxRibbonStatusBar` linked, loading fails with
`Error reading … PanelStyle.ToolbarName: Invalid property path.` ([pitfall](generating-components-in-dfm.md#pitfall-propertiesclassname-and-panelstyleclassname-need-the-class-linked-in)).

### A status bar container panel hosting a control

The container (`TdxStatusBarContainerControl`, unit `dxStatusBar`) is a real named child of the status bar;
the panel points to it through `PanelStyle.Container`, and the hosted control is nested inside it. Declare
`dxStatusBar1Container1: TdxStatusBarContainerControl;` and `cxButton1: TcxButton;` in the form class
(`uses dxStatusBar, cxButtons`).

Verified `.dfm`:

```dfm
object dxStatusBar1: TdxStatusBar
  Left = 0
  Top = 180
  Width = 400
  Height = 20
  Panels = <
    item
      PanelStyleClassName = 'TdxStatusBarContainerPanelStyle'
      PanelStyle.Container = dxStatusBar1Container1
      Width = 100
    end>
  object dxStatusBar1Container1: TdxStatusBarContainerControl
    Left = 0
    Top = 0
    Width = 100
    Height = 20
    object cxButton1: TcxButton
      Left = 0
      Top = 0
      Width = 100
      Height = 20
      Align = alClient
      Caption = 'Details'
      TabOrder = 0
      OnClick = cxButton1Click
    end
  end
end
```

Unlike code, loading a `.dfm` does not auto-create the container, so all three parts are required.
`PanelStyle.Container` is an object reference (no quotes), unlike the toolbar panel's
`PanelStyle.ToolbarName = 'BarName'` string.

### A bar edit item (`TcxBarEditItem`) using `PropertiesClassName`

Verified `.dfm`:

```dfm
object cxBarEditItem1: TcxBarEditItem
  Caption = 'Qty'
  Category = 0
  ShowCaption = True
  Width = 60
  PropertiesClassName = 'TcxSpinEditProperties'
end
```

### More verified blocks in other references

| Construct | Where |
|---|---|
| Items bound to `TAction` (`Action = acSave`), categories (`Categories.Strings`/`ItemsVisibles`/`Visibles`), `TdxBarListItem` with `Items.Strings` | [bar-item-types-and-customization.md](bar-item-types-and-customization.md#bind-items-to-actions-taction) |
| Link overrides (`UserDefine`), bottom-docked status toolbar | [toolbars-and-buttons.md](toolbars-and-buttons.md#per-link-overrides) |
| `ButtonGroup`/`ViewLevels` links, Ribbon `PopupMenuItems` | [ribbon-tabs-and-groups.md](ribbon-tabs-and-groups.md#tabs-groups-and-toolbar-containers) |
| `TdxBarApplicationMenu`, Backstage View | [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md) |
| Backstage gallery control | [backstage-gallery-control.md](backstage-gallery-control.md) |
| `Contexts` + `ContextIndex`, `CaptionButtons`, `TdxBarScreenTipRepository` | [ribbon-advanced-ui.md](ribbon-advanced-ui.md) |
| `TdxRibbonGalleryItem` with nested groups/items, `TdxRibbonDropDownGallery`, `TdxRibbonColorGalleryItem` | [ribbon-galleries.md](ribbon-galleries.md) |
| `TdxRibbonPopupMenu`, `TdxRibbonMiniToolbar`, a `TdxBarPopupMenu` in a DevExpress control's `PopupMenu` | [popup-menus-and-persistence.md](popup-menus-and-persistence.md) |
| Several toolbar panels, `TdxBarControlContainerItem` with a control | [status-bar-toolbar-panels.md](status-bar-toolbar-panels.md#several-toolbar-panels-a-track-bar-and-keyboard-indicators-verified) |
| `TdxSkinChooserGalleryItem` | [skins.md](skins.md#runtime-skin-picker-gallery) |

Every nested named component — gallery groups/items, Backstage gallery groups/items, ScreenTips — needs a field in
the form class like any other `object` block.

## Troubleshooting

| Symptom | Cause | Solution |
|---|---|---|
| Toolbar/Ribbon group renders empty after hand-editing | `ItemName`/`ToolbarName` doesn't match any component `Name` in the form — this fails silently, with no load-time error | Check spelling/case of every `ItemName`/`ToolbarName` string against the actual component names |
| Edit item/status bar panel missing, access violation on `Properties`/`PanelStyle`, or `Error reading … Invalid property path.` when the form loads | A `...ClassName` string (`PropertiesClassName`, `PanelStyleClassName`) names a class whose declaring unit isn't linked into the project | Add the missing unit to `uses`/`#include` anywhere in the project |
| "Property Category does not exist" (or another property) when the form loads | A line copied from an item block into a `TdxBar` block (or vice versa) | Remove it; check the [per-class table](generating-components-in-dfm.md#which-properties-belong-to-which-object--do-not-copy-between-blocks) |
| "Property UseGlobalSkin does not exist" when the form loads | A public-only property was written to the `.dfm` | Remove the line; leave `UseGlobalSkin` at its default (follows Project Settings) or set it in code |
| `A component named dxBarButton1 already exists.` when the form loads | Two components in the same form share a `Name` | Rename one — every `TdxBar`/bar item/`TdxRibbonTab` needs a name unique across the whole form, not just within its owner |
| Event handler never fires despite the method existing | `OnXxx = HandlerName` line missing from the component's `.dfm` block | Add it — the IDE writes the line together with the method; a hand edit must do the same |
| `Access violation … Read of address 0000001C` when the form loads | A `TdxBar` block outside the `TdxBarManager` block | Move it inside the manager block |
| Bar item/Ribbon tab accidentally written as a `<item ... end>` collection entry | Confusing `Bars`/`Items`/`Tabs` (owned sub-components) with `ItemLinks`/`Groups` (real collections) | Re-nest it as `object Name: TClass ... end` inside the owning manager/Ribbon instead |
