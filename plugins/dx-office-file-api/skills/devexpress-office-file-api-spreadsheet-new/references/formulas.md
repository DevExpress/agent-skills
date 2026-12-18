# Formulas, Calculation, and Defined Names

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Put a formula into a cell and read its result
- Recalculate a workbook after you change values, or before you save or export it
- Recalculate a loaded file whose cached results may be wrong
- Calculate circular references (iterative calculation)
- Create array formulas (fixed range) or dynamic array formulas that spill (`UNIQUE`, `SORT`, `FILTER`)
- Create, scope, rename, or remove defined names (named ranges and named constants)
- Accept or show formulas in a user's language (`;` separators, `1,5` decimals)
- Read or write formulas in R1C1 style
- Check whether an Excel function is supported

## Concept

`Cell.Formula` stores a formula string in the invariant culture and A1 style (`=SUM(A1:A2,1.5)`). The API never calculates on its own: a new formula, or a formula whose inputs changed, has an outdated result, and `Cell.Value` returns `CellValue.Empty` until you call `Workbook.Calculate()` (or `CalculateFull()`). Calculation settings live in `Workbook.CalculationOptions`. Array formulas belong to a range (`CellRange.ArrayFormula`, `Worksheet.ArrayFormulas`); dynamic array formulas belong to an anchor cell (`Cell.DynamicArrayFormula`, `Worksheet.DynamicArrayFormulas`). Defined names live in `Workbook.DefinedNames` (workbook scope) and `Worksheet.DefinedNames` (worksheet scope); `DefinedName` is an immutable struct.

## Assign Formulas and Read Results

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = 120;
worksheet.Cells["A2"].Value = 80;
worksheet.Cells["A3"].Formula = "sum(a1:a2)*0.9";            // "=" is added, names are upper-cased
worksheet.Cells["A4"].Formula = "=IF(A3>150,\"High\",\"Low\")";
worksheet.Cells["A5"].Formula = "=DATE(2026,12,31)-15";

Console.WriteLine(worksheet.Cells["A3"].Formula);              // =SUM(A1:A2)*0.9
Console.WriteLine(worksheet.Cells["A3"].Value.IsEmpty);        // True: not calculated yet

workbook.Calculate();

Console.WriteLine(worksheet.Cells["A3"].Value.NumericValue);   // 180
Console.WriteLine(worksheet.Cells["A4"].Value.TextValue);      // High
Console.WriteLine(worksheet.Cells["A5"].GetDateValue().ToString("yyyy-MM-dd")); // 2026-12-16

// Changing an input makes dependent results outdated again
worksheet.Cells["A1"].Value = 200;
Console.WriteLine(worksheet.Cells["A3"].Value.IsEmpty);        // True
workbook.Calculate();
Console.WriteLine(worksheet.Cells["A3"].Value);                // 252

// Syntax errors throw; the cell keeps its previous formula
try {
    worksheet.Cells["A3"].Formula = "=SUM(A1:A2";
}
catch (ArgumentException ex) {
    Console.WriteLine(ex.Message);
}

// Unknown functions and names do not throw: they evaluate to #NAME?
worksheet.Cells["B1"].Formula = "=NoSuchName+1";
workbook.Calculate();
CellValue result = worksheet.Cells["B1"].Value;
if (result.Type == CellValueType.Error)
    Console.WriteLine(result.ErrorValue);                       // Name
```

| Behavior | Result |
|---|---|
| Read `Value` of an uncalculated formula | `CellValue.Empty` (no exception) |
| `GetDateValue()` on an uncalculated formula | `InvalidOperationException` |
| `Workbook.GetCellDisplayText(cell)` on an uncalculated formula | empty string |
| Assign `Value` to a formula cell | formula is removed |
| Assign `Formula = null` (or `""`) | formula and value are cleared |
| `Formula` of a cell with a plain value | `null` |
| Formula with a syntax error or wrong separators | `ArgumentException`, cell unchanged |
| Error results (`=1/0`) | `Value.Type == CellValueType.Error`, `Value.ErrorValue` is a `SpreadsheetError` (`DivisionByZero`, `NotAvailable`, `Reference`, `Value`, `Name`, `Null`, `Number`), `Value.ToString()` is `#DIV/0!` |

`CellRange.Formula` assigns one formula to every cell and shifts relative references (`worksheet["D1:D3"].Formula = "=A1*2"` puts `=A2*2` into D2). Reading `CellRange.Formula` returns `null` when the cells hold different formulas.

