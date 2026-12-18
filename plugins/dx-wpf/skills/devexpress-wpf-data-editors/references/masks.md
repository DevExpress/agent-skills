# Masks — DevExpress WPF Data Editors

Masks restrict and format input on `TextEdit` and its descendants. The same mask machinery covers everything from "phone number with literals" to "currency value with culture-aware decimal separator" to "any regex with autocomplete."

> **Bind `EditValue`, not `Text`.** With `MaskType.Numeric` / `DateTime`, mask handling depends on the value being the correct type. `Text` is always `string` and the mask may apply incorrectly.

## When to Use This Reference

Use this when you need to:

- Restrict input to numeric, currency, or percentage values
- Enforce a date / time / timespan format with caret navigation between sections
- Edit `DateTimeOffset` values in `TextEdit` / `DateEdit` and display them in a specific time zone (`TimeZone`, v26.2+)
- Accept fixed-format strings (phone, ZIP, SSN, license plate) via a literal mask
- Accept a free-form pattern using regular expressions, optionally with autocomplete
- Implement a custom mask via the `CustomMask` event
- Save mask literals into the bound value (or strip them)
- Use the mask as a display format too (so the value looks the same in display and edit modes)

## Editors That Support Masks

Most `TextEdit` descendants support masks. **Exceptions** (these do NOT support masked input):

- `ComboBoxEdit`
- `LookUpEdit`
- `AutoSuggestEdit`
- `MemoEdit`
- `PopupColorEdit`
- `PopupImageEdit`

If you need a masked combobox-style experience, use a `TextEdit` with `MaskType="RegEx"` + autocomplete instead.

## The Six Mask Types

Set `TextEdit.MaskType` (or `TextEditSettings.MaskType` for in-place editors), then `TextEdit.Mask` to the pattern. The two work together — pick a type first, then the pattern syntax follows.

| `MaskType` | Use for | Pattern syntax |
|---|---|---|
| `Numeric` | Integers, decimals, currency, percent | .NET numeric format strings (`c`, `n2`, `p1`, `##0.00`, etc.) |
| `DateTime` / `DateTimeAdvancingCaret` | Date and time values | .NET date format strings (`d`, `g`, `MM/dd/yyyy`, etc.) |
| `DateOnly` | `System.DateOnly` values | .NET date format strings |
| `TimeOnly` | `System.TimeOnly` values | .NET time format strings |
| `DateTimeOffset` / `DateTimeOffsetAdvancingCaret` | `System.DateTimeOffset` (with timezone offset); `DateEdit` support is v26.2+ | .NET date format + offset (`zzz`) |
| `TimeSpan` | `System.TimeSpan` (duration) | .NET timespan format strings |
| `Simple` | Fixed-format short strings (phone, ZIP, license) | Metacharacters (`0`, `9`, `L`, `A`, `#`, etc.) + literals |
| `Regular` / `RegEx` | Free-form patterns | POSIX-style Extended Regular Expressions |
| `Custom` | Anything else | `CustomMask` event handler |

### Numeric Mask

The mask is a .NET numeric format string. Predefined single-character masks: `c` (currency), `n` (number with thousand separators), `p` (percent), `d` (decimal integer), `f` (fixed-point), `e` (scientific), with an optional precision digit count.

```xaml
<!-- Currency, two decimals, culture-aware ($1,234.56 in en-US) -->
<dxe:TextEdit EditValue="{Binding Price}"
              MaskType="Numeric" Mask="c2"
              MaskUseAsDisplayFormat="True"/>

<!-- Integer percent (5%, 25%) -->
<dxe:TextEdit EditValue="{Binding Discount}"
              MaskType="Numeric" Mask="p0"/>

<!-- Custom: thousands grouped, two decimals -->
<dxe:TextEdit EditValue="{Binding Amount}"
              MaskType="Numeric" Mask="#,##0.00"/>
```

