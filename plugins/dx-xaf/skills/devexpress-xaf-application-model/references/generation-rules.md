# How XAF Generates the Application Model (Zero Layer)

Use this file to "compile" a node: predict what XAF generates for it before any XAFML is applied. Facts marked **(docs)** come from DevExpress documentation; facts marked **(schema)** come from the generated node classes in `schema/`; facts marked **(convention)** describe what XAF typically produces — confirm them against existing XAFML in the project when possible, and tell the user when you relied on one.

## Contents
- Build order
- How a node value is resolved
- Code attributes that feed the model
- BOModel: classes and members
- Views: IDs and attributes
- List View columns
- Detail View items and layout
- Navigation, creatable items
- ActionDesign
- Validation rules and Appearance rules from code
- Generator updaters and custom extenders
- Computed defaults catalog

## Build order

1. XAF collects exported types and controllers from every module (reflection over public types) **(docs)**.
2. Node types are built from model interfaces plus extenders registered with `ExtendModelInterfaces` / `IModelExtender` **(docs)**.
3. Nodes generators populate list nodes lazily; each list node has one generator (see "Nodes generator" in the schema) **(docs, schema)**.
4. Generator updaters registered in `ModuleBase.AddGeneratorUpdaters` run right after their generator **(docs)**.
5. Differences are merged: modules' `Model.DesignedDiffs.xafml` in module order, then the application's `Model.xafml`, then user differences **(docs)**.

Generators and their nodes **(docs, schema)**:

| Generator | Populates |
|---|---|
| `ModelBOModelClassNodesGenerator` | `BOModel/Class` — one per business class |
| `ModelBOModelMemberNodesGenerator` | `Class/OwnMembers/Member` — public members declared in that class |
| `ModelClassInterfacesNodesGenerator` | `Class/InterfaceLinks` |
| `AppearanceRulesModelNodesGenerator` | `Class/AppearanceRules` — from `[Appearance]` attributes |
| `ModelViewsNodesGenerator` | `Views` — Detail, List, Lookup List Views per class, nested List Views |
| `ModelListViewColumnsNodesGenerator` | `ListView/Columns` |
| `ModelDetailViewItemsNodesGenerator` | `DetailView/Items` (and DashboardView items) |
| `ModelDetailViewLayoutNodesGenerator` | `DetailView/Layout` |
| `ModelListViewFiltersGenerator` | `ListView/Filters` — from `[ListViewFilter]` |
| `ModelActionsNodesGenerator` | `ActionDesign/Actions` (+ `ChoiceActionItems` for choice actions) |
| `ModelControllersNodesGenerator` / `ModelControllerActionsNodesGenerator` | `ActionDesign/Controllers` and their `Actions` links |
| `ModelActionContainersGenerator` | `ActionDesign/ActionToContainerMapping` — one container per Action `Category` |
| `NavigationItemNodeGenerator` | `NavigationItems` — classes with `IsNavigationItem` |
| `ModelCreatableItemsGenerator` | `CreatableItems` — classes with `IsCreatableItem` |
| `ModelValidationRulesNodeGenerator` / `ModelValidationContextsNodeGenerator` | `Validation/Rules`, `Validation/Contexts` |
| `ModelLocalizationNodesGenerator` / `ModelLocalizationGroupGenerator` | `Localization` |
| `ImageSourceNodesGenerator` | `ImageSources` |
| `ModelRegisteredViewItemsGenerator` | `ViewItems` (registered property editors / view items) |
| `ModelOptionsNodesGenerator`, `TemplatesModelNodeGenerator` | Empty; exist so updaters can attach |

Single child nodes (`Options`, `Columns`, `Layout`, `Items`, `OwnMembers`, `Variants`, `AppearanceRules`, `HiddenActions`, `Sorting`, `SplitLayout`, ...) **always exist** under an existing parent — do not mark them `IsNewNode` there. Inside a brand-new subtree (a new View or navigation group), `IsNewNode="True"` is required on every element, containers included: XAF ignores a child of a new node that does not carry it.