Operators: arithmetic `+ - * / % ^`, comparison `= <> > < >= <=`, text `&`, reference `:` (range), `,` (union), space (intersection). Wrap a union in parentheses when it is one function argument: `=SUM((B1:B2,C1))`. References to other sheets: `Sheet2!C3`, `'Q1 Costs'!C5`. See [Cells and Ranges](cells-and-ranges.md) for reference syntax.

## Calculate, Recalculate, and Calculate on Load/Save/Export

| Member | What it does | Default |
|---|---|---|
| `Workbook.Calculate()` | Calculates outdated formulas and volatile functions (`RAND`, `NOW`) on all sheets. Cached results from a loaded file are treated as current. | - |
| `Workbook.Calculate(Worksheet sheet)` | Same, only on one worksheet | - |
| `Workbook.Calculate(CellRange range)` | Same, only in a range | - |
| `Workbook.CalculateFull()` | Recalculates every formula, including cached results from a loaded file | - |
| `LoadOptions.CalculateOnLoad` | Calculates formulas without cached values (and all formulas of a file marked "not calculated") during load. Cached values are kept. | `false` |
| `SaveOptions.CalculateBeforeSave` | Calculates outdated formulas before saving | `false` |
| `PdfExportOptions.CalculateBeforeExport` (`DevExpress.Docs.Spreadsheet.Export`) | Calculates outdated formulas before PDF export | `true` |

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

// A file produced by another tool may contain stale cached results.
// Calculate() would trust them; CalculateFull() recomputes everything.
using (FileStream seed = File.Create("input.xlsx")) {
    using Workbook source = new Workbook();
    source.Worksheets[0].Cells["A1"].Value = 10;
    source.Worksheets[0].Cells["A2"].Formula = "=A1*2";
    source.Save(seed, DocumentFormat.Xlsx);   // saved without calculation
}

LoadOptions loadOptions = new LoadOptions() { CalculateOnLoad = true };
using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input, loadOptions);
Worksheet worksheet = workbook.Worksheets[0];
Console.WriteLine(worksheet.Cells["A2"].Value);   // 20 (calculated on load)

workbook.CalculateFull();

worksheet.Cells["A1"].Value = 50;
SaveOptions saveOptions = new SaveOptions() {
    DocumentFormat = DocumentFormat.Xlsx,
    CalculateBeforeSave = true        // otherwise the file stores no result for A2
};
using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, saveOptions);
```

If you save with outdated results and `CalculateBeforeSave = false`, XLSX/XLSM/XLTX/XLTM/XLSB files are marked "not calculated": Excel recalculates them on open, but this API reloads them with empty formula results (until `Calculate()` or `CalculateOnLoad = true`). Other formats cannot store this flag. Call `workbook.Calculate()` yourself before `Save` if you are not sure.

## Calculation Options and Circular References

`Workbook.CalculationOptions` (`CalculationOptions` object, also settable with a new instance):

| Property | Used by this API | Meaning |
|---|---|---|
| `Iterative` | yes | Calculate circular references iteratively (default `false`) |
| `MaxIterationCount` | yes | Iteration limit (default `100`) |
| `MaxChange` | yes | Stop when results change less than this (default `0.001`) |
| `PrecisionAsDisplayed` | yes | Use displayed (formatted) precision |
| `Use1904DateSystem` | yes | 1904 date system (serial numbers change; `GetDateValue` still returns the right date) |
| `Mode` (`CalculationMode.Automatic`, `AutomaticExceptTables`, `Manual`) | no | Saved to the file for Excel only. The API always calculates on demand. |
| `RecalculateBeforeSaving`, `FullCalculationOnLoad`, `UpdateLinksMode` | no | Saved to the file for Excel only |

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

CalculationOptions options = workbook.CalculationOptions;
options.Iterative = true;
options.MaxIterationCount = 100;
options.MaxChange = 0.001;

// Fee is 10% of the total, and the total includes the fee.
worksheet.Cells["A1"].Value = 1000;
worksheet.Cells["B1"].Formula = "=C1*0.1";
worksheet.Cells["C1"].Formula = "=A1+B1";

workbook.Calculate();
workbook.Calculate();   // the first pass over a new cycle returns the first-iteration value (1000)
Console.WriteLine(worksheet.Cells["C1"].Value);   // ~1111.111
```

Without `Iterative = true`, formulas in a cycle stay uncalculated (`Value` is `Empty`); no exception or `#NUM!` is produced.