Bind a numeric type (`decimal`, `double`, `int`) for the mask to apply correctly. Set `NumericMaskOptions.AlwaysShowDecimalSeparator="False"` to hide a trailing `.00` when the value is integral.

### Date-Time Mask

Predefined: `d` (short date), `D` (long date), `t` (short time), `T` (long time), `g` (general short), `G` (general long), `M` (month/day), `Y` (year/month). Custom: full .NET date/time format strings.

```xaml
<!-- Short date for the current culture -->
<dxe:TextEdit EditValue="{Binding Birthday}"
              MaskType="DateTime" Mask="d"/>

<!-- Year-month-day with auto-advance after each section -->
<dxe:TextEdit EditValue="{Binding ReleaseDate}"
              MaskType="DateTimeAdvancingCaret" Mask="yyyy-MM-dd"/>
```

`DateEdit` defaults to `MaskType.DateTime` internally — you can switch it to `DateTimeAdvancingCaret` to auto-advance the caret across sections. In v26.2+, `DateEdit` also accepts `DateTimeOffset` / `DateTimeOffsetAdvancingCaret` (see the next section).

End users can navigate sections with arrow keys and increment/decrement them with the mouse wheel or up/down arrows.

### DateTimeOffset Values and Time Zones

`MaskType="DateTimeOffset"` (manual caret navigation) or `MaskType="DateTimeOffsetAdvancingCaret"` (caret auto-advances) edits `System.DateTimeOffset` values. Use the same specifiers as date-time masks; `z` / `zz` / `zzz` show the UTC offset (`zzz` = `-05:00`).

- **`TextEdit`** — supports `DateTimeOffset` masks in v26.1 and earlier as well. Bind `EditValue` to a `DateTimeOffset` property. The default mask (when `Mask` is empty) already includes the offset.
- **`DateEdit` (v26.2+)** — set `MaskType="DateTimeOffset"` and bind the new `DateEdit.DateTimeOffset` property (two-way by default; `EditValue` holds the same `DateTimeOffset` value in this mode). The default `DateEdit` mask is `d` (short date, no offset) — add `zzz` to `Mask` and set `MaskUseAsDisplayFormat="True"` to show the offset. All `DateEdit` style settings (calendar, navigator, date-time picker, time picker) accept these mask types. On v26.1 and earlier, `DateEdit` works with `DateTime` only; use `TextEdit` for `DateTimeOffset` values.

**`TextEdit.TimeZone` (v26.2+)** — a `TimeZoneInfo` (default `null`) that `DateEdit` inherits. In XAML, set it to a system time zone ID (for example, `"Pacific Standard Time"`); in code, assign `TimeZoneInfo.FindSystemTimeZoneById(...)`. It takes effect only with the `DateTimeOffset` / `DateTimeOffsetAdvancingCaret` mask types:

- **`TimeZone` set** — the editor shows values converted to that zone and computes the UTC offset for user input from the zone (daylight-saving aware). The offset section is read-only. Displaying a value in the zone does not change the bound value.
- **`TimeZone` not set** — values are shown with their original offsets.

**`DateEdit.ActualDateTime` (v26.2+, read-only `DateTime`)** — returns the editor value converted to `TimeZone` (`Kind` = `Unspecified`); with no `TimeZone`, it returns the value's own clock time. Bind to it to show the converted time elsewhere.

`DateEdit.MinValue` / `MaxValue` / `DefaultDateTime` stay `DateTime?` in this mode. The `Kind` of each value decides how the editor reads it: `Utc` = a UTC instant, `Local` = local machine time, `Unspecified` = a clock time in `TimeZone` (local zone if `TimeZone` is `null`).

