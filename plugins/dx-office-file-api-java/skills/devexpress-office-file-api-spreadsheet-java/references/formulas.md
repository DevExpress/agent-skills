# Formulas and Calculation

## When you need to:
- Put a formula into a cell or a range and read its result or error value
- Recalculate after changing values, before saving or exporting, or for a loaded file with stale results
- Calculate circular references (iterative calculation) or change other calculation settings
- Create array formulas (fixed range) or dynamic array formulas that spill (`UNIQUE`, `SORT`, `FILTER`)
- Accept or show formulas in a user's language (`;` separators, `1,5` decimals) or in R1C1 style
- Check whether an Excel function is supported

## Concept

`Cell.setFormula(text)` stores a formula in the **invariant culture** and A1 style (`=SUM(A1:A2,1.5)`). **The API never calculates on its own**: a new formula, or a formula whose inputs changed, has an outdated result, and `Cell.getValue()` returns `CellValue.EMPTY` until you call `workbook.calculate()` (or `calculateFull()`). Save does not calculate by default; PDF export does. Calculation settings live in `workbook.getCalculationOptions()`. Array formulas belong to a range (`ICellRange.setArrayFormula`, `worksheet.getArrayFormulas()`); dynamic array formulas belong to an anchor cell (`Cell.setDynamicArrayFormula`, `worksheet.getDynamicArrayFormulas()`).

## Assign Formulas and Read Results

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class FormulasBasics {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "formulas.xlsx");
        Files.createDirectories(output.getParent());
        try (Workbook workbook = new Workbook()) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            ICellCollection cells = worksheet.getCells();
            cells.get("A1").setValue(CellValue.fromNumeric(120));
            cells.get("A2").setValue(CellValue.fromNumeric(80));
            cells.get("A3").setFormula("sum(a1:a2)*0.9");                 // "=" is added, names upper-cased
            cells.get("A4").setFormula("=IF(A3>150,\"High\",\"Low\")");
            cells.get("A5").setFormula("=1/0");

            System.out.println(cells.get("A3").getFormula());              // =SUM(A1:A2)*0.9
            System.out.println(cells.get("A3").getValue().getIsEmpty());   // true: not calculated yet

            workbook.calculate();

            System.out.println(cells.get("A3").getValue().getNumericValue());   // 180.0
            System.out.println(cells.get("A4").getValue().getTextValue());      // High
            CellValue result = cells.get("A5").getValue();
            if (result.getType() == CellValueType.ERROR)
                System.out.println(result + " " + result.getErrorValue());     // #DIV/0! DivisionByZero

            // Changing an input makes dependent results outdated again
            cells.get("A1").setValue(CellValue.fromNumeric(200));
            workbook.calculate();
            System.out.println(cells.get("A3").getValue());                // 252

            // Syntax errors throw; the cell keeps its previous content
            try {
                cells.get("A6").setFormula("=SUM(A1:A2");
            } catch (com.devexpress.system.ArgumentException e) {
                System.out.println(e.getMessage());   // Formula is incorrect. Formula: "=SUM(A1:A2", Culture: Invariant.
            }

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);   // results were calculated above
            }
        }
    }
}
```

| Situation | Result |
|---|---|
| `getValue()` of an uncalculated formula | `CellValue.EMPTY` (no exception); `workbook.getCellDisplayText(cell)` is `""` |
| `getDateValue()` of an uncalculated formula | `com.devexpress.system.InvalidOperationException` |
| Formula with a syntax error, wrong argument count (`=ROUND(1)`), localized separators (`=SUM(A1;A2)`), or `@` (`=@A1:A2`) | `ArgumentException` "Formula is incorrect...", cell unchanged |
| Unknown function or name (`=NOSUCHFUNC(1)`, `=NoSuchName+1`) | No exception; evaluates to `#NAME?` |
| Reference to a missing sheet (`=Sheet9!A1`) or another file (`='[other.xlsx]Sheet1'!A1`) | `#REF!` (linked files are never read) |
| Error result | `getValue().getType() == CellValueType.ERROR`; `getErrorValue()` is a `SpreadsheetError`: `DIVISION_BY_ZERO`, `NOT_AVAILABLE`, `REFERENCE`, `VALUE`, `NAME`, `NULL`, `NUMBER`; `toString()` gives `#DIV/0!` etc. |
| `setValue(...)` on a formula cell | The formula is removed |
| `setFormula(null)` or `setFormula("")` | Formula and value are cleared |
| `getFormula()` of a cell with a plain value | `null` |