## Array Formulas (Fixed Range)

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
double[] quantity = { 5, 2, 10 };
double[] price = { 12.5, 40, 3.2 };
for (int i = 0; i < quantity.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = quantity[i];
    worksheet.Cells[i + 1, 1].Value = price[i];
}

worksheet["C2:C4"].ArrayFormula = "=A2:A4*B2:B4";          // multi-cell array formula
worksheet["C5"].ArrayFormula = "=SUM(A2:A4*B2:B4)";        // single-cell array formula
worksheet.ArrayFormulas.Add(new ArrayFormula(worksheet["D2:D4"], "=C2:C4*0.2"));

workbook.Calculate();
Console.WriteLine(worksheet.Cells["C3"].Value);            // 80
Console.WriteLine(worksheet.Cells["C5"].Value);            // 174.5

// Find the array that contains C3 and replace it as a whole
CellRange arrayRange = worksheet.Cells["C3"].GetArrayFormulaRange();   // C2:C4, or null
arrayRange.ArrayFormula = "=A2:A4*B2:B4*1.1";

foreach (ArrayFormula item in worksheet.ArrayFormulas)
    Console.WriteLine($"{item.Range}: {item.Formula}");

worksheet.ArrayFormulas.Remove(worksheet["D2:D4"]);        // or: range.ArrayFormula = null; ArrayFormulas.Clear()

workbook.Calculate();
using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

- Writing `Value` or `Formula` to one cell of a multi-cell array throws `InvalidOperationException`. Replace the whole range (or a larger range that contains it). Formatting single cells is allowed.
- Removing with a range that only partly covers an array throws `InvalidOperationException`.
- `CellRange.Formula` never creates an array formula. `Cell.Formula` of any cell in the array returns the array formula text.
- A range larger than the result repeats single-row/column results; other extra cells get `#N/A`.
- Table columns have `TableColumn.ArrayFormula` and `TableColumn.TotalRowArrayFormula` ([Tables, Filter, Sort](tables-filter-sort.md)).

## Dynamic Array Formulas (Spill)

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
string[] products = { "Chai", "Tofu", "Konbu", "Ikura", "Chang", "Pavlova" };
string[] categories = { "Beverages", "Produce", "Seafood", "Seafood", "Beverages", "Confections" };
double[] prices = { 18, 23.25, 6, 31, 19, 17.45 };
for (int i = 0; i < products.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = products[i];
    worksheet.Cells[i + 1, 1].Value = categories[i];
    worksheet.Cells[i + 1, 2].Value = prices[i];
}

worksheet.Cells["E2"].DynamicArrayFormula = "=UNIQUE(B2:B7)";
worksheet.Cells["G2"].DynamicArrayFormula = "=SORT(FILTER(A2:C7,C2:C7>18),3,-1)";
worksheet.DynamicArrayFormulas.Add(new DynamicArrayFormula(worksheet["A10"], "=TRANSPOSE(A2:A7)"));

workbook.Calculate();   // required: the spill range is determined by calculation

Console.WriteLine(worksheet.Cells["E2"].GetDynamicArrayFormulaRange()); // E2:E5
Console.WriteLine(worksheet.Cells["G2"].GetDynamicArrayFormulaRange()); // G2:I4

DynamicArrayFormula unique = worksheet.DynamicArrayFormulas.GetDynamicArrayFormula(2, 4); // cell E3
foreach (Cell cell in unique.Range)
    Console.WriteLine(cell.Value);   // Beverages, Produce, Seafood, Confections

// Spilled cells: Formula is null, DynamicArrayFormula returns the anchor's formula
Console.WriteLine(worksheet.Cells["E3"].Formula == null);   // True

worksheet.Cells["A10"].DynamicArrayFormula = null;           // removes the formula and spilled values
```

- Before the first `Calculate()`, the range is only the anchor cell and `Value` is `Empty`. After source data changes, call `Calculate()` again to resize the spill range.
- A blocked spill (non-empty, merged, or table cells in the way, or an anchor inside another spill) returns `#VALUE!` (there is no `#SPILL!` error value) and the range is just the anchor. Clear the blocker and recalculate.
- `Cell.Formula = "=UNIQUE(...)"` does not spill: the cell gets only the first value.
- Removing: `DynamicArrayFormula = null` (anchor or spilled cell), `DynamicArrayFormulas.Remove(range)`, `Remove(formula)`, `RemoveAt(index)`, `Clear()`.