```xaml
<!-- v26.2+: DateEdit bound to DateTimeOffset, displayed in Pacific time -->
<dxe:DateEdit MaskType="DateTimeOffset"
              DateTimeOffset="{Binding DepartureTime}"
              TimeZone="Pacific Standard Time"/>

<!-- v26.2+: no TimeZone - show each value with its original offset -->
<dxe:DateEdit MaskType="DateTimeOffset"
              DateTimeOffset="{Binding DepartureTime}"
              Mask="M/d/yyyy h:mm tt zzz"
              MaskUseAsDisplayFormat="True"/>

<!-- v26.2+: show the converted clock time in another element -->
<dxe:DateEdit x:Name="arrivalEdit"
              MaskType="DateTimeOffset"
              DateTimeOffset="{Binding ArrivalTime}"
              TimeZone="Tokyo Standard Time"/>
<TextBlock Text="{Binding ActualDateTime, ElementName=arrivalEdit, StringFormat=f}"/>

<!-- TextEdit (all versions; TimeZone requires v26.2+) -->
<dxe:TextEdit EditValue="{Binding OrderDate}"
              MaskType="DateTimeOffset"
              TimeZone="Central European Standard Time"/>
```

```csharp
public class FlightViewModel : ViewModelBase {
    public DateTimeOffset DepartureTime {
        get => GetValue<DateTimeOffset>();
        set => SetValue(value);
    }
}
```

**In-place editors (v26.2+)**: in a `GridControl` / `TreeListControl` column, use `<dxe:DateEditSettings MaskType="DateTimeOffset" ... />` and set the time zone on the data control (`DataControlBase.TimeZone`, for example `<dxg:GridControl TimeZone="Central European Standard Time">`) — it applies to all `DateTimeOffset` columns and their in-place editors. `PropertyGridControl` has its own `TimeZone` property. The data control passes its `TimeZone` to the column's edit settings (`TextEditSettings.TimeZone` is hidden from IntelliSense), so set the zone on the control, not on `*EditSettings`.

> The *Mask Type: Date-Time Offset* help topic may still say that `DateEdit` does not support `DateTimeOffset` masks. That is true only for v26.1 and earlier.

### Simple Mask — Fixed-Format Strings

Metacharacters drive the mask; literal characters appear as-is:

| Char | Meaning |
|---|---|
| `0` | Required digit |
| `9` | Optional digit |
| `#` | Optional digit, plus, or minus sign |
| `L` | Required letter |
| `l` | Optional letter |
| `A` | Required alphanumeric |
| `a` | Optional alphanumeric |
| `C` | Required arbitrary character |
| `c` | Optional arbitrary character |

Special characters: `>` uppercase the rest, `<` lowercase the rest, `\` escapes a metacharacter, `/` `:` `$` use culture-aware substitutions.

```xaml
<!-- US phone number, all digits required -->
<dxe:TextEdit EditValue="{Binding Phone}"
              MaskType="Simple"
              Mask="(000)000-00-00"/>

<!-- Phone with optional area code -->
<dxe:TextEdit Mask="(999)000-00-00" MaskType="Simple"/>

<!-- License plate: "A" literal, two uppercase letters, dash, two digits -->
<dxe:TextEdit Mask="\A>LL-00" MaskType="Simple"/>

<!-- ZIP+4 -->
<dxe:TextEdit Mask="00000-9999" MaskType="Simple"/>
```

> Use `MaskSaveLiteral="True"` to keep parentheses, dashes, etc. in `EditValue`. With the default `False`, `EditValue` contains only the entered characters (e.g., `"5551234567"` not `"(555)123-45-67"`).

### RegEx Mask — Patterns with Autocomplete

Set `MaskType="RegEx"` and a regular expression as the mask. Supports:

- Variable-length input
- Multiple alternative forms
- Per-position character classes
- **Autocomplete** — the editor offers to complete partial input

```xaml
<!-- Email-ish pattern -->
<dxe:TextEdit MaskType="RegEx" Mask="\w+@\w+\.\w+"/>

<!-- Product code: 3 letters, dash, 4 digits -->
<dxe:TextEdit MaskType="RegEx" Mask="[A-Z]{3}-\d{4}"/>