## References and Range Formulas

| Reference | Example |
|---|---|
| Relative / absolute / mixed | `=A1*2`, `=$A$1*2`, `=$A1*2` |
| Range, union, intersection | `=SUM(A1:B3)`, `=SUM((B1:B2,C1))` (wrap a union in parentheses), `=B1:B5 A3:D3` |
| Other worksheet | `=Sheet2!A1`, `='Q1 Costs'!B2` (quote names with spaces) |
| 3D | `=SUM(Sheet2:Sheet5!B2)` |
| Defined name | `=TaxRate*A1` |
| Table (structured) | `=SUM(SalesTable[Sales])`, `=ROWS(SalesTable[#Data])`, `SalesTable[#Headers]`, `SalesTable[#Totals]` |

Operators: `+ - * / % ^`, `= <> > < >= <=`, `&` (text).

`ICellRange.setFormula(text)` writes the formula to the top-left cell and shifts relative references for the other cells. `ICellRange.getFormula()` returns `null` when the cells hold different formulas.

```java
for (int row = 0; row < 3; row++) {
    cells.get(row, 0).setValue(CellValue.fromNumeric(row + 1));
    cells.get(row, 1).setValue(CellValue.fromNumeric(10));
}
worksheet.get("C1:C3").setFormula("=A1*B1+$B$1");
System.out.println(cells.get("C3").getFormula());   // =A3*B3+$B$1

Worksheet data = new Worksheet("Data");
workbook.getWorksheets().add(data);
ICellCollection dataCells = data.getCells();
dataCells.get("A1").setValue(CellValue.fromText("Product"));
dataCells.get("B1").setValue(CellValue.fromText("Sales"));
dataCells.get("A2").setValue(CellValue.fromText("Chai"));
dataCells.get("B2").setValue(CellValue.fromNumeric(10));
dataCells.get("A3").setValue(CellValue.fromText("Tofu"));
dataCells.get("B3").setValue(CellValue.fromNumeric(15));
data.getTables().add(new Table(0, 0, 3, 2, "SalesTable"), true);

cells.get("E1").setFormula("=SUM(SalesTable[Sales])");
cells.get("E2").setFormula("=Data!B2*2");
workbook.calculate();
System.out.println(cells.get("C3").getValue());     // 40
System.out.println(cells.get("E1").getValue());     // 25
System.out.println(cells.get("E2").getValue());     // 20
```

Structural changes (inserting or deleting rows, columns, cells) adjust references but do not recalculate. Call `calculate()` afterwards.

## Calculate, Recalculate, and Calculate on Load, Save, and Export

| Member | What it does | Default |
|---|---|---|
| `workbook.calculate()` | Calculates outdated formulas and volatile functions (`RAND`, `NOW`, `TODAY`) on all sheets. Cached results from a loaded file count as current. | - |
| `workbook.calculate(Worksheet)`, `calculate(ICellRange)` | Same, only for one sheet or range | - |
| `workbook.calculateFull()` | Recalculates every formula, including cached results from a loaded file | - |
| `LoadOptions.setCalculateOnLoad(true)` | Calculates outdated formulas during load; cached values stay | `false` |
| `SaveOptions.setCalculateBeforeSave(true)` | Calculates outdated formulas before save | `false` |
| `PdfExportOptions.setCalculateBeforeExport(...)` (`.exports`) | Calculates outdated formulas before PDF export | `true` |