## Defined Names

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet sheet1 = workbook.Worksheets[0];
Worksheet other = new Worksheet("Other");
workbook.Worksheets.Add(other);
sheet1.Cells["B2"].Value = 0.2;
sheet1.Cells["C2"].Value = 100;

// Workbook scope: usable on every sheet
workbook.DefinedNames.Add("TaxRate", "=Sheet1!$B$2");                 // reference as text
workbook.DefinedNames.Add("Sales", sheet1["B2:D10"]);                 // reference as range
workbook.DefinedNames.Add(new DefinedName("Half", "=0.5", "Named constant", visible: true));
workbook.DefinedNames.Add("Multi", sheet1["B2:B5"].Union(sheet1["D2:D5"]));

// Worksheet scope: wins over a workbook name with the same name on that sheet
workbook.DefinedNames.Add("Limit", "=1");
sheet1.DefinedNames.Add("Limit", "=100");

sheet1.Cells["D2"].Formula = "=C2*TaxRate";
sheet1.Cells["E2"].Formula = "=Limit+5";            // 105 (Sheet1!Limit)
other.Cells["A1"].Formula = "=Limit+5";             // 6 (workbook Limit)
other.Cells["A2"].Formula = "=Sheet1!Limit+5";      // 105 (qualified sheet name)
workbook.Calculate();

// DefinedName is immutable: build a copy with With... and assign it back
DefinedName taxRate = workbook.DefinedNames["TaxRate"];
workbook.DefinedNames["TaxRate"] = taxRate.WithRefersTo("=0.3").WithComment("Flat rate");
workbook.Calculate();
Console.WriteLine(sheet1.Cells["D2"].Value);        // 30

workbook.DefinedNames.Rename("TaxRate", "VAT");     // formulas are updated: =C2*VAT
CellRange sales = workbook.DefinedNames.GetRange("Sales");          // B2:D10
if (workbook.DefinedNames.TryGet("Half", out DefinedName half))
    Console.WriteLine($"{half.Name} {half.RefersTo} {half.Comment} {half.Visible}");
if (sheet1.DefinedNames.TryFind(sheet1["B2:D10"], out DefinedName found) ||
    workbook.DefinedNames.TryFind(sheet1["B2:D10"], out found))
    Console.WriteLine(found.Name);                  // Sales

foreach (DefinedName name in workbook.DefinedNames)
    Console.WriteLine($"{name.Name} = {name.RefersTo}");

workbook.DefinedNames.Remove("Multi");              // false if missing; also RemoveAt(i), Clear()
```

- `Add` returns the stored `DefinedName`. `RefersTo` always comes back with `=`. A name added from a `CellRange` gets a sheet-qualified absolute reference (`=Sheet1!$B$2:$D$10`); a string keeps its references as written (`"Sheet1!B2"` stays relative). Write the sheet name yourself: an unqualified reference is bound to the active sheet, even for a worksheet-scoped name.
- The string indexer and `GetRange` throw `KeyNotFoundException` for a missing name; use `TryGet`/`Contains`. `GetRange` returns `null` when the name is a constant or formula. Each collection sees only its own scope: `workbook.DefinedNames` does not find worksheet-scoped names.
- Duplicate names in one collection (case-insensitive) throw `InvalidOperationException`. Names that look like references (`A1`, `R1C1`, `R`, `C`, leading digit) throw `ArgumentException`. Max 255 characters; start with a letter, `_`, or `\`.
- Removing a name used in formulas leaves the formulas as they are; they evaluate to `#NAME?`.
- `Workbook.GetRange("Sales")` resolves names. `Worksheet.GetRange("Sales")` and `worksheet["Sales"]` resolve a name only on the sheet it refers to; on another sheet they throw `ArgumentException` (and `TryGetRange` returns `false`).

## Locale-Specific Formulas

`Cell.Formula`, `CellRange.Formula`, `CellRange.ArrayFormula`, and `Cell.DynamicArrayFormula` always use the invariant culture (`,` argument separator, `.` decimal separator), whatever `CultureInfo.CurrentCulture` is. For localized text, set `Workbook.Culture` and use the `Workbook` methods below.

