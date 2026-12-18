# XAFML Format Rules

An `.xafml` file stores **differences** from the layers below it. XAF reads each element, finds the matching runtime node by element name and key, and applies the attributes.

## File skeleton

```xml
<?xml version="1.0" encoding="utf-8"?>
<Application>
  <!-- difference elements -->
</Application>
```

- The root is always `<Application>`; its attributes are `IModelApplication` properties (`Title`, `Company`, `Logo`, `Description`, ...).
- Files saved by the Model Editor often contain `<SchemaModules>` with module versions. Keep it as is; do not add it when creating a file.
- Order of child elements does not define UI order — `Index` does. Siblings without `Index` come after the indexed ones, sorted by name (layout items by `Id`), not in file order: give every new layout item, group, column and navigation item an `Index`. Append new elements at the end of their parent unless the file has an obvious ordering you can match.

## Elements

| Node kind | XML element | Example |
|---|---|---|
| Single child (property of the parent interface) | The property name | `<Options>`, `<Views>`, `<Columns>`, `<Layout>`, `<OwnMembers>`, `<Variants>`, `<AppearanceRules>` |
| List item | Name registered for the item type (see schema "XML element") | `<ListView>`, `<ColumnInfo>`, `<PropertyEditor>`, `<LayoutGroup>`, `<LayoutItem>`, `<TabbedGroup>`, `<Variant>`, `<AppearanceRule>`, `<RuleRequiredField>`, `<Action>`, `<ActionLink>`, `<Item>` (navigation) |

A list can hold several item types (`<Views>` holds `ListView`, `DetailView`, `DashboardView`; `<Layout>` holds `LayoutGroup`, `LayoutItem`, `TabbedGroup`; `<Items>` of a DetailView holds `PropertyEditor`, `StaticText`, `StaticImage`, `ActionContainerViewItem`, `ControlDetailItem`, `DashboardViewItem`).

## Keys

Each list item is matched by its key attribute (schema "Key attribute"):

| Key | Nodes |
|---|---|
| `Id` | Views, columns, view items, layout elements, variants, appearance rules, validation rules, actions, navigation items, filters, sort properties, image... (default) |
| `Name` | `Class`, `Member`, `Controller`/`ViewController`/`WindowController`, `LocalizationGroup`, `LocalizationItem`, `SchemaModule`, registered editors |
| `ActionId` | `ActionLink` (in `HiddenActions`, controller `Actions`, `ActionContainer`) |
| `ClassName` | `CreatableItem` |
| `ContainerId` | `ActionContainerToRibbonLink` |
| `AssemblyName` / `Folder` | Image sources |

Single child elements have no key. Ancestors written only to reach a change contain just their key ("gap filling"):

```xml
<Views>
  <DetailView Id="Contact_DetailView">
    <Layout>
      <LayoutGroup Id="Main">
        <LayoutGroup Id="SimpleEditors">
          <LayoutGroup Id="Contact">
            <LayoutItem Id="Email" ShowCaption="False" />
          </LayoutGroup>
        </LayoutGroup>
      </LayoutGroup>
    </Layout>
  </DetailView>
</Views>
```

## Attribute names and values

- XML attribute name = property name, except where the schema shows `(xml: ...)`: `ClassName`, `DetailViewID`, `EditorTypeName`, `ViewId` (navigation, dashboard item), `ViewID` (variant), `CurrentFilterId`.
- **Booleans**: `True` / `False`.
- **Enums**: member name (`Index="-1"`, `SortOrder="Descending"`, `MasterDetailMode="ListViewAndDetailView"`, `DataAccessMode="Server"`, `InlineEditMode="Batch"`). Flags: comma-separated (`FontStyle="Bold, Italic"`).
- **Nullable values** (`Boolean?`, `Color?`, `ViewItemVisibility?`): omit to keep "not set".
- **Types** (`EditorTypeName`, `PropertyEditorType`, `TargetType`, member `Type`): full type name, e.g. `DevExpress.ExpressApp.Blazor.Editors.StringPropertyEditor`, `MySolution.Module.BusinessObjects.Contact`.
- **References** (`ClassName`, `DetailViewID`, `ViewId`, `ViewID`, `ActionId`, `ViewItem`, `DefaultListView`, `Current`, `StartupNavigationItem`): the key of the target node.
- **Colors**: a known color name (`Red`, `Maroon`) or `R, G, B` (`255, 192, 192`); `A, R, G, B` with alpha.
- **Criteria**: CriteriaOperator syntax with XML escaping — `Criteria="[Salary] &gt; 1000 And [Name] = 'Active'"`; use single quotes for string literals inside.
  - Enum values: `##Enum#<full enum type name>,<value name>#` — two `#` before `Enum`, one `#` at the end: `Criteria="[Status] &lt;&gt; ##Enum#MyApp.Module.BusinessObjects.TaskStatus,Completed#"`. A trailing `##` does not parse. Do not compare an enum with a string (`[Status] = 'Completed'`): the in-memory evaluator (appearance rules) accepts it, but List View `Criteria`, filters and other database queries fail with it.
  - Dates: functions such as `LocalDateTimeToday()`, `LocalDateTimeThisMonth()`; `[DueDate] &lt; LocalDateTimeToday()`.
