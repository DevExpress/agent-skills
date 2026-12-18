# Task Recipes

All examples use this business class (EF Core or XPO — the model is the same):

```csharp
namespace MySolution.Module.BusinessObjects;

[DefaultClassOptions]
[DefaultProperty(nameof(FullName))]
public class Employee : BaseObject {
    public virtual string FirstName { get; set; }
    public virtual string LastName { get; set; }
    public string FullName => $"{FirstName} {LastName}";
    public virtual string Email { get; set; }
    [FieldSize(FieldSizeAttribute.Unlimited)]
    public virtual string Notes { get; set; }
    public virtual Department Department { get; set; }
    public virtual IList<DemoTask> Tasks { get; set; } = new ObservableCollection<DemoTask>();
}
```

Snippets show only the part under `<Application>`; merge them into the target file following [xafml-format.md](xafml-format.md).

## Contents
- Worked example: compile, change, diff
- Captions
- List View columns, sorting, grouping
- List View options
- New List View (copy of a generated one)
- Detail View layout
- Navigation
- Actions
- Application and Options
- Member editor settings
- Predefined List View filters
- Localization

## Worked example: compile, change, diff

Request: "In the Employee list, hide Email and show Department right after the name."

1. **Path**: `Views/ListView[Employee_ListView]/Columns`.
2. **Compile** (generation rules — default property first, then declaration order; collections get no column):

   | ColumnInfo Id | Index | Source |
   |---|---|---|
   | FullName | 0 | default property, `SortIndex=0`, `SortOrder=Ascending` |
   | FirstName | 1 | declaration order |
   | LastName | 2 | |
   | Email | 3 | |
   | Notes | 4 | |
   | Department | 5 | reference → shows `Department` default property |

   Then overlay existing differences for `Employee_ListView` from the module's `Model.DesignedDiffs.xafml` (and the app's `Model.xafml` when editing a higher layer). Suppose there are none.
3. **Change**: FullName 0, Department 1, FirstName 2, LastName 3, Notes 4, Email hidden.
4. **Diff**: Department 5→1, FirstName 1→2, LastName 2→3, Email 3→-1. FullName and Notes are unchanged — not written.
5. **Write**:

```xml
<Views>
  <ListView Id="Employee_ListView">
    <Columns>
      <ColumnInfo Id="Department" Index="1" />
      <ColumnInfo Id="FirstName" Index="2" />
      <ColumnInfo Id="LastName" Index="3" />
      <ColumnInfo Id="Email" Index="-1" />
    </Columns>
  </ListView>
</Views>
```

If the file already had `<ColumnInfo Id="Email" Index="2" />`, that element is updated in place, not duplicated.

## Captions

Everywhere (class and member level — affects views, navigation, captions that inherit from them):

```xml
<BOModel>
  <Class Name="MySolution.Module.BusinessObjects.Employee" Caption="Staff Member">
    <OwnMembers>
      <Member Name="Email" Caption="E-mail address" />
    </OwnMembers>
  </Class>
</BOModel>
```

Members inherited from a base class are edited under the base class's `<Class>`; to rename them for one class only, change the column/property editor in that class's views.

One view only:

```xml
<Views>
  <ListView Id="Employee_ListView" Caption="All Staff">
    <Columns>
      <ColumnInfo Id="Email" Caption="Mail" />
    </Columns>
  </ListView>
  <DetailView Id="Employee_DetailView">
    <Items>
      <PropertyEditor Id="Email" Caption="Mail" />
    </Items>
  </DetailView>
</Views>
```

## List View columns, sorting, grouping

```xml
<ListView Id="Employee_ListView" IsGroupPanelVisible="True" IsFooterVisible="True">
  <Columns>
    <ColumnInfo Id="FullName" SortIndex="-1" SortOrder="None" />
    <ColumnInfo Id="LastName" SortIndex="0" SortOrder="Ascending" />
    <ColumnInfo Id="Department" GroupIndex="0" />
    <ColumnInfo Id="Email" Width="200" />
  </Columns>
</ListView>
```