<!-- One of three accepted forms -->
<dxe:TextEdit MaskType="RegEx" Mask="(yes|no|maybe)"/>

<!-- Month names with autocomplete -->
<dxe:TextEdit MaskType="RegEx" Mask="\R{MonthNames}"
              MaskAutoComplete="Strong"/>
```

#### Autocomplete Modes

| Mode | Behavior |
|---|---|
| `None` | No autocomplete |
| `Strong` | Each keystroke fills only positions that have a single possible character. E.g., typing `M` in a month-name mask fills `Ma` (both March and May start with `Ma`); typing `r` then completes `March`. |
| `Optimistic` | First keystroke fills *all* remaining placeholders with default values (`0` for digits, `a` for letters). E.g., typing `1` in `\d{3}-\d{2}-\d{2}` fills as `100-00-00`. |
| `Default` | Same as `Strong`. |

#### Placeholders

The default placeholder character `_` is configurable via `MaskPlaceHolder`. Hide placeholders with `MaskShowPlaceHolders="False"` (RegEx mode only).

### Custom Mask — `CustomMask` Event

For masks no built-in type can express:

```xaml
<dxe:TextEdit MaskType="Custom" CustomMask="OnCustomMask"/>
```

```csharp
private void OnCustomMask(object sender, CustomMaskEventArgs e) {
    // Inspect e.Action, e.Position, etc. and decide whether to accept / reject / transform input.
}
```

Use this only when the standard mask types genuinely don't fit — most "custom" needs are actually expressible as a `RegEx` mask.

## Picking the Right Mask Type

| Scenario | Mask type | Why |
|---|---|---|
| Currency input | `Numeric` `c2` | Culture-aware, decimal-aware, single character mask |
| Percent (0–100%) | `Numeric` `p0` or `p2` | Auto-divides display by 100 |
| Integer with thousand separators | `Numeric` `n0` | Thousand separators per current culture |
| Fixed-length date in current culture | `DateTime` `d` | Predefined, culture-aware |
| Custom date layout (yyyy-MM-dd) | `DateTime` `yyyy-MM-dd` | .NET format string |
| Date/time with UTC offset, shown in the user's time zone | `DateTimeOffset` + `TimeZone` (v26.2+) | Converts for display; the zone supplies the offset for new input |
| Phone with literal parens/dashes | `Simple` | Metacharacters + literals |
| ZIP / SSN / license plate / SKU | `Simple` | Metacharacters keep it simple |
| Email / variable-length identifier | `RegEx` | Free-form pattern + autocomplete |
| Multiple alternative inputs (yes/no/maybe) | `RegEx` | Regex alternation |
| Genuinely dynamic mask (e.g., changes by row) | `Custom` | `CustomMask` event |

## Cross-Cutting Properties

| Property | Effect |
|---|---|
| `MaskUseAsDisplayFormat` | Use the mask for display, not only edit. Default `false` — display uses `DisplayFormatString` instead. |
| `MaskSaveLiteral` | Include literal characters in `EditValue` (Simple / Regular only). |
| `MaskShowPlaceHolders` | Show `_` placeholders for unfilled positions (RegEx only). |
| `MaskPlaceHolder` | Override the placeholder character (default `_`). |
| `MaskAutoComplete` | RegEx autocomplete mode (`None` / `Strong` / `Optimistic` / `Default`). |
| `MaskBeepOnError` | Play a beep when the user types a rejected character. |
| `MaskCulture` | Override the culture used by `Numeric` / `DateTime` masks. |
| `MaskIgnoreBlank` | When `true`, the editor can lose focus while empty. (Simple / Regular / RegEx only.) |

## Validation and Mask Interaction

- **`InvalidValueBehavior`** governs what happens when the value is partial or invalid:
  - `WaitForValidValue` (default) — focus stays in the editor until the value matches the mask
  - `AllowLeaveEditor` — focus can leave with a partial value
- **`EditValue` only updates after validation succeeds**. While the user types an invalid value, `EditValue` keeps the previous valid value.
- **Hook `Validate` event** for cross-field or domain-specific checks on top of the mask.

```xaml
<dxe:TextEdit EditValue="{Binding Phone}"
              MaskType="Simple"
              Mask="(000)000-00-00"
              InvalidValueBehavior="AllowLeaveEditor"/>