```java
// input.xlsx comes from elsewhere: its cached results may be stale. Loaded files are untrusted (see security.md).
Path output = Path.of("output", "recalculated.xlsx");
Files.createDirectories(output.getParent());
LoadOptions loadOptions = new LoadOptions();
loadOptions.setCalculateOnLoad(true);
try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
     Workbook book = new Workbook(input, loadOptions)) {
    Worksheet sales = book.getWorksheets().get("Sales");
    if (sales == null)
        throw new IllegalStateException("Worksheet 'Sales' not found");
    sales.getCells().get("G2").setFormula("=SUM(C2:C21)");
    book.calculateFull();                          // recompute everything, including cached values

    SaveOptions saveOptions = new SaveOptions();
    saveOptions.setDocumentFormat(DocumentFormat.XLSX);
    saveOptions.setCalculateBeforeSave(true);      // otherwise later edits are saved without results
    try (OutputStream stream = Files.newOutputStream(output)) {
        book.save(stream, saveOptions);
    }
}
try (InputStream input = Files.newInputStream(output);
     Workbook check = new Workbook(input)) {
    System.out.println(check.getWorksheets().get("Sales").getCells().get("G2").getValue());
}
```

- A workbook saved with outdated results is marked "not calculated" in XLSX, XLSM, XLTX, XLTM, and XLSB: Excel recalculates on open, but this API reloads such cells with **empty** values until you call `calculate()` or load with `setCalculateOnLoad(true)`. Other formats cannot store this flag. Calculate before `save` unless you have a reason not to.
- **Partial calculation can leave wrong results.** `calculate(sheet)` and `calculate(range)` do not calculate outdated formulas outside the target; dependent formulas treat them as empty (`0`). In a test, `=B1+1` calculated with `calculate(range)` returned `1` instead of `11`, and a later `calculate()` did not fix it; only `calculateFull()` did. Prefer `calculate()`.

## Calculation Options and Circular References

`workbook.getCalculationOptions()` returns a `CalculationOptions` object (or assign one with `setCalculationOptions`):

| Setter | Used by this API | Meaning (default) |
|---|---|---|
| `setIterative(boolean)` | yes | Calculate circular references iteratively (`false`) |
| `setMaxIterationCount(int)` | yes | Iterations per calculation call (`100`) |
| `setMaxChange(double)` | yes | Stop when results change less than this (`0.001`) |
| `setPrecisionAsDisplayed(boolean)` | yes | Round **formula results** to their displayed format (`false`). Constants are not changed. |
| `setUse1904DateSystem(boolean)` | yes | 1904 date system (`false`) |
| `setMode(CalculationMode)` (`AUTOMATIC`, `AUTOMATIC_EXCEPT_TABLES`, `MANUAL`) | no | Saved for Excel only (`AUTOMATIC`). The API always calculates on demand. |
| `setRecalculateBeforeSaving`, `setFullCalculationOnLoad` | no | Saved for Excel only (`true`, `false`) |
| `setUpdateLinksMode(UpdateLinksMode)` (`DISPLAY_WARNING`, `NEVER`, `ALWAYS`) | no | Saved for Excel only (`DISPLAY_WARNING`): tells Excel whether to refresh links to other workbooks when a user opens the file |

```java
CalculationOptions options = workbook.getCalculationOptions();
options.setIterative(true);
options.setMaxIterationCount(100);
options.setMaxChange(0.001);

// Fee is 10% of the total, and the total includes the fee
cells.get("A1").setValue(CellValue.fromNumeric(1000));
cells.get("B1").setFormula("=C1*0.1");
cells.get("C1").setFormula("=A1+B1");
workbook.calculate();
System.out.println(cells.get("C1").getValue());   // 1111.111 (within MaxChange)
workbook.calculate();                             // each call iterates again from the current result
System.out.println(cells.get("C1").getValue());   // 1111.1111
```