```csharp
using System;
using System.Globalization;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = 2.5;
worksheet.Cells["A2"].Value = 4;

workbook.Culture = new CultureInfo("de-DE");   // default: invariant culture; not saved to the file

workbook.SetCellFormulaLocal(worksheet.Cells["B1"], "=SUM(A1:A2;1,5)");
workbook.SetRangeArrayFormulaLocal(worksheet["C1:C2"], "=A1:A2*0,5");
workbook.SetCellDynamicArrayFormulaLocal(worksheet.Cells["D1"], "=SORT(A1:A2;1;-1)");
workbook.SetRangeFormulaLocal(worksheet["E1:E2"], "=$A$1*1,5");
workbook.Calculate();

Console.WriteLine(worksheet.Cells["B1"].Formula);                          // =SUM(A1:A2,1.5)
Console.WriteLine(workbook.GetCellFormulaLocal(worksheet.Cells["B1"]));    // =SUM(A1:A2;1,5)
Console.WriteLine(workbook.GetRangeArrayFormulaLocal(worksheet["C1:C2"])); // =A1:A2*0,5
Console.WriteLine(workbook.GetCellDynamicArrayFormulaLocal(worksheet.Cells["D1"]));
Console.WriteLine(workbook.GetRangeFormulaLocal(worksheet["E1:E2"]));      // =$A$1*1,5
Console.WriteLine(worksheet.Cells["B1"].Value);                            // 8
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["C1"]));     // 1,25
```

- `Formula` with localized separators (`=SUM(A1;A2)`) throws `ArgumentException`, and `Set...FormulaLocal` with invariant separators throws too.
- Only separators are localized by default. Function names, error names, and `TRUE`/`FALSE` are translated only if DevExpress localization satellite assemblies for that culture are deployed. Without them, a localized function name (`SUMME`) is stored as an unknown function and evaluates to `#NAME?`.
- `Workbook.Culture` cannot be set to `null` (`ArgumentNullException`); assign `CultureInfo.InvariantCulture` to reset. It also controls `GetCellDisplayText`.
- `GetRangeFormulaLocal` returns an empty string when the cells have different formulas.

## R1C1 Reference Style

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = 10;
worksheet.Cells["A2"].Value = 20;
worksheet.Cells["B1"].Formula = "=A1*2+$A$2";
workbook.DefinedNames.Add("Base", worksheet["A2"]);

workbook.UseR1C1ReferenceStyle = true;               // saved to the file; Excel shows R1C1 too
Console.WriteLine(worksheet.Cells["B1"].Formula);      // =RC[-1]*2+R2C1
Console.WriteLine(workbook.DefinedNames["Base"].RefersTo); // =Sheet1!R2C1
worksheet.Cells["B2"].Formula = "=RC[-1]*2";          // A1-style text now throws ArgumentException
workbook.Calculate();
Console.WriteLine(worksheet.Cells["B2"].Value);        // 40

workbook.UseR1C1ReferenceStyle = false;
Console.WriteLine(worksheet.Cells["B2"].Formula);      // =A2*2

// API addresses stay A1 in both modes; convert explicitly when needed
Console.WriteLine(worksheet["A1"].ToR1C1String(worksheet.Cells["B2"], false)); // R[-1]C[-1]
CellRange byR1C1 = worksheet.GetRange("R2C1", ReferenceStyle.R1C1);            // A2

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

The flag only changes how formula text is read and written (`Cell.Formula`, `CellRange.Formula`, `DefinedName.RefersTo`, the `...FormulaLocal` methods); stored formulas are not modified. `worksheet.Cells["A1"]`, `worksheet["A1:B2"]`, and other API addresses always use A1.

## Supported Functions

The engine supports Excel functions in these categories: math and trigonometry (incl. `SUMIFS`, `SUMPRODUCT`, `AGGREGATE`, `SUBTOTAL`), statistical (incl. `COUNTIFS`, `MAXIFS`, `MINIFS`, the `.DIST`/`.INV` families), date and time (`DATE`, `EDATE`, `NETWORKDAYS.INTL`, `WORKDAY.INTL`, `TODAY`, `NOW`), text (`TEXTJOIN`, `CONCAT`, `TEXT`, `NUMBERVALUE`), financial, logical (`IFS`, `SWITCH`, `XOR`, `IFERROR`, `IFNA`), lookup and reference (`XLOOKUP`, `XMATCH`, `INDEX`, `MATCH`, `INDIRECT`, `OFFSET`, `FILTER`, `SORT`, `SORTBY`, `UNIQUE`, `TRANSPOSE`, `SINGLE`, `HYPERLINK`), engineering, information, database (`DSUM`, `DGET`, ...), compatibility (`STDEV`, `RANK`, `PERCENTILE`, ...), web (`ENCODEURL` only), and `RTD` (real-time data from a COM automation server; returns `#N/A` when no server responds).