## How a node value is resolved

For an attribute of a node, the effective value is the first of:

1. The value in the highest layer that sets it (XAFML differences).
2. A value set by a generator / generator updater (from code attributes, type info).
3. The schema default: a constant (`default true`), a value inherited from another node (`default = ModelMember.Caption`), or a computed value (`default logic X.Get_Y`).

Inherited defaults are live links: a `ColumnInfo` without its own `Caption` shows the current `Member.Caption`, which itself may come from a `[XafDisplayName]` attribute or from a `Class/OwnMembers/Member` difference. So to change a caption everywhere, change the `Member`; to change it in one View only, change the `ColumnInfo` / `PropertyEditor`.

## Code attributes that feed the model

Read these attributes from the business class source; each sets the generated value of a model attribute.

| Code attribute | Model effect |
|---|---|
| `[ModelDefault("Prop", "Value")]` on a class or member | Sets `Prop` of the `Class` / `Member` node directly (any property, value as written in XAFML) |
| `[XafDisplayName("...")]`, `[DisplayName("...")]` | `Class.Caption` / `Member.Caption` |
| (no caption attribute) | Caption = name split at capitals: `FirstName` → `First Name` **(convention)** |
| `[DefaultClassOptions]` | `IsNavigationItem=True` (group `Default`), `IsCreatableItem=True`, class visible in reports/dashboards |
| `[NavigationItem]`, `[NavigationItem("Group")]` | `IsNavigationItem`, `NavigationGroupName` |
| `[CreatableItem]` | `IsCreatableItem` |
| `[ImageName("...")]` | `Class.ImageName` (default for view images) |
| `[DefaultProperty("P")]` / `[XafDefaultProperty("P")]` / `[FriendlyKeyProperty("P")]` | `Class.DefaultProperty` / `FriendlyKeyProperty`; first List View column, Lookup List View column, `ObjectCaptionFormat` |
| Name in `Name, Title, Subject, Caption, Description, Benennung, Nombre, Nome` | Default property when no attribute **(docs)** |
| `[DefaultListViewOptions(allowEdit, newItemRowPosition)]` / `(MasterDetailMode...)` | `Class.DefaultListViewAllowEdit`, `DefaultListViewNewItemRowPosition`, `DefaultListViewMasterDetailMode` |
| `[VisibleInListView(false)]` | Column generated with `Index=-1` **(docs)** |
| `[VisibleInDetailView(false)]`, `[VisibleInLookupListView(...)]` | Item not placed in layout / lookup column rules |
| `[HideInUI(...)]`, `[Browsable(false)]` | No column / item generated **(docs)** |
| `[Index(n)]` | `Member.Index` (order of columns/items) |
| `[FieldSize]`, `[Size]`, `[StringLength]` (unlimited → memo) | `Member.Size`; unlimited strings become sizeable editors |
| `[ImmediatePostData]`, `[ToolTip]`, `[EditorAlias]`, `[DataSourceProperty]`, `[DataSourceCriteria]`, `[LookupEditorMode]`, `[CaptionsForBoolValues]`, `[ImagesForBoolValues]`, `[ImageEditor]` | Same-named `Member` attributes **(docs)** |
| `[ReadOnly(true)]`, property without setter | `Member.AllowEdit=False` |
| `[ExpandObjectMembers(...)]` | Columns/items for the referenced object's members **(docs)** |
| `[DetailViewLayout("GroupId", LayoutGroupType, index)]` | Named layout groups in the generated Detail View layout **(docs)** |
| `[ListViewFilter(...)]` | `ListView/Filters/Filter` |
| `[Appearance("Id", ...)]` | `Class/AppearanceRules/AppearanceRule[Id]` |
| `[RuleRequiredField(...)]` and other rule attributes | `Validation/Rules/Rule*` |