- XAF sorts every generated List View by its default-property column (`SortIndex="0"`, `SortOrder="Ascending"`; `Get-XafModel.ps1 -Node Views/<View>/Columns -Show generated` shows which column). To make another column the first sort, reset that column (`SortIndex="-1" SortOrder="None"`, as above) or give it `SortIndex="1"`; otherwise two columns have `SortIndex="0"`.
- The same applies when you sort with a `Sorting` node: `<Sorting><SortProperty Id="DueDate" PropertyName="DueDate" Direction="Descending" IsNewNode="True" /></Sorting>` (new node: `IsNewNode`) — also reset the generated column sort, so that only one sort is defined.
- Showing a column for a member of a referenced object (no generated column exists):

```xml
<ColumnInfo Id="Department.Office" PropertyName="Department.Office" Index="4" IsNewNode="True" />
```

- Column summary: `<ColumnInfo Id="Salary"><Summary><ColumnSummaryItem Id="SumSalary" SummaryType="Sum" IsNewNode="True" /></Summary></ColumnInfo>` (with `IsFooterVisible="True"` on the view).

## List View options

```xml
<!-- MySolution.Module\Model.DesignedDiffs.xafml (all platforms) -->
<ListView Id="Employee_ListView" MasterDetailMode="ListViewAndDetailView" Criteria="[Department] Is Not Null"
          DataAccessMode="Server" AllowNew="False" />

<!-- MySolution.Blazor.Server\Model.xafml (Blazor-only attributes) -->
<ListView Id="Employee_ListView" AllowEdit="True" InlineEditMode="Batch" PageSize="50" ShowAutoFilterRow="True" />
```

