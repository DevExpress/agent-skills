# AI Agent Skills for DevExpress VCL Components (Delphi and C++Builder)

This plugin contains AI agent skills for [DevExpress VCL Components](https://www.devexpress.com/products/vcl/). These skills equip AI coding assistants with verified component knowledge, valid DFM structure templates, API patterns, and runtime troubleshooting rules.

Skills follow the open Agent Skills standard and work with [Kai for RAD Studio](https://www.embarcadero.com/products/rad-studio/kai), Claude Code, GitHub Copilot, Cursor, Gemini CLI, and other modern AI coding assistants.

## Prerequisites

- [Embarcadero RAD Studio](https://www.embarcadero.com/products/rad-studio) 12.3 Athens or later (Community Edition is not supported)
- [DevExpress VCL Components for Delphi and C++Builder](https://www.devexpress.com/products/vcl/) v26.1+
- [DevExpress VCL Subscription](https://www.devexpress.com/buy/vcl-delphi-cbuilder/) ([ExpressReports](https://www.devexpress.com/products/vcl/reports/) and [ExpressDashboards](https://www.devexpress.com/products/vcl/dashboard/) require [VCL Subscription +](https://www.devexpress.com/buy/vcl-delphi-cbuilder/)).
- [DevExpress Documentation MCP Server](https://docs.devexpress.com/VCL/406057) (recommended)

> **NOTE**  
> To use [ExpressReports](https://www.devexpress.com/products/vcl/reports/) and [ExpressDashboards](https://www.devexpress.com/products/vcl/dashboard/), your development environment must meet the requirements outlined in the following help topic section: [Prerequisites & Deployment](https://docs.devexpress.com/VCL/405469/ExpressReports/vcl-reports#prerequisites--deployment).

## DevExpress Documentation MCP Server

The skills use the public DevExpress Documentation MCP server to retrieve details not covered locally, such as unit names, API signatures, enum values, and component properties:

- **Name:** `dxdocs`
- **URL:** `https://api.devexpress.com/mcp/docs`
- **Transport:** Streamable HTTP, no authentication

If you have already configured an MCP server that exposes `devexpress_docs_search` and `devexpress_docs_get_content` tools, the skills will automatically use it and no extra configuration is necessary. Otherwise, register the public server. Refer to the following help topics for step-by-step instructions:

- **Kai for RAD Studio:** [DevExpress VCL: Documentation MCP Server](https://docs.devexpress.com/VCL/406057)
- **Other AI Assistants:** [DevExpress MCP Server: Configure Your AI-powered Coding Assistant](https://docs.devexpress.com/GeneralInformation/405551)

## Included AI Agent Skills

### Reporting and Analytics

#### Reports

Skill: [devexpress-vcl-reports](skills/devexpress-vcl-reports/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxReport` | Core report component: manages report layouts, data bindings, Preview and Designer dialogs, and headless (non-UI) export. | [Reference](https://docs.devexpress.com/VCL/dxReport.TdxReport) |
| `TdxReportControl` | Report viewer embedded in a non-modal form, user control, tab page, or MDI child. | [Reference](https://docs.devexpress.com/VCL/dxReport.Control.TdxReportControl) |
| `TdxBackendDataConnectionManager` | Centralized container that manages data connections used by reports. | [Reference](https://docs.devexpress.com/VCL/dxBackend.TdxBackendDataConnectionManager) |
| `TdxBackendDatabaseSQLConnection` | SQL database connection supporting XPO-powered providers (SQL Server, SQLite, etc.) | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.SQL.TdxBackendDatabaseSQLConnection) |
| `TdxBackendInMemoryJSONConnection` | In-memory JSON data connection that loads data from a URI, Web API endpoint, or raw string. | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.JSON.TdxBackendInMemoryJSONConnection) |
| `TdxBackendDataSetJSONConnection` | Bridges native VCL `TDataSet` sources (FireDAC, TdxMemData, etc.) to reports as JSON. | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.JSON.DataSet.TdxBackendDataSetJSONConnection) |

#### Dashboards

Skill: [devexpress-vcl-dashboards](skills/devexpress-vcl-dashboards/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxDashboardControl` | Dashboard viewer and designer embedded in a form, frame, tab page, or MDI child: layout, user state (filters), parameters, and export. | [Reference](https://docs.devexpress.com/VCL/dxDashboard.Control.TdxDashboardControl) |
| `TdxDashboard` | Non-visual dashboard: modal Viewer and Designer dialogs, and headless (non-UI) export from console apps and services. | [Reference](https://docs.devexpress.com/VCL/dxDashboard.TdxDashboard) |
| `TdxBackendDataConnectionManager` | Centralized container that manages data connections used by dashboards. | [Reference](https://docs.devexpress.com/VCL/dxBackend.TdxBackendDataConnectionManager) |
| `TdxBackendDatabaseSQLConnection` | SQL database connection supporting XPO-powered providers (SQL Server, SQLite, etc.) | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.SQL.TdxBackendDatabaseSQLConnection) |
| `TdxBackendInMemoryJSONConnection` | In-memory JSON data connection that loads data from a URI, Web API endpoint, or raw string. | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.JSON.TdxBackendInMemoryJSONConnection) |
| `TdxBackendDataSetJSONConnection` | Bridges native VCL `TDataSet` sources (FireDAC, TdxMemData, etc.) to dashboards as JSON. | [Reference](https://docs.devexpress.com/VCL/dxBackend.ConnectionString.JSON.DataSet.TdxBackendDataSetJSONConnection) |

### Data Editors

#### Editors, Dialogs, and Utility Controls

Skill: [devexpress-vcl-editors](skills/devexpress-vcl-editors/)

**Core**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxEditRepository` | Reusable editor settings shared across editors | [Reference](https://docs.devexpress.com/VCL/cxEdit.TcxEditRepository) |
| `TcxEditStyleController` | Shared skin/style applied across editors | [Reference](https://docs.devexpress.com/VCL/cxEdit.TcxEditStyleController) |

**Core Editors**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxTextEdit` | Single-line text editor | [Reference](https://docs.devexpress.com/VCL/cxTextEdit.TcxTextEdit) |
| `TcxComboBox` | Combo box | [Reference](https://docs.devexpress.com/VCL/cxDropDownEdit.TcxComboBox) |
| `TcxImageComboBox` | Combo box with an image per item | [Reference](https://docs.devexpress.com/VCL/cxImageComboBox.TcxImageComboBox) |
| `TcxCheckComboBox` | Combo box with checkable items | [Reference](https://docs.devexpress.com/VCL/cxCheckComboBox.TcxCheckComboBox) |
| `TcxSpinEdit` | Numeric editor with spin buttons | [Reference](https://docs.devexpress.com/VCL/cxSpinEdit.TcxSpinEdit) |
| `TcxDateEdit` | Date/time editor with a drop-down calendar | [Reference](https://docs.devexpress.com/VCL/cxCalendar.TcxDateEdit) |
| `TcxCurrencyEdit` | Monetary value editor | [Reference](https://docs.devexpress.com/VCL/cxCurrencyEdit.TcxCurrencyEdit) |
| `TcxCheckBox` | Check box editor with optional three-state support | [Reference](https://docs.devexpress.com/VCL/cxCheckBox.TcxCheckBox) |
| `TcxButton` | Button (flat, SVG glyph, or drop-down) | [Reference](https://docs.devexpress.com/VCL/cxButtons.TcxButton) |
| `TcxButtonEdit` | Text editor with custom buttons/glyphs | [Reference](https://docs.devexpress.com/VCL/cxButtonEdit.TcxButtonEdit) |

**Text and Label Editors**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxMaskEdit` | Masked text input | [Reference](https://docs.devexpress.com/VCL/cxMaskEdit.TcxMaskEdit) |
| `TcxMemo` | Multi-line text box | [Reference](https://docs.devexpress.com/VCL/cxMemo.TcxMemo) |
| `TcxMRUEdit` | Text editor with a most-recently-used drop-down | [Reference](https://docs.devexpress.com/VCL/cxMRUEdit.TcxMRUEdit) |
| `TcxPopupEdit` | Text editor that embeds a control in a drop-down | [Reference](https://docs.devexpress.com/VCL/cxDropDownEdit.TcxPopupEdit) |
| `TcxBlobEdit` | Binary Large Object (BLOB) editor | [Reference](https://docs.devexpress.com/VCL/cxBlobEdit.TcxBlobEdit) |
| `TcxHyperLinkEdit` | Hyperlink editor that can execute custom commands | [Reference](https://docs.devexpress.com/VCL/cxHyperLinkEdit.TcxHyperLinkEdit) |
| `TcxLabel` | Unformatted label editor | [Reference](https://docs.devexpress.com/VCL/cxLabel.TcxLabel) |
| `TdxFormattedLabel` | Label rendering BBCode-inspired markup | [Reference](https://docs.devexpress.com/VCL/dxFormattedLabel.TdxFormattedLabel) |

**Numeric and Value Editors**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxCalcEdit` | Numeric editor with a pop-up calculator | [Reference](https://docs.devexpress.com/VCL/cxCalc.TcxCalcEdit) |
| `TcxTimeEdit` | Time value editor | [Reference](https://docs.devexpress.com/VCL/cxTimeEdit.TcxTimeEdit) |
| `TcxTrackBar` | Slider editor with one slider | [Reference](https://docs.devexpress.com/VCL/cxTrackBar.TcxTrackBar) |
| `TdxRangeTrackBar` | Slider editor with two sliders for a value range | [Reference](https://docs.devexpress.com/VCL/dxRangeTrackBar.TdxRangeTrackBar) |
| `TdxRatingControl` | Star rating control | [Reference](https://docs.devexpress.com/VCL/dxRatingControl.TdxRatingControl) |
| `TcxProgressBar` | Progress bar | [Reference](https://docs.devexpress.com/VCL/cxProgressBar.TcxProgressBar) |
| `TdxNumericWheelPicker` | Numeric value wheel picker | [Reference](https://docs.devexpress.com/VCL/dxNumericWheelPicker.TdxNumericWheelPicker) |
| `TdxDateTimeWheelPicker` | Date/time wheel picker | [Reference](https://docs.devexpress.com/VCL/dxDateTimeWheelPicker.TdxDateTimeWheelPicker) |

**Choice and Lookup Editors**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxColorComboBox` | Color combo box editor | [Reference](https://docs.devexpress.com/VCL/cxColorComboBox.TcxColorComboBox) |
| `TcxFontNameComboBox` | Combo box that switches between font typefaces | [Reference](https://docs.devexpress.com/VCL/cxFontNameComboBox.TcxFontNameComboBox) |
| `TcxLookupComboBox` | Lookup combo box populated from a data source | [Reference](https://docs.devexpress.com/VCL/cxDBLookupComboBox.TcxLookupComboBox) |
| `TcxExtLookupComboBox` | Lookup editor with a Data Grid View in its drop-down | [Reference](https://docs.devexpress.com/VCL/cxDBExtLookupComboBox.TcxExtLookupComboBox) |
| `TcxShellComboBox` | Combo box combined with a Shell Tree View | [Reference](https://docs.devexpress.com/VCL/cxShellComboBox.TcxShellComboBox) |
| `TcxCheckGroup` | Container for a set of check boxes | [Reference](https://docs.devexpress.com/VCL/cxCheckGroup.TcxCheckGroup) |
| `TcxRadioGroup` | Radio button group | [Reference](https://docs.devexpress.com/VCL/cxRadioGroup.TcxRadioGroup) |
| `TdxColorEdit` | Color editor with a color-gallery drop-down | [Reference](https://docs.devexpress.com/VCL/dxColorEdit.TdxColorEdit) |
| `TdxToggleSwitch` | Touch-friendly on/off switch | [Reference](https://docs.devexpress.com/VCL/dxToggleSwitch.TdxToggleSwitch) |

**Visual and Data Editors**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxImage` | Editor designed to display images | [Reference](https://docs.devexpress.com/VCL/cxImage.TcxImage) |
| `TdxSparklineEdit` | Unbound editor that draws a lightweight chart | [Reference](https://docs.devexpress.com/VCL/dxSparkline.TdxSparklineEdit) |
| `TdxLookupSparklineEdit` | Sparkline editor looked up from a data source | [Reference](https://docs.devexpress.com/VCL/dxDBSparkline.TdxLookupSparklineEdit) |
| `TdxBarCode` | Barcode control without user input functionality | [Reference](https://docs.devexpress.com/VCL/dxBarCode.TdxBarCode) |

**Dialogs, Containers, and Utility Controls**

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `dxMessageDlg` | Skinnable message box (also `dxMessageBox`, `dxShowMessage`) | [Reference](https://docs.devexpress.com/VCL/dxMessageDialog) |
| `dxInputQuery` | Skinnable input box (also `dxInputBox`, `dxSelectQuery`) | [Reference](https://docs.devexpress.com/VCL/dxInputDialogs) |
| `TdxAlertWindowManager` | Manager of non-modal alert (notification) windows | [Reference](https://docs.devexpress.com/VCL/dxAlertWindow.TdxAlertWindowManager) |
| `TcxDBNavigator` | Data-aware navigator with record navigation and editing buttons | [Reference](https://docs.devexpress.com/VCL/cxDBNavigator.TcxDBNavigator) |
| `TcxFilterControl` | Filter builder linked to a grid, tree list, or vertical grid | [Reference](https://docs.devexpress.com/VCL/cxFilterControl.TcxFilterControl) |
| `TcxGroupBox` | Group box that can also act as a panel | [Reference](https://docs.devexpress.com/VCL/cxGroupBox.TcxGroupBox) |
| `TdxPanel` | Skinnable panel with configurable frame borders | [Reference](https://docs.devexpress.com/VCL/dxPanel.TdxPanel) |
| `TcxSplitter` | Splitter that resizes and collapses an attached control | [Reference](https://docs.devexpress.com/VCL/cxSplitter.TcxSplitter) |
| `TcxRichEdit` | Rich text editor | [Reference](https://docs.devexpress.com/VCL/cxRichEdit.TcxRichEdit) |
| `TdxTokenEdit` | Editor that displays values as tokens | [Reference](https://docs.devexpress.com/VCL/dxTokenEdit.TdxTokenEdit) |
| `TdxBreadcrumbEdit` | Breadcrumb path editor | [Reference](https://docs.devexpress.com/VCL/dxBreadcrumbEdit.TdxBreadcrumbEdit) |
| `TcxShellTreeView` | Shell folder tree (combines with shell list and breadcrumb into a file explorer) | [Reference](https://docs.devexpress.com/VCL/cxShellTreeView.TcxShellTreeView) |
| `TdxTreeViewControl` | Skinnable tree view | [Reference](https://docs.devexpress.com/VCL/dxTreeView.TdxTreeViewControl) |
| `TdxListViewControl` | Skinnable list view with virtual mode | [Reference](https://docs.devexpress.com/VCL/dxListView.TdxListViewControl) |
| `TdxGalleryControl` | Gallery of checkable, draggable items | [Reference](https://docs.devexpress.com/VCL/dxGalleryControl.TdxGalleryControl) |
| `TdxImageSlider` | Image slider populated from an image collection | [Reference](https://docs.devexpress.com/VCL/dxImageSlider.TdxImageSlider) |
| `TdxRangeControl` | Range selector over custom-drawn or date-time content | [Reference](https://docs.devexpress.com/VCL/dxRangeControl.TdxRangeControl) |
| `TdxActivityIndicator` | Animated "busy" indicator | [Reference](https://docs.devexpress.com/VCL/dxActivityIndicator.TdxActivityIndicator) |
| `TdxUIAdornerManager` | Badges and guides drawn over controls | [Reference](https://docs.devexpress.com/VCL/dxUIAdorners.TdxUIAdornerManager) |
| `TdxCalloutPopup` | Balloon pop-up pointing at a control or area | [Reference](https://docs.devexpress.com/VCL/dxCalloutPopup.TdxCalloutPopup) |

### Commands and Navigation

#### Toolbars, Ribbon, Status Bar

Skill: [devexpress-vcl-bars](skills/devexpress-vcl-bars/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxBarManager` | Manager component of toolbars, bar items, and item links | [Reference](https://docs.devexpress.com/VCL/dxBar.TdxBarManager) |
| `TdxBar` | A toolbar owned by the bar manager | [Reference](https://docs.devexpress.com/VCL/dxBar.TdxBar) |
| `TdxRibbon` | Ribbon control — tabs, tab groups, application button, Quick Access Toolbar | [Reference](https://docs.devexpress.com/VCL/dxRibbon.TdxRibbon) |
| `TdxRibbonForm` | Required base form for a Ribbon (title-bar QAT, contextual tabs) | [Reference](https://docs.devexpress.com/VCL/dxRibbonForm.TdxRibbonForm) |
| `TdxBarApplicationMenu` | Ribbon Application Menu with recent files | [Reference](https://docs.devexpress.com/VCL/dxRibbon.TdxBarApplicationMenu) |
| `TdxRibbonBackstageView` | Ribbon Backstage View | [Reference](https://docs.devexpress.com/VCL/dxRibbonBackstageView.TdxRibbonBackstageView) |
| `TdxRibbonGalleryItem` | In-Ribbon and drop-down gallery | [Reference](https://docs.devexpress.com/VCL/dxRibbonGallery.TdxRibbonGalleryItem) |
| `TdxRibbonMiniToolbar` | Mini Toolbar shown next to a selection or context menu | [Reference](https://docs.devexpress.com/VCL/dxRibbonMiniToolbar.TdxRibbonMiniToolbar) |
| `TdxBarPopupMenu` | Context (popup) menu built from bar items | [Reference](https://docs.devexpress.com/VCL/dxBar.TdxBarPopupMenu) |
| `TcxBarEditItem` | Bar item that hosts an ExpressEditors editor (combo box, spin edit, etc.) | [Reference](https://docs.devexpress.com/VCL/cxBarEditItem.TcxBarEditItem) |
| `TdxStatusBar` | Status bar with text, container, state-indicator, and keyboard-state panels | [Reference](https://docs.devexpress.com/VCL/dxStatusBar.TdxStatusBar) |
| `TdxRibbonStatusBar` | Status bar styled to match the Ribbon | [Reference](https://docs.devexpress.com/VCL/dxRibbonStatusBar.TdxRibbonStatusBar) |
| `TdxOfficeSearchBox` | Office-style command search box | [Reference](https://docs.devexpress.com/VCL/dxOfficeSearchBox.TdxOfficeSearchBox) |

#### Navigation Panels

Skill: [devexpress-vcl-navbar](skills/devexpress-vcl-navbar/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxNavBar` | Navigation control with over 20 built-in views (Explorer Bar, Side Bar, Office, Hamburger Menu, Accordion) | [Reference](https://docs.devexpress.com/VCL/dxNavBar.TdxNavBar) |
| `TdxNavBarGroup` | A group of navigation items | [Reference](https://docs.devexpress.com/VCL/dxNavBarCollns.TdxNavBarGroup) |
| `TdxNavBarItem` | A navigation item, linked into one or more groups | [Reference](https://docs.devexpress.com/VCL/dxNavBarCollns.TdxNavBarItem) |
| `TdxNavBarOfficeNavigationBar` | Office-style navigation bar that switches between modules | [Reference](https://docs.devexpress.com/VCL/dxNavBarOfficeNavigationBar.TdxNavBarOfficeNavigationBar) |

### Layout and Containers

#### Dockable Panels

Skill: [devexpress-vcl-docking](skills/devexpress-vcl-docking/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxDockPanel` | Dockable panel | [Reference](https://docs.devexpress.com/VCL/dxDockPanel.TdxDockPanel) |
| `TdxDockSite` | Container that panels dock into | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxDockSite) |
| `TdxTabContainerDockSite` | Container that shows docked panels as tabs | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxTabContainerDockSite) |
| `TdxSideContainerDockSite` | Base of the vertical and horizontal side-by-side containers (`TdxVertContainerDockSite`, `TdxHorizContainerDockSite`) | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxSideContainerDockSite) |
| `TdxFloatDockSite` | Floating window that hosts an undocked panel | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxFloatDockSite) |
| `TdxDockingController` | Global controller that coordinates docking across the application | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxDockingController) |
| `TdxDockingManager` | Optional centralized settings and layout persistence | [Reference](https://docs.devexpress.com/VCL/dxDockControl.TdxDockingManager) |

#### Adaptive Form Layout

Skill: [devexpress-vcl-layout](skills/devexpress-vcl-layout/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxLayoutControl` | Container that automatically arranges hosted controls into groups and items | [Reference](https://docs.devexpress.com/VCL/dxLayoutControl.TdxLayoutControl) |
| `TdxLayoutGroup` | A nestable group of layout items | [Reference](https://docs.devexpress.com/VCL/dxLayoutContainer.TdxLayoutGroup) |
| `TdxLayoutItem` | A captioned layout item that wraps one control | [Reference](https://docs.devexpress.com/VCL/dxLayoutContainer.TdxLayoutItem) |
| `TdxLayoutSplitterItem` | User-resizable splitter between items | [Reference](https://docs.devexpress.com/VCL/dxLayoutContainer.TdxLayoutSplitterItem) |
| `TdxLayoutSeparatorItem` / `TdxLayoutEmptySpaceItem` | Auxiliary separator and empty-space items | [Reference](https://docs.devexpress.com/VCL/dxLayoutContainer.TdxLayoutSeparatorItem) |
| `TdxLayoutCheckBoxItem` / `TdxLayoutRadioButtonItem` | Auxiliary check box and radio button items | [Reference](https://docs.devexpress.com/VCL/dxLayoutContainer.TdxLayoutCheckBoxItem) |
| `TdxLayoutLookAndFeelList` | Shared look-and-feel settings for layout controls | [Reference](https://docs.devexpress.com/VCL/dxLayoutLookAndFeels.TdxLayoutLookAndFeelList) |

#### Tabbed Pages

Skill: [devexpress-vcl-page-control](skills/devexpress-vcl-page-control/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxPageControl` | Tabbed container with a separate page panel per tab | [Reference](https://docs.devexpress.com/VCL/cxPC.TcxPageControl) |
| `TcxTabControl` | Tabs over a single shared client area | [Reference](https://docs.devexpress.com/VCL/cxPC.TcxTabControl) |
| `TcxTabSheet` | A page owned by `TcxPageControl` | [Reference](https://docs.devexpress.com/VCL/cxPC.TcxTabSheet) |

#### Tile Dashboards

Skill: [devexpress-vcl-tile](skills/devexpress-vcl-tile/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxTileControl` | Modern/Windows-8-style surface of interactive tiles | [Reference](https://docs.devexpress.com/VCL/dxTileControl.TdxTileControl) |
| `TdxTileControlGroup` | A group of tiles | [Reference](https://docs.devexpress.com/VCL/dxCustomTileControl.TdxTileControlGroup) |
| `TdxTileControlItem` | A tile — text, image, click handling, and animated frames | [Reference](https://docs.devexpress.com/VCL/dxCustomTileControl.TdxTileControlItem) |
| `TdxTileBar` | Scrollable tile bar whose tiles can open drop-down popup controls | [Reference](https://docs.devexpress.com/VCL/dxTileBar.TdxTileBar) |

### Appearance Customization

#### Skins, Palettes, and High DPI

Skill: [devexpress-vcl-appearance](skills/devexpress-vcl-appearance/)

A fixed application-wide skin and palette are set in DevExpress Project Settings: the `<Project>.dxsettings` file plus the `<Project>.dxSettings` unit generated from it. The skill also covers custom skins (VCL Skin Editor output, `.skinres` files), SVG glyph recoloring under skin palettes, high-DPI scaling, render modes, and per-control overrides.

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TdxSkinController` | Skin controller for a skin or palette the application switches at runtime | [Reference](https://docs.devexpress.com/VCL/dxSkinsForm.TdxSkinController) |
| `TcxCustomLookAndFeelController` | Base look-and-feel controller (`SkinName`, `SkinPaletteName`, `NativeStyle`, `RenderMode`) | [Reference](https://docs.devexpress.com/VCL/cxLookAndFeels.TcxCustomLookAndFeelController) |
| `TdxForm` | DPI-aware DevExpress base form class | [Reference](https://docs.devexpress.com/VCL/dxForms.TdxForm) |
| `TdxSkinForm` | Skinnable base form class (also `TdxRibbonForm` for Ribbon forms) | [Reference](https://docs.devexpress.com/VCL/dxSkinsForm.TdxSkinForm) |
| `TdxFluentDesignForm` | Base form class for Fluent Design applications | [Reference](https://docs.devexpress.com/VCL/dxSkinsFluentDesignForm.TdxFluentDesignForm) |

#### Icon Library

Skill: [devexpress-vcl-icon-library](skills/devexpress-vcl-icon-library/)

Finds icons in the installed [DevExpress Icon Library](https://docs.devexpress.com/VCL/404994/ExpressCrossPlatformLibrary/high-dpi-and-graphics/glyphs-and-images/icon-library) and embeds them in `.dfm` files without the IDE's Image Picker (`scripts/find-icon.ps1`, `scripts/icons-to-dfm.ps1`), so Ribbons, toolbars, and buttons get consistent SVG icons.

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxImageList` | Image list that stores Icon Library SVG/PNG icons; one SVG list serves small and large Ribbon items | [Reference](https://docs.devexpress.com/VCL/cxGraphics.TcxImageList) |
| `TdxSmartGlyph` | Single-image container behind every `Glyph` property (Ribbon application button, bar items, buttons) | [Reference](https://docs.devexpress.com/VCL/dxGDIPlusClasses.TdxSmartGlyph) |
| `TdxBarManager.ImageOptions` | Bar Manager/Ribbon image settings (`Images`, `LargeImages`, `SVGOptions`) | [Reference](https://docs.devexpress.com/VCL/dxBar.TdxBarImageOptions) |

### Grids and Data Display

#### Data Grid

Skill: [devexpress-vcl-grid](skills/devexpress-vcl-grid/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxGrid` | Container hosting one or more grid Levels/Views | [Reference](https://docs.devexpress.com/VCL/cxGrid.TcxGrid) |
| `TcxGridLevel` | A level in a master-detail grid hierarchy | [Reference](https://docs.devexpress.com/VCL/cxGridLevel.TcxGridLevel) |
| `TcxGridDBTableView` | Data-aware Table View | [Reference](https://docs.devexpress.com/VCL/cxGridDBTableView.TcxGridDBTableView) |
| `TcxGridDBBandedTableView` | Data-aware Banded Table View | [Reference](https://docs.devexpress.com/VCL/cxGridDBBandedTableView.TcxGridDBBandedTableView) |
| `TcxGridDBCardView` | Data-aware Card View | [Reference](https://docs.devexpress.com/VCL/cxGridDBCardView.TcxGridDBCardView) |
| `TcxGridDBLayoutView` | Data-aware Layout View (records as cards with a custom layout) | [Reference](https://docs.devexpress.com/VCL/cxGridDBLayoutView.TcxGridDBLayoutView) |
| `TcxGridDBChartView` | Data-aware Chart View | [Reference](https://docs.devexpress.com/VCL/cxGridDBChartView.TcxGridDBChartView) |
| `TcxGridDBWinExplorerView` | Data-aware WinExplorer View (Windows Explorer-style items) | [Reference](https://docs.devexpress.com/VCL/cxGridDBWinExplorerView.TcxGridDBWinExplorerView) |
| `TcxGridServerModeTableView` | Table View for server mode (very large datasets); also `TcxGridServerModeBandedTableView` | [Reference](https://docs.devexpress.com/VCL/cxGridServerModeTableView.TcxGridServerModeTableView) |

#### Tree List

Skill: [devexpress-vcl-treelist](skills/devexpress-vcl-treelist/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxTreeList` | Unbound tree/grid hybrid control | [Reference](https://docs.devexpress.com/VCL/cxTL.TcxTreeList) |
| `TcxDBTreeList` | Data-aware tree/grid hybrid, bound to a self-referenced dataset | [Reference](https://docs.devexpress.com/VCL/cxDBTL.TcxDBTreeList) |
| `TcxVirtualTreeList` | Provider/virtual-mode tree/grid hybrid | [Reference](https://docs.devexpress.com/VCL/cxTLData.TcxVirtualTreeList) |

#### Vertical Grid

Skill: [devexpress-vcl-verticalgrid](skills/devexpress-vcl-verticalgrid/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxVerticalGrid` | Unbound property-grid-style control (rows instead of columns) | [Reference](https://docs.devexpress.com/VCL/cxVGrid.TcxVerticalGrid) |
| `TcxDBVerticalGrid` | Data-aware vertical grid | [Reference](https://docs.devexpress.com/VCL/cxDBVGrid.TcxDBVerticalGrid) |
| `TcxVirtualVerticalGrid` | Provider-mode vertical grid (custom data source) | [Reference](https://docs.devexpress.com/VCL/cxVGrid.TcxVirtualVerticalGrid) |
| `TcxRTTIInspector` | Runtime Object-Inspector-style control | [Reference](https://docs.devexpress.com/VCL/cxOI.TcxRTTIInspector) |
| `TcxCategoryRow` | Row that groups other rows under a caption | [Reference](https://docs.devexpress.com/VCL/cxVGrid.TcxCategoryRow) |
| `TcxEditorRow` | Row with one value and in-place editor (`TcxDBEditorRow` in a data-aware grid) | [Reference](https://docs.devexpress.com/VCL/cxVGrid.TcxEditorRow) |
| `TcxMultiEditorRow` | Row with several values side by side (`TcxDBMultiEditorRow` in a data-aware grid) | [Reference](https://docs.devexpress.com/VCL/cxVGrid.TcxMultiEditorRow) |

#### Pivot Grid

Skill: [devexpress-vcl-pivotgrid](skills/devexpress-vcl-pivotgrid/)

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxPivotGrid` | Unbound/provider/OLAP cross-tab (pivot table) control | [Reference](https://docs.devexpress.com/VCL/cxPivotGrid.TcxPivotGrid) |
| `TcxDBPivotGrid` | Data-aware pivot grid | [Reference](https://docs.devexpress.com/VCL/cxDBPivotGrid.TcxDBPivotGrid) |
| `TcxPivotGridField` | A field placed in the row, column, data, or filter area | [Reference](https://docs.devexpress.com/VCL/cxCustomPivotGrid.TcxPivotGridField) |
| `TcxPivotGridOLAPDataSource` | OLAP cube data source (Analysis Services or a local `.cub` file) | [Reference](https://docs.devexpress.com/VCL/cxPivotGridOLAPDataSource.TcxPivotGridOLAPDataSource) |

#### Data Binding Layer

Skill: [devexpress-vcl-datacontroller](skills/devexpress-vcl-datacontroller/)

The data controller behind grid Views, Tree List, Vertical Grid, and Pivot Grid: footer and group summaries, filtering, grouping, and unbound/provider/server data modes.

| Class | Purpose | Documentation |
| ----- | ------- | ------------- |
| `TcxCustomDataController` | Base data controller shared by every container control | [Reference](https://docs.devexpress.com/VCL/cxCustomData.TcxCustomDataController) |
| `TcxDataSummary` | Footer and group summaries (sum, count, average, min, max) | [Reference](https://docs.devexpress.com/VCL/cxCustomData.TcxDataSummary) |
| `TcxCustomDataSource` | Base class for a custom provider-mode data source | [Reference](https://docs.devexpress.com/VCL/cxCustomData.TcxCustomDataSource) |
| `TcxDBDataController` | Bound-mode data controller (wraps a `TDataSet`) | [Reference](https://docs.devexpress.com/VCL/cxDBData.TcxDBDataController) |
| `TdxServerModeDataController` | Server-mode data controller for very large datasets | [Reference](https://docs.devexpress.com/VCL/dxServerModeData.TdxServerModeDataController) |
| `TdxServerModeFireDACDataSource` | Server-mode data source over FireDAC (also `TdxServerModeDBXDataSource` for dbExpress, `TdxServerModeADODataSource` for ADO) | [Reference](https://docs.devexpress.com/VCL/dxServerModeFireDACDataSource.TdxServerModeFireDACDataSource) |

## Structure

Each skill is self-contained and follows the same structure:

```
skills/devexpress-vcl-<name>/
├── SKILL.md                      # Entry point: activation triggers, core API reference, and quick start
├── references/*.md               # On-demand reference guides
│   ├── design-time-dfm.md        # Verified DFM sample for this suite
│   └── dfm-format-rules.md       # Shared rules: DFM syntax, form-unit contracts, and load-error handling
├── examples/                     # Code samples (Delphi and C++Builder)
└── scripts/                      # Automation and validation utilities
```

For agent-specific and IDE-specific setup instructions, see the [repository README](../../README.md).
