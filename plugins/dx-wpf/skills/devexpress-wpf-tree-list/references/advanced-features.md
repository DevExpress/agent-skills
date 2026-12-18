# Advanced Features — DevExpress WPF TreeList

This reference collects features beyond the basics: drag-and-drop, conditional formatting, printing/export, design-time tooling, MVVM integration, and the relationship with the wider DevExpress WPF infrastructure.

## When to Use This Reference

Use this when you need to:

- Configure drag-and-drop between trees or external WPF controls
- Apply conditional formatting (color scales, data bars, icon sets, custom criteria)
- Print, preview, or export to XLSX / PDF / HTML
- Use design-time configuration in Visual Studio (Quick Actions)
- Bind tree state (focused node, selected items) to a ViewModel

## Drag-and-Drop

TreeList supports native drag-and-drop:

- Drag and drop nodes within the same `TreeListControl` (reparent in the tree)
- Drag and drop nodes between two `TreeListControl` instances
- Drag from / to external WPF controls and external applications

```xaml
<dxg:TreeListView AllowDragDrop="True" ShowDragDropHint="True"/>
```

For programmatic control over drag-drop pipeline, handle:

| Event | Trigger |
|---|---|
| `StartRecordDrag` | Drag operation starts |
| `DragRecordOver` | Drag hovers over a target |
| `DropRecord` | User drops on a target |
| `CompleteRecordDragDrop` | Drag-drop operation completes |

> Exact event signatures inherit from `DataViewBase`. Verify member names via DxDocs MCP if needed:
> `devexpress_docs_search(technology="WPF TreeList", query="drag and drop events")`

Docs: https://docs.devexpress.com/content/WPF/11346?md=true.

## Conditional Formatting

TreeList supports the same conditional formatting engine as GridControl: color scales, data bars, icon sets, comparison rules, top/bottom values, above/below average, unique/duplicate, custom criteria.

```xaml
<dxg:TreeListControl>
    <dxg:TreeListControl.View>
        <dxg:TreeListView>
            <dxg:TreeListView.FormatConditions>
                <dxg:FormatCondition FieldName="Profit" Expression="[Profit] &lt; 0" PredefinedFormatName="RedText"/>
                <dxg:DataBarFormatCondition FieldName="Sales" PredefinedFormatName="BlueGradientDataBar"/>
                <dxg:TopBottomRuleFormatCondition Expression="[Sales]" Rule="TopPercent" Threshold="10" PredefinedFormatName="BoldText"/>
            </dxg:TreeListView.FormatConditions>
        </dxg:TreeListView>
    </dxg:TreeListControl.View>
</dxg:TreeListControl>
```

**Limitations**:

- Only `TreeListView` in **Optimized Mode** supports conditional formatting.
- Conditional formatting does NOT work with **Hierarchical Data Templates** (mode `HierarchicalDataTemplate`).

## Printing and Exporting

TreeListControl integrates with the Printing-Exporting library:

```csharp
treeListView1.ShowPrintPreview();
treeListView1.ShowPrintPreviewDialog();

treeListView1.ExportToXlsx("tree.xlsx");
treeListView1.ExportToCsv("tree.csv");
treeListView1.ExportToPdf("tree.pdf");
treeListView1.ExportToHtml("tree.html");
```

| Mode | Formats | What's Preserved |
|---|---|---|
| Data-Aware | XLSX, CSV | Sort / filter / expand state; summaries as Excel formulas |
| WYSIWYG | XLSX, PDF, HTML | Visual appearance, column widths, conditional formatting |

Required package: `DevExpress.Wpf.Printing`.

> Verify exact method overloads (file-path vs. stream, options object types) via DxDocs MCP if needed.

Docs: https://docs.devexpress.com/content/WPF/117296?md=true.

## Design-Time Features

In Visual Studio with the Unified Component Installer:

- **Quick Actions**: Select a TreeListControl and click the light bulb icon to open its Quick Actions menu — bind `ItemsSource`, add columns, configure the View. (The legacy Smart Tag panel is no longer documented as of v26.2.)
- **Items Source Wizard**: Generates binding + CRUD code for Entity Framework, XPO, OData, and other sources.
- **Toolbox**: Drag `TreeListControl` from the DevExpress toolbox section.

## MVVM: Bind Tree State

| Bindable Property | What It Holds |
|---|---|
| `DataControlBase.SelectedItem` | Single-select item |
| `DataControlBase.SelectedItems` | Multi-select collection |
| `DataControlBase.CurrentItem` | Active (focused) record |

Do not use `DataViewBase.FocusedRow` — it is `[Obsolete]` in favor of `DataControlBase.SelectedItem` / `CurrentItem`.

```xaml
<dxg:TreeListControl ItemsSource="{Binding Employees}"
                     CurrentItem="{Binding CurrentEmployee, Mode=TwoWay}"
                     SelectedItem="{Binding SelectedEmployee, Mode=TwoWay}"/>
```

> Verify exact property names with `devexpress_docs_search` if you need to bind less common state.

## Save / Restore Layout

```csharp
treeListControl1.SaveLayoutToXml("treelist-layout.xml");
treeListControl1.RestoreLayoutFromXml("treelist-layout.xml");
```

The serialized state includes column order, widths, sort, filter, and expand state.

## Compare With Standard WPF TreeView

| Standard `TreeView` | DevExpress `TreeListControl` |
|---|---|
| `TreeView.ItemsSource` (`HierarchicalDataTemplate`) | `TreeListControl.ItemsSource` + `KeyFieldName`/`ParentFieldName` or `ChildNodesPath` |
| Single-column item view | Multi-column tabular view |
| No built-in sorting / filtering | Full sorting, filtering, grouping, summaries |
| No data binding to columns | `TreeListColumn.FieldName` per column |
| Manual TreeViewItem tracking | `TreeListNode` (unbound) or auto-derived from data source |
| `TreeViewItem.IsExpanded` | `TreeListNode.ExpandStateBinding` |
| No virtualization for very large trees | Full row virtualization in Optimized Mode |