- Without `setIterative(true)`, formulas in a cycle stay uncalculated (`getValue()` is `EMPTY`); no exception, no error value.
- One `calculate()` call stops after `MaxIterationCount` iterations or when the change drops below `MaxChange`, whichever comes first. Setter values are not validated (`0` or a negative change is accepted).
- **Switching the date system shifts existing dates.** Stored serial numbers stay the same: after `setUse1904DateSystem(true)`, a cell set to 2026-12-17 reads back as 2030-12-18. Formulas such as `DATE(...)` recalculate correctly. Set the option before you write dates.
- **Untrusted files and links.** This API does not open linked workbooks in any mode (an external reference evaluates to `#REF!`). The setting matters to Excel users who open your output: for files built from untrusted input, set `UpdateLinksMode.NEVER` before saving and remove external links on load ([security.md](security.md)).

## Array Formulas (Fixed Range)

```java
double[] quantity = { 5, 2, 10 };
double[] price = { 12.5, 40, 3.2 };
for (int i = 0; i < quantity.length; i++) {
    cells.get(i + 1, 0).setValue(CellValue.fromNumeric(quantity[i]));
    cells.get(i + 1, 1).setValue(CellValue.fromNumeric(price[i]));
}
worksheet.get("C2:C4").setArrayFormula("=A2:A4*B2:B4");        // multi-cell array formula
worksheet.get("C5").setArrayFormula("=SUM(A2:A4*B2:B4)");      // single-cell array formula
worksheet.getArrayFormulas().add(new ArrayFormula(worksheet.get("D2:D4"), "=C2:C4*0.2"));
workbook.calculate();
System.out.println(cells.get("C3").getValue());                 // 80
System.out.println(cells.get("C5").getValue());                 // 174.5

// Find the array that contains C3 and replace it as a whole
ICellRange arrayRange = cells.get("C3").getArrayFormulaRange();  // C2:C4, or null
if (arrayRange != null)
    arrayRange.setArrayFormula("=A2:A4*B2:B4*1.1");

for (ArrayFormula item : worksheet.getArrayFormulas())
    System.out.println(item.getRange() + ": " + item.getFormula());

worksheet.getArrayFormulas().remove(worksheet.get("D2:D4"));    // or setArrayFormula(null), removeAt(i), clear()
workbook.calculate();
System.out.println(cells.get("C3").getValue());                 // 88
```

- Writing a value or formula to one cell of a multi-cell array throws `InvalidOperationException` ("The cell is part of a multi-cell array formula..."). Replace the whole range (or a larger range that contains it). Formatting single cells is allowed.
- Removing with a range that covers only part of an array, or inserting/deleting rows or columns through part of it, throws `InvalidOperationException`.
- `ICellRange.setFormula` never creates an array formula. `Cell.getFormula()` of any cell in the array returns the array formula text. `worksheet.getArrayFormulas().getArrayFormula(row, column)` finds the array at a cell (or `null`).
- A range larger than the result repeats a single-row or single-column result; other extra cells get `#N/A`.
- Table columns have `TableColumn.setArrayFormula` and `setTotalRowArrayFormula`. A multi-cell array formula cannot overlap a table.

## Dynamic Array Formulas (Spill)