## BOModel: classes and members

- `<Class Name="Namespace.TypeName">` — key is the **full type name**; one per business class registered in the modules (entities, non-persistent `[DomainComponent]` classes, and types referenced by them).
- `Caption`, `ImageName`, `DefaultProperty`, `IsNavigationItem`, ... — see the attribute table.
- `DefaultListView`, `DefaultDetailView`, `DefaultLookupListView` reference the generated view IDs below; change them to point the class to a custom view.
- `OwnMembers/Member Name="Prop"` — only members **declared** in this class (inherited ones live under the base class). `Name` is the member name; members of referenced objects are not listed.
- Custom (model-only) members: `<Member Name="X" IsCustom="True" Type="System.String" IsNewNode="True" />`; calculated: add `IsCalculated="True" Expression="[FirstName] + ' ' + [LastName]"`.

## Views: IDs and attributes

Generated per class **(convention; the `_ListView`/`_DetailView` forms also appear in docs samples)**:

| View | Id | Notes |
|---|---|---|
| Detail View | `{ShortName}_DetailView` | `ShortName` = class name without namespace |
| List View | `{ShortName}_ListView` | |
| Lookup List View | `{ShortName}_LookupListView` | Single column for the default property, when one exists |
| Nested List View (collection property) | `{OwnerShortName}_{CollectionProperty}_ListView` | Shown inside the owner's Detail View; `ClassName` is the collection item type |

When two classes have the same short name in different namespaces, IDs are disambiguated — find the actual ID in code references (`"..._ListView"` strings, `TargetViewId`) or existing XAFML instead of guessing.

Generated attributes: `ClassName` (xml for `ModelClass`), `Caption` (= class caption by default), `ImageName` (= `Class.DefaultListViewImage` / `DefaultDetailViewImage`), `ListView.DetailView` (xml `DetailViewID`, = `Class.DefaultDetailView`), `AllowEdit` (= `Class.DefaultListViewAllowEdit`), `MasterDetailMode`, `DataAccessMode` (= `Options.DataAccessMode`; Blazor lookup and tree list views default to `Queryable`).

## List View columns (docs: List View Column Generation)

These rules apply to **generated** List Views only (`{ShortName}_ListView`, lookup and nested List Views, and views added by generator updaters). A new List View that you add with `IsNewNode="True"` gets no generated columns: write each column you want, with `PropertyName` and `IsNewNode="True"`, and leave the others out.

- One `<ColumnInfo>` per public member, in declaration order; `Id` and `PropertyName` = member name.
- Visible columns have `Index >= 0`; hidden columns have `Index=-1`.
- The default property column comes first (`Index=0`) and is sorted ascending (`SortIndex=0`, `SortOrder=Ascending`) when its type is comparable; other columns have `SortIndex=-1`, `SortOrder=None`.
- `[VisibleInListView(false)]` → column exists with `Index=-1`. `[Browsable(false)]` / `[HideInUI(ListView...)]` → no column.
- Reference properties get a column that displays the referenced object's default property. Collection properties get no column.
- `[ExpandObjectMembers(InListView)]` → columns for the referenced class members; their `PropertyName` is a path like `Department.Title` **(convention for the Id: same path)**.
- In a derived class that declares its own properties, columns for inherited properties are generated hidden (`Index=-1`) **(docs, wording ambiguous)**; a derived class without own properties shows the ancestor's visible columns.
- Lookup List View: one column — the default property — when the class has one; otherwise all columns, filtered by `[VisibleInLookupListView]`.
- Default widths (WinForms; Blazor ignores width): default property 400 (lookup 340), short value types 50, others 70 (lookup 50) **(docs)**.

To reorder, compile the full column list with effective `Index` values first, then write new `Index` values only for columns whose index changes.

## Detail View items and layout

