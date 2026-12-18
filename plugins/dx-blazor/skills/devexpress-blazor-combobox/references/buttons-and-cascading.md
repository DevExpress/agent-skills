# ComboBox — Buttons & Cascading Comboboxes

**When to use this reference**: Load this reference when adding a Clear button, custom command buttons, or building cascading (dependent) ComboBoxes.

---

## Clear Button and Placeholder

Set `ClearButtonDisplayMode` to `Auto` to show a **Clear** button when the editor has a non-null value. Clicking it sets the value to `null`, so the editor's value type must be nullable (for example `int?` or a reference type).

Use `NullText` to display placeholder text when the value is `null`.

```razor
<DxComboBox Data="@Countries"
            @bind-Value="@SelectedCountry"
            TextFieldName="@nameof(Country.Name)"
            NullText="Select a country…"
            ClearButtonDisplayMode="DataEditorClearButtonDisplayMode.Auto" />

@code {
    record Country(string Name);

    IEnumerable<Country> Countries = new List<Country>
    {
        new("Germany"), new("France"), new("USA"), new("Japan")
    };
    Country SelectedCountry { get; set; }
}
```

| `DataEditorClearButtonDisplayMode` value | Behaviour |
|---|---|
| `Auto` | Button appears when value is non-null |
| `Never` | Button hidden (default) |

> **Note**: The Clear button does not depend on `EditBoxDisplayTemplate` content — it appears with or without a `DxInputBox` in the template. Add `<DxInputBox />` to the template only when users must type (search or `AllowUserInput`).

---

## Hide the Built-In Drop-Down Button

Set `ShowDropDownButton="false"` to hide the toggle button that opens the drop-down:

```razor
<DxComboBox Data="@Cities"
            @bind-Value="@Value"
            ShowDropDownButton="false" />
```

This is useful when you provide a fully custom trigger via command buttons.

---

## Custom Command Buttons

Add `DxEditorButton` components inside a `<Buttons>` tag to display custom icon buttons inside the ComboBox:

```razor
@using DevExpress.Images.Blazor

<DxComboBox Data="@Employees"
            TextFieldName="@nameof(Employee.Text)"
            @bind-Value="@SelectedEmployee">
    <Buttons>
        <DxEditorButton IconUrl="@Icons.Add"
                        Tooltip="Add an employee"
                        Click="@(_ => OpenAddEmployeePopup())" />
    </Buttons>
</DxComboBox>

@code {
    record Employee(int Id, string FullName)
    {
        public string Text => FullName;
    }

    IEnumerable<Employee> Employees = new List<Employee>
    {
        new(1, "John Heart"),
        new(2, "Samantha Bright"),
        new(3, "Arthur Miller"),
    };
    Employee SelectedEmployee { get; set; }

    void OpenAddEmployeePopup() { /* show popup */ }

    protected override void OnInitialized()
        => SelectedEmployee = Employees.FirstOrDefault();
}
```

`DxEditorButton` properties:

| Property | Type | Description |
|---|---|---|
| `IconUrl` | `string` | Button icon — prefer `@Icons.<Name>` from the DevExpress Icon Library (`DevExpress.Images.Blazor` package, `@using DevExpress.Images.Blazor`) |
| `IconCssClass` | `string` | Styles the `IconUrl` icon; icon-font class only when `IconUrl` is empty |
| `Tooltip` | `string` | Tooltip text |
| `Click` | `EventCallback<MouseEventArgs>` | Button click handler |
| `Focusable` | `bool` | Whether the button is in the tab sequence |
| `Enabled` | `bool` | Whether the button is enabled |

---

## Cascading ComboBoxes

Create dependent ComboBoxes by handling `ValueChanged` on the parent and updating the child's `Data` source.

**Do not use `@bind-Value` on the parent** if you need custom logic on change — use separate `Value` and `ValueChanged`:

```razor
<div style="display:flex; gap:1rem;">
    <DxComboBox Data="@Countries"
                TextFieldName="@nameof(Country.Name)"
                Value="@SelectedCountry"
                ValueChanged="@((Country c) => OnCountryChanged(c))"
                NullText="Select country…" />

    <DxComboBox Data="@FilteredCities"
                TextFieldName="@nameof(City.Name)"
                @bind-Value="@SelectedCity"
                NullText="Select city…" />
</div>

@code {
    record Country(int Id, string Name);
    record City(int CountryId, string Name);

    static readonly List<Country> Countries = new()
    {
        new(1, "Germany"), new(2, "France"), new(3, "USA")
    };

    static readonly List<City> AllCities = new()
    {
        new(1, "Berlin"), new(1, "Munich"),
        new(2, "Paris"), new(2, "Lyon"),
        new(3, "New York"), new(3, "Chicago")
    };

    Country SelectedCountry { get; set; } = Countries[0];
    City SelectedCity { get; set; }
    List<City> FilteredCities { get; set; } = new();

    protected override void OnInitialized() => OnCountryChanged(SelectedCountry);

    void OnCountryChanged(Country country)
    {
        SelectedCountry = country;
        FilteredCities = AllCities.Where(c => c.CountryId == country.Id).ToList();
        SelectedCity = FilteredCities.FirstOrDefault();
    }
}
```

> **Key pattern**: Store `ValueChanged` separately (not `@bind-Value`) on the parent ComboBox so you can reset the child's selection when the parent changes.

> **Note — `ValueChanged` handler forms.** A method group whose signature matches the callback (`ValueChanged="@OnCountryChanged"` with `void OnCountryChanged(Country c)` or `Task OnCountryChanged(Country c)`) compiles and is used in DevExpress documentation examples. A typed lambda is also valid:
>
> ```razor
> @* Method group — the signature matches the callback *@
> ValueChanged="@OnCountryChanged"
> ```
>
> ```razor
> @* Typed lambda — equivalent alternative *@
> ValueChanged="@((Country c) => OnCountryChanged(c))"
> ```
>
> If you get **CS1503**, check that the handler's parameter type matches `TValue` (for example `int?` vs `int`); with ambiguous generic inference, specify `TData` and `TValue` explicitly or use the typed lambda.

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| Clear button doesn't show | Set `ClearButtonDisplayMode="DataEditorClearButtonDisplayMode.Auto"`, make sure `Value` is not null, and use a nullable value type (for example `int?` instead of `int`) |
| Clear button missing in custom edit box template | Set `ClearButtonDisplayMode="DataEditorClearButtonDisplayMode.Auto"`, make sure `Value` is not null, and use a nullable value type — `DxInputBox` is not required for the Clear button |
| Child ComboBox doesn't update when parent changes | Use `Value` + `ValueChanged` (not `@bind-Value`) on the parent, and update child `Data` in the handler |
| **CS1503**: cannot convert from 'method group' to 'EventCallback' | The handler signature doesn't match `TValue` (e.g. `int` vs `int?`). Fix the parameter type, or use a typed lambda: `ValueChanged="@((Country c) => OnCountryChanged(c))"` |
| Command button not visible | Verify `<Buttons>` is a direct child of `<DxComboBox>`; check icon CSS class is loaded |