```java
String[] products = { "Chai", "Tofu", "Konbu", "Ikura", "Chang", "Pavlova" };
String[] categories = { "Beverages", "Produce", "Seafood", "Seafood", "Beverages", "Confections" };
double[] prices = { 18, 23.25, 6, 31, 19, 17.45 };
for (int i = 0; i < products.length; i++) {
    cells.get(i + 1, 0).setValue(CellValue.fromText(products[i]));
    cells.get(i + 1, 1).setValue(CellValue.fromText(categories[i]));
    cells.get(i + 1, 2).setValue(CellValue.fromNumeric(prices[i]));
}
cells.get("E2").setDynamicArrayFormula("=UNIQUE(B2:B7)");
cells.get("G2").setDynamicArrayFormula("=SORT(FILTER(A2:C7,C2:C7>18),3,-1)");
System.out.println(cells.get("E2").getDynamicArrayFormulaRange());   // E2: nothing spilled before calculation

workbook.calculate();
System.out.println(cells.get("E2").getDynamicArrayFormulaRange());   // E2:E5
System.out.println(cells.get("G2").getDynamicArrayFormulaRange());   // G2:I4
System.out.println(cells.get("E3").getValue());                      // Produce
System.out.println(cells.get("E3").getFormula());                    // null: spilled cells hold values only
System.out.println(cells.get("E3").getDynamicArrayFormula());        // =UNIQUE(B2:B7)

// A blocked spill returns #VALUE! (there is no #SPILL! error value)
cells.get("K3").setValue(CellValue.fromText("in the way"));
cells.get("K2").setDynamicArrayFormula("=UNIQUE(B2:B7)");
workbook.calculate();
System.out.println(cells.get("K2").getValue());                      // #VALUE!
cells.get("K3").setValue(CellValue.EMPTY);
workbook.calculate();
System.out.println(cells.get("K2").getDynamicArrayFormulaRange());   // K2:K5

cells.get("K2").setDynamicArrayFormula(null);                       // removes the formula and spilled values
```

- Assigning a dynamic array formula does not calculate it: before `calculate()` the range is only the anchor and the value is `EMPTY`. After source data changes, call `calculate()` again to resize the spill range.
- A spill is blocked by non-empty, merged, or table cells, or by writing a value into a spilled cell; the anchor returns `#VALUE!` and the range is just the anchor. Clear the blocker and calculate.
- `Cell.setFormula("=UNIQUE(...)")` does not spill: the cell gets only the first value.
- Other ways to add and remove: `worksheet.getDynamicArrayFormulas().add(new DynamicArrayFormula(range, formula))` (anchor = top-left cell), `remove(range)`, `remove(formula)`, `removeAt(i)`, `clear()`, `getDynamicArrayFormula(row, column)`.

## Locale-Specific Formulas

`setFormula`, `ICellRange.setFormula`, `setArrayFormula`, and `setDynamicArrayFormula` always use the invariant culture (`,` between arguments, `.` for decimals); the JVM default locale has no effect. For user-facing text in another notation, set `workbook.setCulture(locale)` and use the `Workbook` methods:

```java
cells.get("A1").setValue(CellValue.fromNumeric(2.5));
cells.get("A2").setValue(CellValue.fromNumeric(4));
workbook.setCulture(Locale.GERMANY);   // default: invariant; also controls getCellDisplayText

workbook.setCellFormulaLocal(cells.get("B1"), "=SUM(A1:A2;1,5)");
workbook.setRangeFormulaLocal(worksheet.get("C1:C2"), "=A1*0,5");
workbook.setRangeArrayFormulaLocal(worksheet.get("D1:D2"), "=A1:A2*2");
workbook.setCellDynamicArrayFormulaLocal(cells.get("E1"), "=SORT(A1:A2;1;-1)");
workbook.calculate();

System.out.println(cells.get("B1").getFormula());                  // =SUM(A1:A2,1.5)
System.out.println(workbook.getCellFormulaLocal(cells.get("B1")));   // =SUM(A1:A2;1,5)
System.out.println(workbook.getCellDisplayText(cells.get("B1")));    // 8
System.out.println(workbook.getCellDisplayText(cells.get("C1")));    // 1,25
```

- Function names, error names, and `TRUE`/`FALSE` are always English. A localized name (`SUMME`) is an unknown function and evaluates to `#NAME?`.
- Invariant separators passed to `set...FormulaLocal` throw `ArgumentException`. `setCulture(null)` throws `ArgumentNullException`; use `Locale.ROOT` for the invariant culture.

## R1C1 Reference Style