**Items** (`ModelDetailViewItemsNodesGenerator`): one `<PropertyEditor Id="Member" PropertyName="Member">` per visible member, including reference and collection members (collections use a list property editor that shows the nested List View). `ExpandObjectMembers` adds items with path names.

**Layout** (`ModelDetailViewLayoutNodesGenerator`). **Get the real tree with `scripts/Get-XafModel.ps1 -Node Views/<View>/Layout -Show generated`**: the generator's groups depend on the class shape and the DevExpress version. For example, in XAF v26.1 and v26.2 an EF Core class `Employee : Person` with an unlimited-size `Notes` string and one collection gets `Main/SimpleEditors/Employee/Employee_col1|Employee_col2` (Notes in `Employee_col2`, no `SizeableEditors` group), `Main/SimpleEditors/Person`, and `Main/Tasks_Group` (no `Tabs` group). Use the tree below only to read the script's output or when the script cannot run — an older, simpler convention **(convention, not verified for your project)**:

```xml
<Layout>
  <LayoutGroup Id="Main">
    <LayoutGroup Id="SimpleEditors">
      <LayoutGroup Id="Person">            <!-- one group per class in the hierarchy that declares simple members; Id = class short name -->
        <LayoutItem Id="FirstName" ViewItem="FirstName" />
        <LayoutItem Id="LastName" ViewItem="LastName" />
      </LayoutGroup>
      <LayoutGroup Id="Contact">
        <LayoutItem Id="Email" ViewItem="Email" />
      </LayoutGroup>
    </LayoutGroup>
    <LayoutGroup Id="SizeableEditors">     <!-- memo (unlimited size) strings, images, rich text -->
      <LayoutItem Id="Notes" ViewItem="Notes" />
    </LayoutGroup>
    <TabbedGroup Id="Tabs">                <!-- collection properties, one tab (LayoutGroup) per collection -->
      <LayoutGroup Id="Tasks">
        <LayoutItem Id="Tasks" ViewItem="Tasks" />
      </LayoutGroup>
    </TabbedGroup>
  </LayoutGroup>
</Layout>
```

- Group IDs vary: class groups may be split into column subgroups (for example `Person_col1`, `Person_col2`), automatically created wrapping groups use an `Auto...` prefix (WinForms) or `Group`/`GroupN` (Blazor) **(docs)**, empty sections are omitted, and `[DetailViewLayout]` adds groups with the IDs given in code.
- `LayoutItem Id` normally equals the view item `Id`; `ViewItem` references `Items/*[Id]`.
- Because group IDs are not predictable, prefer this order of evidence: (1) `Get-XafModel.ps1` output, (2) existing XAFML of the project for the same view, (3) XAFML of analogous views, (4) the convention above — and tell the user when you used (2)–(4).
- `FreezeLayout="True"` stops regeneration when the class changes **(docs)**.

Safe layout edits that do not depend on unknown group IDs: changing attributes of a `LayoutItem` found via its item Id path, adding a new group (`IsNewNode`) at a known parent (`Main` is stable), and hiding items. Moving an item = add it in the new group (`IsNewNode="True"`) and mark the old `LayoutItem` `Removed="True"`.

## Navigation, creatable items

- `NavigationItems/Items/Item[Id=GroupName]/Items/Item[Id={ShortName}_ListView]` with `ViewId` = the class's default List View. `[DefaultClassOptions]` uses group `Default`; `[NavigationItem("Sales")]` uses group `Sales` **(convention)**.
- Item `Caption` defaults to the view caption (`ModelNavigationItemDomainLogic`); groups default to their Id.
- `CreatableItems/CreatableItem[ClassName=full type name]` for classes with `IsCreatableItem`. The generator reads `IsCreatableItem` from the class attributes: `IsCreatableItem="False"` on a `Class` node in a diff does not remove the item. Remove the `CreatableItem` node instead (`Removed="True"`) **(docs)**.

## ActionDesign

