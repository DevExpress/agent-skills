# Modules That Extend the Application Model

A module adds nodes and attributes through model interface extenders. They exist only when the module is registered in the application (`Startup.cs` builder calls such as `.AddViewVariants()`, `.AddConditionalAppearance()`, `.AddValidation()`, or `RequiredModuleTypes`). Writing their nodes without the module loaded has no effect (content goes to `UnusableNodes.xml`). Check registration before editing, and tell the user if the module must be added.

## Contents
- View Variants
- Conditional Appearance
- Validation
- SystemModule extenders
- Platform extenders
- Other and custom modules

## View Variants

Package `DevExpress.ExpressApp.ViewVariantsModule`; registration `.AddViewVariants()` (or `ViewVariantsModule` in `RequiredModuleTypes`).

Nodes (schema `schema-views.md`: `ModelVariants`, `ModelVariant`):

| Node | Element | Key | Attributes |
|---|---|---|---|
| `IModelVariants` | `<Variants>` (single child of every `ListView`, `DetailView`, `DashboardView`) | — | `Current` — Id of the selected `Variant` |
| `IModelVariant` | `<Variant>` | `Id` | `ViewID` (xml name of `View`) — Id of a View of the **same class**; `Caption` (default = the View's caption); `Index` |

Behavior **(docs)**: `ChangeVariantController` shows the `ChangeVariant` action when the View has two or more variants. The "varied" View (the one owning `<Variants>`) is normally the class's default view; include a variant pointing to the default layout too. `NavigationItems GenerateRelatedViewVariantsGroup="True"` adds variants to navigation. The end user's last choice is stored in user differences.

Workflow:
1. Compile the existing views of the class; create each variant view as a new View (see "New List View" in [task-recipes.md](task-recipes.md)) unless it already exists (generator updaters may create them in code).
2. Add `<Variant>` nodes under the varied View.

```xml
<Views>
  <ListView Id="Employee_ListView">
    <Variants Current="Default">
      <Variant Id="Default" ViewID="Employee_ListView" Caption="All columns" Index="0" IsNewNode="True" />
      <Variant Id="Compact" ViewID="Employee_ListView_Compact" Caption="Compact" Index="1" IsNewNode="True" />
    </Variants>
  </ListView>
  <ListView Id="Employee_ListView_Compact" ClassName="MySolution.Module.BusinessObjects.Employee" IsNewNode="True">
    <Columns IsNewNode="True">
      <ColumnInfo Id="FullName" PropertyName="FullName" Index="0" IsNewNode="True" />
      <ColumnInfo Id="Department" PropertyName="Department" Index="1" IsNewNode="True" />
    </Columns>
  </ListView>
</Views>
```

The docs' Model Editor walkthrough uses a separate "varied" View (e.g. `Employee_ListView_Varied`) and then sets `Class.DefaultListView` to it; adding `<Variants>` directly to the default View, as above, is equivalent.

## Conditional Appearance

Package `DevExpress.ExpressApp.ConditionalAppearance`; registration `.AddConditionalAppearance()`.

Rules declared in code with `[Appearance("Id", ...)]` are generated into the model of the declaring class; rules declared only in XAFML are new nodes. Overriding a code rule = a difference on the generated `AppearanceRule[Id]` (no `IsNewNode`).

Path: `BOModel/Class[Name]/AppearanceRules/AppearanceRule[Id]` (schema `schema-bomodel.md`: `ModelAppearanceRule`).

| Attribute | Type / values |
|---|---|
| `Id` | Rule identifier (key) |
| `AppearanceItemType` | `ViewItem` (default), `Action`, `LayoutItem` |
| `TargetItems` | Required (an empty value targets nothing). `ViewItem`: a property name, `Prop1;Prop2`, `*` (all), `*;Prop1;Prop2` (all except listed). `Action`: Action Ids `;`-separated. `LayoutItem`: layout item / group / tabbed group Ids |
| `Context` | `Any` (default), `DetailView`, `ListView`, `View1Id;View2Id`, `Any;ExcludedViewId`, `DetailView;ExtraListViewId` |
| `Criteria` | Criteria over the target object (`[Priority] = 'High'` for a string property, `[Status] = ##Enum#MyApp.Module.BusinessObjects.TaskStatus,Done#` for an enum); empty = always |
| `Method` | Name of a parameterless `bool` method of the class (alternative to `Criteria`) |
| `Priority` | `Int32`; higher overrides lower on the same element |
| `FontColor`, `BackColor` | Color: `Red` or `255, 192, 192` |
| `FontStyle` | `Regular`, `Bold`, `Italic`, `Underline`, `Strikeout`, combined `Bold, Italic` |
| `Visibility` | `Show`, `Hide`, `ShowEmptySpace` |
| `Enabled` | `True` / `False` |

Supported effects **(docs)**: List View cells — font color/style (and Enabled while editing); Detail View property editors — all; layout items and static text — colors, font, visibility; layout groups — font, visibility; Actions — Enabled, Visibility.

```xml
<BOModel>
  <Class Name="MySolution.Module.BusinessObjects.DemoTask">
    <AppearanceRules>
      <AppearanceRule Id="OverdueRed" TargetItems="*"
                      Criteria="[DueDate] &lt; LocalDateTimeToday() And [Status] &lt;&gt; ##Enum#MySolution.Module.BusinessObjects.TaskStatus,Completed#"
                      Context="ListView" FontColor="Red" FontStyle="Bold" Priority="1" IsNewNode="True" />
      <AppearanceRule Id="CompletedReadOnly" TargetItems="*;Status" Criteria="[Status] = ##Enum#MySolution.Module.BusinessObjects.TaskStatus,Completed#"
                      Context="DetailView" Enabled="False" IsNewNode="True" />
      <AppearanceRule Id="HideDeleteForCompleted" AppearanceItemType="Action" TargetItems="Delete"
                      Criteria="[Status] = ##Enum#MySolution.Module.BusinessObjects.TaskStatus,Completed#" Visibility="Hide" IsNewNode="True" />
    </AppearanceRules>
  </Class>
</BOModel>
```

The rule must be on the class whose objects are displayed (or its base class). On a new rule, `AppearanceItemType` is `ViewItem` and `Context` is `Any` unless you write another value.

## Validation

Package `DevExpress.ExpressApp.Validation`; registration `.AddValidation()`.

Paths (schema `schema-validation.md`):
- `Validation/Rules/<RuleType>[Id]` — rules.
- `Validation/Contexts/ValidationContext[Id]` — contexts (generated from rules' `TargetContextIDs`; `Save` and `Delete` are built in).
- `Validation/ErrorMessageTemplates/<RuleType>` — default message templates (`MessageTemplate*` attributes).
- `ActionDesign/Actions/Action[Id]` `ValidationContexts` — validate a custom context when an Action runs.
- `Options/LayoutManagerOptions` and views: `RequiredFieldMark`.

Common rule attributes: `Id` (key), `TargetType` (full type name), `TargetPropertyName`, `TargetContextIDs` (`Save`, `Delete`, custom; `;`-separated), `TargetCriteria`, `CustomMessageTemplate`, `ResultType` (`Error`, `Warning`, `Information`), `SkipNullOrEmptyValues`, `InvertResult`, `TargetCollectionOwnerType` + `TargetCollectionPropertyName` (validate items within a collection).

| Element | Rule-specific attributes |
|---|---|
| `RuleRequiredField` | — |
| `RuleCriteria` | `Criteria`, `UsedProperties` |
| `RuleRange` | `MinimumValue`, `MaximumValue` or `MinimumValueExpression`, `MaximumValueExpression`; `TargetCollectionAggregate` |
| `RuleValueComparison` | `OperatorType` (`Equals`, `NotEquals`, `GreaterThan`, `GreaterThanOrEqual`, `LessThan`, `LessThanOrEqual`), `RightOperand` or `RightOperandExpression` |
| `RuleStringComparison` | `OperatorType` (`Equals`, `NotEquals`, `Contains`, `StartsWith`, `EndsWith`), `OperandValue`, `IgnoreCase` |
| `RuleRegularExpression` | `Pattern` |
| `RuleUniqueValue` | `CriteriaEvaluationBehavior`, `IncludeCurrentObject`, `FoundObjectMessageFormat` |
| `RuleCombinationOfPropertiesIsUnique` | `TargetProperties` (`;`-separated) |
| `RuleObjectExists` | `LooksFor` (type), `Criteria` |
| `RuleIsReferenced` | `LooksFor`, `ReferencePropertyName` |
| `RuleFromBoolProperty` | `UsedProperties` (target property is a bool member) |

```xml
<Validation>
  <Rules>
    <RuleRequiredField Id="Employee_Email_Required" TargetType="MySolution.Module.BusinessObjects.Employee"
                       TargetPropertyName="Email" TargetContextIDs="Save" IsNewNode="True" />
    <RuleRegularExpression Id="Employee_Email_Format" TargetType="MySolution.Module.BusinessObjects.Employee"
                           TargetPropertyName="Email" Pattern="^[^@\s]+@[^@\s]+$" TargetContextIDs="Save"
                           CustomMessageTemplate="Enter a valid e-mail address." IsNewNode="True" />
  </Rules>
</Validation>
```

To relax a rule declared in code, write a difference on its generated node (for example `ResultType="Warning"` or `TargetContextIDs="Approve"`); find its Id in code or existing XAFML.

## SystemModule extenders

Always present. Notable ones (schema marks them `[SystemModule]`): `ListView/Filters` (`CurrentFilterId`, `Filter`), `HiddenActions` on all views, `ShowAutoFilterRow`, `ShowFindPanel`, `NewItemRowPosition`, `PreviewColumnName` on ListView and the `DefaultListView*` counterparts on `Class`, `DetailView.DefaultFocusedItem`, `NavigationItems` (+ `Class.IsNavigationItem`, `NavigationGroupName`), `CreatableItems`, `ActionDesign/ActionToContainerMapping`, `Options/Dashboards`.

## Platform extenders

The schema was generated from a Blazor and a WinForms application with the same modules, and marks what only one platform has:

- **Blazor only** (`Blazor`, `*.Blazor`, `Blazor only`): e.g. `ListView.InlineEditMode`, `PageSize`, `ShowSelectionColumn`, `Column.MinWidth`, `Options.TabPosition`, `RefreshViewOnTabFocus`, `CustomCSSClassName`, `Action.AdaptivePriority`, `ActionDesign/ActionToRibbonMapping`. Put them into the Blazor application's `Model.xafml`.
- **WinForms only** (`Win`, `*.Win`, `WinForms only`): e.g. `Column.GroupSummaryType`, `MaskSettings` and `ToolTipTitle` on view items, layout `TextAlignMode` / `GroupStyle` and spacing options (`LayoutManagerOptions`, `DetailView`), `<LabelItem>` / `<SeparatorItem>` / `<SplitterItem>` layout elements, `Options.Skin`, `Palette`, `MdiDefaultNewWindowTarget`, `<RibbonOptions>`, `<PrintingSettings>`, banded-layout options. Put them into the WinForms application's `Model.xafml`.
- **Both platforms, each through its own extender** (`{Blazor; Win}`): `Options.UIType`, `FormStyle`, `ShowTabImage`, `RestoreTabbedMdiLayout`. Write them to the `Model.xafml` of each platform the user wants changed. Types and defaults differ: `UIType` defaults to `SingleWindowSDI` in Blazor and `MultipleWindowSDI` in WinForms; `RestoreTabbedMdiLayout` to `false` and `true`; `FormStyle` is `FormStyle` in Blazor and `RibbonFormStyle` in WinForms (both have `Standard` and `Ribbon`).

Platform extenders of modules outside the schema (Pivot Grid, Chart, Notifications, ...) are not listed; see below.

## Other and custom modules

The schema also includes attributes from Scheduler (`ListView.ResourceClass`, `SchedulerViewType`, ...), Office (`Member.DocumentStorageFormat`, `PropertyEditor.EnableFormulaBar`), Dashboards (`DashboardNavigationItem`), Reports V2 (`NavigationItems.GenerateRelatedReportsGroup`), Clone Object (`Class.IsCloneable`), AI Integration (`ListView.AIExtensionsEnabled`, `PropertyEditor.AIExtensionsEnabled`; both platforms), File Attachments for WinForms (`Class/FileTypeFilters`, `Member/FileTypeFilters`, `Options/Attachments`), and TreeList editors for WinForms (`Column.AllNodesSummary`).

Not covered: Pivot Grid, Chart, Notifications, Audit Trail, State Machine, Security's model extenders beyond those listed, third-party modules, and project-defined `IModelExtender` interfaces. For them:
1. Find the extender interfaces: in project code (`ExtendModelInterfaces`, `IModelExtender`), or via the DevExpress docs MCP.
2. XML element/attribute names = interface property names unless `[ModelPersistentName]` says otherwise; child list item names come from the item interface name without the `IModel` prefix unless renamed.
3. If the application builds, `scripts/extract-model-schema.ps1 -Project <app.csproj> -OutDir <temp folder>` writes schema files for it (pass a Blazor and a WinForms project separated by a comma to compare platforms). They list the exact element and attribute names of every module the application uses, and label each one with the module or the application's own assembly that adds it (`{MySolution.Module}`).