```java
cells.get("A1").setValue(CellValue.fromNumeric(10));
cells.get("A2").setValue(CellValue.fromNumeric(20));
cells.get("B1").setFormula("=A1*2+$A$2");

workbook.setUseR1C1ReferenceStyle(true);          // saved to the file; Excel shows R1C1 too
System.out.println(cells.get("B1").getFormula());   // =RC[-1]*2+R2C1
cells.get("B2").setFormula("=RC[-1]*2");          // A1-style text now throws ArgumentException
workbook.setUseR1C1ReferenceStyle(false);
System.out.println(cells.get("B2").getFormula());   // =A2*2

// Addresses in the API (cells.get("A1"), worksheet.get("A1:B2")) stay A1; convert explicitly
System.out.println(worksheet.get("A1").toR1C1String(cells.get("B2"), false));   // R[-1]C[-1]
System.out.println(worksheet.get("A1").toR1C1String());                         // R1C1
```

The flag changes only how formula text is read and written; stored formulas are not modified.

## Supported Functions

The engine supports Excel functions in these categories: math and trigonometry (`SUMIFS`, `SUMPRODUCT`, `AGGREGATE`, `SUBTOTAL`, ...), statistical (`COUNTIFS`, `MAXIFS`, `.DIST`/`.INV` families), date and time (`DATE`, `EDATE`, `NETWORKDAYS`, `WORKDAY.INTL`, `TODAY`, `NOW`), text (`TEXTJOIN`, `CONCAT`, `TEXT`, `SUBSTITUTE`), financial (`PMT`, `NPV`, `FV`), logical (`IFS`, `SWITCH`, `IFERROR`), lookup and reference (`XLOOKUP`, `XMATCH`, `INDEX`, `MATCH`, `INDIRECT`, `OFFSET`, `FILTER`, `SORT`, `UNIQUE`, `TRANSPOSE`, `SINGLE`, `HYPERLINK`), engineering (`CONVERT`, `DEC2BIN`, `COMPLEX`), information (`ISBLANK`, `ISERROR`, `CELL`), database (`DSUM`, `DGET`), compatibility (`STDEV`, `RANK`, `CONCATENATE`), and web (`ENCODEURL` only: it URL-encodes text, `=ENCODEURL("a b&c")` returns `a%20b%26c`, and makes no network call).

Verified as not supported (they evaluate to `#NAME?`, so check results instead of expecting an exception): `LET`, `SEQUENCE`, `TEXTSPLIT`, `WEBSERVICE`, `FILTERXML`, `IMAGE`, cube functions. `RTD` returns `#N/A`. `CELL("filename")` and `INFO("system")` return `#VALUE!`. The `@` operator is rejected by the parser; use `SINGLE(...)`.

Volatile functions (`RAND`, `NOW`, `TODAY`) return new results on every `calculate()`.

For the complete list of functions and their syntax, query the DevExpress documentation MCP server ("Spreadsheet Document API for Java functions") if it is available, or https://docs.devexpress.com. Do not guess whether a function exists: test it and check for `#NAME?`.

## Gotchas

- **Nothing calculates automatically.** After any change, dependent formula values are `EMPTY` until `calculate()`. This includes array and dynamic array formulas.
- **Save does not calculate** (`SaveOptions.getCalculateBeforeSave()` is `false`). Call `calculate()` before `save`, or set `setCalculateBeforeSave(true)`. PDF export calculates by default.
- **Loaded files keep cached results.** `calculate()` and `setCalculateOnLoad(true)` trust them. Use `calculateFull()` for files written by tools that do not recalculate.
- **Invariant syntax only in `setFormula`.** Write `,` and `.`; use `setCellFormulaLocal` for localized text.
- **Prefer `calculate()` over `calculate(range)`**: partial calculation can store wrong results that only `calculateFull()` repairs.
- **Dates are serial numbers.** A date formula without a date number format displays as `46373`. Use `getDateValue()` or apply a format ([formatting-and-styles.md](formatting-and-styles.md)).