- `Actions/Action[Id]` — `Id` = the Action's `Id` from code (`new SimpleAction(this, "MyActionId", ...)`). Built-in IDs include `New`, `Delete`, `Save`, `SaveAndClose`, `SaveAndNew`, `Cancel`, `Refresh`, `Edit`, `ShowNavigationItem`, `ChangeVariant`, `Export`, `ResetViewSettings` **(convention)** — find custom ones in controller code.
- `Controllers/Controller|ViewController|WindowController[Name]` — `Name` = full type name of the controller.
- `ActionToContainerMapping/ActionContainer[Id]` — one per Action `Category` (`PredefinedCategory` names such as `Edit`, `RecordEdit`, `View`, `Tools`, `Export`, `Filters`, `ObjectsCreation`, `Search`).

## Validation rules and Appearance rules from code

- Rule attributes on classes/members become `Validation/Rules/Rule*[Id]` with properties copied from the attribute; when the attribute sets no Id, XAF generates one — read it from existing XAFML or set an explicit Id in code rather than guessing.
- `[Appearance("RuleId", ...)]` becomes `Class/AppearanceRules/AppearanceRule[Id=RuleId]` on the declaring class; its attributes (`TargetItems`, `Criteria`, `FontColor`, ...) default to the attribute values (`default = Attribute.X` in the schema). A difference on such a node overrides the code values.

## Generator updaters and custom extenders

- `ModelNodesGeneratorUpdater<TGenerator>.UpdateNode(ModelNode node)` (registered in `AddGeneratorUpdaters`) can add, remove, or change generated nodes — apply its code to your compiled result (for example `Employee_ListView_FewColumns` views added by an updater exist in the zero layer and must not get `IsNewNode`).
- `ExtendModelInterfaces(ModelInterfaceExtenders extenders)` with `extenders.Add<IModelListView, IMyExtender>()` adds attributes/child nodes. Their XML names are the interface property names (unless `[ModelPersistentName]`), defaults come from `[DefaultValue]` or a `DomainLogic` class.
- Code that edits `Application.Model` at runtime (controllers) writes to the user layer and is not part of the compiled lower layers.

## Computed defaults catalog

The schema lists, for each attribute, where its default comes from. Common `logic` entries:

| Logic | Result |
|---|---|
| `ModelObjectViewLogic.Get_Caption` | View caption = class `Caption` |
| `ModelListViewLogic.Get_AllowEdit` / `Get_MasterDetailMode` | `Class.DefaultListViewAllowEdit` / `DefaultListViewMasterDetailMode` |
| `ModelListViewLogic.Get_DataAccessMode` | `Options.DataAccessMode` (lookup/tree list views: `Queryable` in Blazor) |
| `ModelDetailViewLogic.Get_AllowEdit` | `True` unless the class/view is read-only |
| `ModelClassLogic.Get_ObjectCaptionFormat` | `{0:DefaultProperty}` when a default property exists |
| `ModelClassLogic.Get_DefaultListViewImage` / `Get_DefaultDetailViewImage` | `Class.ImageName` |
| `ModelColumnDomainLogic.Get_Width` | Width table above |
| `ModelMemberLogic.Get_PropertyEditorType` | Editor registered for the member type (`ViewItems/PropertyEditors`) or `[EditorAlias]` |
| `ModelMemberLogic.Get_AllowEdit` | `False` for read-only members |
| `ModelNavigationItemDomainLogic.Get_Caption` | Caption of the referenced View (or the Id for groups) |
| `ModelVariantLogic.Get_Caption` | Caption of the referenced View |
| `ModelLayoutGroupLogic.Get_Caption` | Class caption for class groups; split Id otherwise |
| `RuleBasePropertiesLogic.Get_Name` | Rule Id |
| `ModelAppearanceRuleLogic.Get_AppearanceItemType` / `Get_Context` | `ViewItem` / `Any` unless the code attribute sets them |