```

## IME Note

IME (Input Method Editors for CJK languages) is **disabled** in all masked editors. If you need IME, omit the mask.

## Null Input in Masked Editors

Set `AllowNullInput="True"` to let users clear the value:

- Press `Ctrl-D` or `Ctrl-0` to clear
- Or select all and press `Delete`

Without `AllowNullInput`, masked editors enforce that the field is always filled.

## Design-Time Mask Editor

Visual Studio includes a **Mask Editor** wizard at design time: select the editor, open its **Quick Actions** menu (the light-bulb icon), and click the ellipsis button next to the **Mask** property. It scaffolds masks for common patterns (phone, currency, regex variants).

## Common Issues

- **Mask is ignored** — set `Mask` but forgot `MaskType`. Both are required.
- **Value comes back as string from a `Numeric` mask** — bound to `Text` instead of `EditValue`, or `EditValue` is bound to a `string` property. Bind a numeric type.
- **`EditValue` includes parentheses/dashes** — `MaskSaveLiteral="True"`. Set to `False` (default) to strip literals.
- **End user can't tab out of an empty masked field** — `MaskIgnoreBlank` is `false` and `InvalidValueBehavior` is `WaitForValidValue`. Set one or both to allow leaving.
- **Mask `c` shows wrong currency symbol** — depends on current culture. Override with `MaskCulture` or system regional settings.
- **RegEx autocomplete doesn't trigger** — `MaskAutoComplete` defaults to `None` for explicit safety. Set to `Strong` or `Optimistic`.
- **Combobox doesn't accept masked input** — `ComboBoxEdit`, `LookUpEdit`, etc. don't support masks. Use a `TextEdit` with `RegEx` mode if you need a typed selector.
- **`TimeZone` has no effect** — `MaskType` is not `DateTimeOffset` / `DateTimeOffsetAdvancingCaret`. `TimeZone` applies only to those mask types (v26.2+).
- **`DateEdit` shows a `DateTimeOffset` value without its offset** — the default `DateEdit` mask is `d`. Add `zzz` to `Mask` and set `MaskUseAsDisplayFormat="True"` (v26.2+).
- **XAML parse error on `TimeZone="..."`** — the string must be a valid system time zone ID (for example, `"Pacific Standard Time"`). An unknown ID throws; it does not fall back to the local zone.

## Source Material

- masked-input: https://docs.devexpress.com/content/WPF/6945?md=true
- mask-type-numeric: https://docs.devexpress.com/content/WPF/6950?md=true
- mask-type-date-time: https://docs.devexpress.com/content/WPF/6947?md=true
- mask-type-simple: https://docs.devexpress.com/content/WPF/6951?md=true
- mask-type-extended-regular-expressions: https://docs.devexpress.com/content/WPF/6949?md=true
- mask-type-custom: https://docs.devexpress.com/content/WPF/404108?md=true
- mask-type-date-only: https://docs.devexpress.com/content/WPF/404171?md=true
- mask-type-time-only: https://docs.devexpress.com/content/WPF/404172?md=true
- mask-type-date-time-offset: https://docs.devexpress.com/content/WPF/404169?md=true
- dateedit-datetimeoffset (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Editors.DateEdit.DateTimeOffset
- dateedit-actualdatetime (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Editors.DateEdit.ActualDateTime
- textedit-timezone (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Editors.TextEdit.TimeZone
- mask-type-timespan: https://docs.devexpress.com/content/WPF/400699?md=true