Not supported (tested: they evaluate to `#NAME?`, so check results instead of expecting an exception): `LET`, `SEQUENCE`, `RANDARRAY`, `TEXTSPLIT`, `VSTACK`, `TAKE`, `CHOOSECOLS`, `ISOMITTED`, `HSTACK`, `TOCOL`, `DROP`, `EXPAND`, `WRAPROWS`, `TEXTBEFORE`, `TEXTAFTER`, `REGEXTEST`, `REDUCE`, `MAP`, `GROUPBY`, `PERCENTOF`, `TRIMRANGE`, `ARRAYTOTEXT`, `VALUETOTEXT`, `WEBSERVICE`, `FILTERXML`, `CUBE*` functions, `STOCKHISTORY`, `IMAGE`. `LAMBDA(...)(...)` calls, `MAKEARRAY`/`BYROW` with `LAMBDA`, and the `@` implicit-intersection operator are rejected by the parser (`ArgumentException`); use `SINGLE(...)` instead of `@`.

Do not guess about other functions. Look up the exact list with the DevExpress documentation MCP server (`devexpress_docs_search`, "Spreadsheet Document API functions") if it is available, or https://docs.devexpress.com.

## Not in This API (Legacy Members)

| Legacy `DevExpress.Spreadsheet` member | New API |
|---|---|
| `Cell.FormulaInvariant` | `Cell.Formula` is already invariant |
| `Cell.Formula` parsed with `workbook.Options.Culture` | `workbook.GetCellFormulaLocal(cell)` / `SetCellFormulaLocal(cell, text)` and the range/array/dynamic variants |
| `Cell.HasFormula`, `Cell.HasArrayFormula` | `cell.Formula != null`, `cell.GetArrayFormulaRange() != null` |
| `Worksheet.Calculate()`, `CellRange.Calculate()`, `workbook.CalculateFullRebuild()` | `workbook.Calculate(sheet)`, `workbook.Calculate(range)`, `workbook.CalculateFull()` |
| `workbook.Options.CalculationMode`, `workbook.Options.Culture` | `workbook.CalculationOptions` (Mode is not used by the API), `workbook.Culture` |
| `workbook.FormulaEngine.Evaluate(...)`, `CustomFunctions`, `ICustomFunction` | none: write the formula into a cell and calculate; custom functions are not supported |
| `CellRange.ArrayFormulaInvariant`, `Worksheet.ArrayFormulas.Add(range, formula)` | `CellRange.ArrayFormula`, `ArrayFormulas.Add(new ArrayFormula(range, formula))` |
| `DefinedName.Range`, `definedName.RefersTo = ...` (mutable) | `DefinedNames.GetRange(name)`, `DefinedNames[name] = dn.WithRefersTo(...)` |
| `BeginUpdate()`/`EndUpdate()` | none: there is no automatic recalculation to suspend |

## Gotchas

- **Nothing calculates automatically.** After any change, `Value` of dependent formulas is `Empty` until `Calculate()`. Assigning a `DynamicArrayFormula` does not calculate either.
- **Partial calculation can leave wrong results.** `Calculate(sheet)` and `Calculate(range)` skip formulas outside the target and use their stale or empty results (an empty input counts as `0`). A later `Calculate()` does not fix formulas that were already calculated this way; call `CalculateFull()`. Prefer plain `Calculate()`.
- **Loaded files keep cached results.** `Calculate()` and `CalculateOnLoad` trust cached values in a file. Use `CalculateFull()` for files written by tools that do not recalculate.
- **Save does not calculate by default.** `SaveOptions.CalculateBeforeSave` is `false`; PDF export calculates by default (`CalculateBeforeExport = true`).
- **Circular references** need `CalculationOptions.Iterative = true`. In tests, the first `Calculate()` after a cycle is created returned the first-iteration value; a second call converged. `Calculate(sheet)` performed one iteration per call.
- **Culture**: `CultureInfo.CurrentCulture` does not affect `Cell.Formula`. Always write `,` and `.` there.
- **Dates** are serial numbers: a date formula without a date number format shows `46372` in `GetCellDisplayText`. Use `GetDateValue()` or apply a number format ([Formatting and Styles](formatting-and-styles.md)).
- **Structural changes** (insert/delete rows, columns, cells) adjust references, move array and spill ranges, and delete formulas whose whole range is deleted, but do not recalculate. Inserting or deleting rows or columns through part of a multi-cell array formula throws `InvalidOperationException` ("You cannot change part of an array formula").