- **Sizes** (`MinSize`, `MaxSize`): `Width, Height` (`200, 0`).
- **`SplitLayout.RelativePosition`**: the list view's share of the split view in percent (`60` = 60%), not a fraction (`0.6` = 0.6%).
- **Empty string** to clear an inherited text value: `Caption=""` is a real difference (shows nothing) — only write it when that is the intent.
- Localizable attributes (schema `{localizable}`) written in a language-specific file (`Model.DesignedDiffs.Localization.de.xafml`, `Model.de.xafml`) apply to that language only; the main file holds the default language.

## Special markers

| Marker | Meaning | Use |
|---|---|---|
| `IsNewNode="True"` | The node does not exist in lower layers — create it | New View, Variant, AppearanceRule, validation rule, navigation item/group, layout group/item, custom Member, new ColumnInfo for a path that has no generated column. Required on every element of a new subtree, containers included (a copied View, its `Columns`, `Items`, `Layout`…): XAF ignores a child of a new node without it. Never write it on a node the generator already produces |
| `Removed="True"` | Delete a node produced by a lower layer | Remove a generated layout item/group or navigation item. For columns prefer `Index="-1"` (hide) over removal |
| `Removed="True" IsNewNode="True"` on one node | This file replaces a lower layer's node with its own node of the same Id: the lower layers' content of that node is dropped, only this subtree counts. The Model Editor writes it when a generated node is deleted and one with the same Id is added (a custom `Main` layout group) | Edit inside it like any `IsNewNode` subtree and keep both flags: without `Removed` the subtree merges into the generated node (items placed twice); without `IsNewNode` the node is only deleted (an empty layout). The generator no longer adds to a replaced node: a new property's layout item does not appear there |
| `Index="n"` | Position among siblings; on `ColumnInfo`, `-1` hides the column | Columns, layout elements, navigation items, variants, actions in containers |

Deleting a difference (making a node equal to the lower layer again) = delete the attribute/element from the file, not set it to the default.

## Merging into an existing file

1. Match ancestors by element name + key; never create a second element with the same key under the same parent.
2. If the target element exists, add or replace attributes on it.
3. If an existing `IsNewNode` subtree contains the target, edit inside it — it is fully owned by this file. This includes a node marked both `Removed="True"` and `IsNewNode="True"`; never drop either flag.
4. If the file marks the node `Removed="True"` and the user wants it back, delete that element instead of adding attributes. If it is also `IsNewNode="True"`, deleting it brings the generated node back and discards this file's replacement with everything inside it: do that only when the user wants the generated node back.
5. Keep indentation style (the Model Editor uses 2 spaces) and line endings of the file.

## Which file loads where

- `Model.DesignedDiffs.xafml` in a module project — must be `<EmbeddedResource>` (default in XAF templates). Applies to every application that uses the module.
- `Model.xafml` in an application project (`*.Blazor.Server`, `*.Win`) — copied to the output folder; administrator layer of that application only.
- With Security and database-stored model differences, the application's shared differences live in the database and `Model.xafml` is imported once; tell the user to use **Import Shared Model Difference** after editing it.
- `Model.User.xafml` / `ModelDifference` rows — end-user layer. Do not edit unless asked; tell the user they can override your changes.
- Extra stores: code can add more layers with `e.AddExtraDiffStore(id, store)` in the application's `CreateCustomModelDifferenceStore` event (they load below the application's `Model.xafml`) or `CreateCustomUserModelDifferenceStore` event (above it, below the user's differences). Multi-Tenancy does this: embedded `ServiceModel` / `ProductionModel` XAFML resources (names set in `ModelDifferencesOptions`) and per-tenant differences. If the project calls `AddExtraDiffStore`, find which file or resource it loads before you choose where to write: a higher layer overrides yours. `scripts/Get-XafModel.ps1` does not load these stores; its MERGED output leaves them out.