- In-place editing needs `AllowEdit="True"`: `InlineEditMode` only selects how cells are edited (its default is already `Inline`), and a List View with `AllowEdit="False"` (the generated default unless `[DefaultListViewOptions]` sets it) stays read-only. In Blazor, `MasterDetailMode="ListViewAndDetailView"` disables in-place editing. Docs: [List View Edit Modes](https://docs.devexpress.com/eXpressAppFramework/113249/ui-construction/views/list-view-edit-modes).
- With `MasterDetailMode="ListViewAndDetailView"`, the detail panel shows the `MasterDetailView` form (default: the `DetailViewID` form). To give the panel its own form, set `MasterDetailView`, not `DetailViewID`: see "New Detail View" below.

## New List View (copy of a generated one)

A new View is a new subtree — write its full content. XAF generates no columns for it: list only the columns to show, each with `PropertyName` and `IsNewNode="True"` (the `Columns` container too). Here a compact list with two columns, used by a navigation item:

```xml
<Views>
  <ListView Id="Employee_ListView_Compact" ClassName="MySolution.Module.BusinessObjects.Employee"
            Caption="Employees (compact)" IsNewNode="True">
    <Columns IsNewNode="True">
      <ColumnInfo Id="FullName" PropertyName="FullName" Index="0" SortIndex="0" SortOrder="Ascending" IsNewNode="True" />
      <ColumnInfo Id="Department" PropertyName="Department" Index="1" IsNewNode="True" />
    </Columns>
  </ListView>
</Views>
<NavigationItems>
  <Items>
    <Item Id="Default">
      <Items>
        <Item Id="Employee_ListView_Compact" ViewId="Employee_ListView_Compact" Caption="Staff (compact)" IsNewNode="True" />
      </Items>
    </Item>
  </Items>
</NavigationItems>
```

To make it the class's default: `<Class Name="MySolution.Module.BusinessObjects.Employee" DefaultListView="Employee_ListView_Compact" />`.

New Detail View: same pattern with `<DetailView Id="..." ClassName="..." IsNewNode="True">`, an `<Items>` list of `<PropertyEditor Id="X" PropertyName="X" IsNewNode="True" />`, and a `<Layout>` that places the items. Then attach it to a List View with the attribute for the place where it should appear:

- `DetailViewID="Employee_DetailView_Short"`: the form that opens when a user clicks (Blazor) or double-clicks (WinForms) a row of this List View. In master-detail mode, it also fills the detail panel unless `MasterDetailView` is set.
- `MasterDetailView="Employee_DetailView_Short"` with `MasterDetailMode="ListViewAndDetailView"`: only the detail panel next to the list. Use it when the form that opens from the list must stay as it is. The list's share of the width: `<SplitLayout RelativePosition="60" />` (percent).

Docs: [IModelListView.MasterDetailView](https://docs.devexpress.com/eXpressAppFramework/DevExpress.ExpressApp.Model.IModelListView.MasterDetailView).

## Detail View layout

Get the real layout first. Group Ids and the place of each item depend on the class shape and the DevExpress version, so do not assume a typical tree:

```powershell
pwsh <skill folder>/scripts/Get-XafModel.ps1 -Project <app .csproj> -Node Views/Contact_DetailView/Layout -Show generated
```

Suppose it prints (one possible shape — yours will differ):

```xml
<Layout>
  <LayoutGroup Id="Main" Index="0" ShowCaption="False" Direction="Vertical">
    <LayoutGroup Id="SimpleEditors" Index="0" ShowCaption="False" Direction="Vertical">
      <LayoutGroup Id="Contact" Index="0" Caption="Contact" ShowCaption="True" Direction="Horizontal">
        <LayoutGroup Id="Contact_col1" Index="0" ShowCaption="False" Direction="Vertical">
          <LayoutItem Id="Phone" Index="0" ViewItem="Phone" />
        </LayoutGroup>
        <LayoutGroup Id="Contact_col2" Index="1" ShowCaption="False" Direction="Vertical">
          <LayoutItem Id="Biography" Index="0" ViewItem="Biography" />
        </LayoutGroup>
      </LayoutGroup>
    </LayoutGroup>
    <LayoutGroup Id="Orders_Group" Index="1" ShowCaption="True" Direction="Horizontal">
      <LayoutItem Id="Orders" Index="0" ViewItem="Orders" />
    </LayoutGroup>
  </LayoutGroup>
</Layout>
```

Hide the Phone caption and move `Biography` into its own captioned group between the fields and the Orders list:

```xml
<DetailView Id="Contact_DetailView">
  <Layout>
    <LayoutGroup Id="Main">
      <LayoutGroup Id="SimpleEditors">
        <LayoutGroup Id="Contact">
          <LayoutGroup Id="Contact_col1">
            <LayoutItem Id="Phone" ShowCaption="False" />
          </LayoutGroup>
          <LayoutGroup Id="Contact_col2">
            <LayoutItem Id="Biography" Removed="True" />
          </LayoutGroup>
        </LayoutGroup>
      </LayoutGroup>
      <LayoutGroup Id="Background" Caption="Background" ShowCaption="True" Index="1" IsNewNode="True">
        <LayoutItem Id="Biography" ViewItem="Biography" Index="0" IsNewNode="True" />
      </LayoutGroup>
      <LayoutGroup Id="Orders_Group" Index="2" />
    </LayoutGroup>
  </Layout>
</DetailView>
```

- Remove the moved item at the exact path the script printed (`Main/SimpleEditors/Contact/Contact_col2`). `Removed` on a group or item that is not generated does nothing; the script reports it as UNUSABLE.
- Re-index siblings so the new group lands where requested: here `Background` = 1 collides with `Orders_Group` (generated `Index="1"`), so `Orders_Group` moves to 2. Collections are in `<Name>_Group` with one collection and in a `Tabs` `TabbedGroup` with several, when the generator does that for your version — the script shows which.
- Check the result with `-Show merged`: the item appears once (no WARNING) and in the requested place.
- Take an item out of the layout but keep its editor in `Items`: `Removed="True"` on its `LayoutItem`.
- Replace a whole generated group (often `Main`) with your own structure: write it with `Removed="True" IsNewNode="True"` and `IsNewNode="True"` on every child, as the Model Editor does. Only what you write is shown, and properties added to the class later get no layout item there. Prefer moving and removing single items when they do the job.
- Two columns: a parent `LayoutGroup` with `Direction="Horizontal"` containing two child groups.
- Keep a customized layout from regenerating: `<DetailView Id="Employee_DetailView" FreezeLayout="True">`.

## Navigation

```xml
<NavigationItems StartupNavigationItem="Employee_ListView">
  <Items>
    <Item Id="HR" Caption="Human Resources" ImageName="BO_Employee" Index="0" IsNewNode="True">
      <Items IsNewNode="True">
        <Item Id="Employee_ListView" ViewId="Employee_ListView" IsNewNode="True" />
      </Items>
    </Item>
    <Item Id="Default">
      <Items>
        <Item Id="Employee_ListView" Removed="True" />
        <Item Id="Department_ListView" Visible="False" />
      </Items>
    </Item>
  </Items>
</NavigationItems>
```

Moving a generated item between groups = new item in the target group + `Removed="True"` in the source group (or change `[NavigationItem("HR")]` in code). `StartupNavigationItem` references the item Id.

The New action's drop-down lists the `CreatableItems`, generated for classes with `[DefaultClassOptions]` or `[CreatableItem]`. To take a class out of it, remove its item (in one app's `Model.xafml` for one platform only):

```xml
<CreatableItems>
  <CreatableItem ClassName="MySolution.Module.BusinessObjects.Department" Removed="True" />
</CreatableItems>
```

`IsCreatableItem="False"` on the `Class` node does not do this: XAF generates `CreatableItems` from the class attributes, so the class stays in the drop-down. Removing the item does not change navigation, and users can still create the class from its own List View.

## Actions

```xml
<ActionDesign>
  <Actions>
    <Action Id="Delete" Caption="Remove" ConfirmationMessage="Remove the selected records?" />
    <Action Id="MyCustomActionId" ImageName="Action_Export" Shortcut="Control+E" />
  </Actions>
</ActionDesign>
<Views>
  <ListView Id="Employee_ListView">
    <HiddenActions>
      <ActionLink ActionId="New" IsNewNode="True" />
    </HiddenActions>
  </ListView>
</Views>
```

## Application and Options

```xml
<Application Title="Staff Portal" Company="Contoso">
  <Options DataAccessMode="Server" LookupSmallCollectionItemCount="50">
    <LayoutManagerOptions EnableCaptionColon="False" />
  </Options>
</Application>
```

Platform options go to the platform application's `Model.xafml`: Blazor-only ones (`TabPosition`, `RefreshViewOnTabFocus`, ...) to the Blazor app, WinForms-only ones (`Skin`, `MdiDefaultNewWindowTarget`, ...) to the WinForms app. `UIType`, `FormStyle`, `ShowTabImage` and `RestoreTabbedMdiLayout` exist on both platforms: set them in each app the user wants changed, for example:

```xml
<!-- MySolution.Win\Model.xafml -->
<Application>
  <Options UIType="TabbedMDI" FormStyle="Ribbon" />
</Application>
```

## Member editor settings

```xml
<Class Name="MySolution.Module.BusinessObjects.Employee">
  <OwnMembers>
    <Member Name="Email" EditMask="[a-z0-9._%+-]+@[a-z0-9.-]+" EditMaskType="RegEx" ToolTip="Work e-mail" />
    <Member Name="Department" LookupEditorMode="AllItemsWithSearch" DataSourceCriteria="[IsActive] = True" ImmediatePostData="True" />
    <Member Name="Notes" RowCount="6" />
  </OwnMembers>
</Class>
```

## Predefined List View filters

```xml
<ListView Id="Employee_ListView">
  <Filters CurrentFilterId="WithDepartment">
    <Filter Id="All" Caption="All" Index="0" IsNewNode="True" />
    <Filter Id="WithDepartment" Caption="With department" Criteria="[Department] Is Not Null" Index="1" IsNewNode="True" />
  </Filters>
</ListView>
```

## Localization

```xml
<Localization>
  <LocalizationGroup Name="Messages">
    <LocalizationItem Name="MyCustomMessage" Value="Operation complete." IsNewNode="True" />
  </LocalizationGroup>
</Localization>
```

Put translations of localizable attributes (captions, messages) into `Model.DesignedDiffs.Localization.<lang>.xafml` / `Model.<lang>.xafml` with the same node path.
