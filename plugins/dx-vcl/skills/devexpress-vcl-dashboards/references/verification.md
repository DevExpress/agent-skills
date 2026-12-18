# Verifying a dashboard

A dashboard is verified by **exporting it and reading the result**, not by compiling it: wrong names, aliases or
filters compile fine and show an empty or wrong dashboard.

## 1. Build

```bat
call "%ProgramFiles(x86)%\Embarcadero\Studio\23.0\bin\rsvars.bat"
msbuild MyApp.dproj /t:Build /p:Config=Debug /p:Platform=Win32
```
`23.0` is RAD Studio 12 (12.3 or later is required); use the installed version's folder. C++Builder:
`msbuild MyApp.cbproj ...`. Bare `dcc32` lacks the DevExpress library paths.

## 2. The form loads

For `.dfm` changes run the skill's form-load check against the built exe until it prints `PASS`:

```bat
powershell -ExecutionPolicy Bypass -File <this skill>\scripts\check-form-load.ps1 -Exe bin\MyApp.exe
```

## 3. Export and read the text

Export the dashboard to PDF and extract the text with `pdftotext` (ships with Git for Windows:
`%ProgramFiles%\Git\mingw64\bin\pdftotext.exe`):

```bat
pdftotext -layout Orders.pdf -
```

Check the rows and totals you expect (country names, sums). Remember:

- The default measure format abbreviates (`1.86K`); set `NumericFormat Unit="Ones"` when exact values matter.
- Chart values appear in the text only with `PointLabelOptions ShowPointLabels="true"`; axis labels always do.
- An empty grid ("Country | Amount" and nothing else) means no data: check `DataSetAlias`/`RootElement`, field names,
  and that the dataset is open.

How to export in a test:

- **Console or service code**: call the export directly ([export.md](export.md)).
- **A Delphi or C++Builder GUI app**: run the export harness:

  ```bat
  powershell -ExecutionPolicy Bypass -File <this skill>\scripts\harness\Build-DelphiHarness.ps1 -Project <project>.dproj -OutDir <output folder>
  powershell -ExecutionPolicy Bypass -File <this skill>\scripts\harness\Build-CppHarness.ps1 -Project <project>.cbproj -OutDir <output folder>
  ```

  It builds a temporary copy of the project with `scripts/harness/ExportHarness.dpr` (`.cpp`) as the main source
  (the project's units and `CreateForm` lines are copied in for you), exports every `TdxDashboardControl` owned by a
  form or data module to `dashN.pdf`, writes its text to `dashN.txt` (when `pdftotext` is installed) and prints
  `result.txt`. The Delphi harness also exports a `TdxDashboard` held in a field declared as `TdxDashboard` in a form
  or data module. The project is not changed. When a button prepares the dashboard, it needs parameters, or
  (C++Builder) it is a `TdxDashboard`, copy the harness file outside the project, edit `RunChecks` and pass the copy
  with `-Harness <copy>`. `OK` only means that the export ran: check the text as above.
- **A GUI app the harness cannot run**: add a temporary command-line switch or a hidden test mode that exports and
  exits, or ask the developer to click the button. Do not leave windows of a test run on the developer's screen.

## 4. Things that cannot be checked by export

- The viewer UI itself (menus, the parameter dialog, Designer behavior) — check it by hand or over the WebView2
  DevTools protocol.
- Number formatting with `CurrencyCulture` (the export ignores it).

If you could not run the program, say exactly what is not verified.
