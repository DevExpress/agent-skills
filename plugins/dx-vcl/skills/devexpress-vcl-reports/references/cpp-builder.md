# VCL Reports in C++Builder

Read this when the project is a C++Builder project (`.cbproj`, `.cpp`). Everything else in the skill applies as
written: the units of the Required Units table are the header names, and the members are the same.

## Includes and links

Add an `#include` for every unit the code uses, and a `#pragma link` for every unit without a dot in its name:

```cpp
#include "dxReport.hpp"
#include "dxBackend.hpp"
#include "dxBackend.ConnectionString.JSON.DataSet.hpp"
#pragma link "dxReport"
#pragma link "dxBackend"
```

Dotted units (`dxBackend.ConnectionString.JSON.DataSet`, `dxBackend.ConnectionString.SQL`) need no `#pragma link`:
the package library contains them. Without an extension the linker reads the last segment as one and can stop with
"Unable to open file 'DXBACKEND.CONNECTIONSTRING.SQL'"; if a project links a dotted unit anyway, name the object file:
`"<unit>.obj"` (Win32) or `"<unit>.o"` (Win64).

## Members

Read a report parameter by name with `FReport->Parameters->ParamByName["P"]->Value`.

## Forms

Forms derive from `TdxForm`: `#include "dxForms.hpp"`, `#pragma link "dxForms"`, `: public TdxForm`, constructor
`: TdxForm(Owner)`. A form built in code without a `.dfm` is created with `new TdxForm(this, 0)`.

## Quick Start

```cpp
#include "dxBackend.ConnectionString.JSON.DataSet.hpp"
#include "dxReport.hpp"

void __fastcall TForm1::CreateReport()
{
  TdxBackendDataSetJSONConnection *AConnection = new TdxBackendDataSetJSONConnection(this);
  AConnection->DisplayName = "CustomersData";           // = JsonDataSource ConnectionName in the layout
  AConnection->DataSets->Add("Customers", FDataSource);  // JSON sent to the report: {"Customers":[...]}

  FReport = new TdxReport(this);
  FReport->ReportName = "CustomerList";                  // mandatory
  FReport->Layout->Text = CustomerListRepx;              // REPX XML (see examples/ReportQuickStart.cpp)
}

void __fastcall TForm1::ShowReportClick(TObject *Sender)
{
  FReport->ShowViewer();
}
```

Complete unit with data and a layout built in code: [examples/ReportQuickStart.cpp](../examples/ReportQuickStart.cpp) +
`ReportQuickStart.h` + `ReportQuickStart.dfm`.

## Verify

Export the report headlessly with `scripts/harness/Build-CppHarness.ps1 -Project <project>.cbproj -OutDir <folder>`
([verification.md](verification.md), section "C++Builder") and check the exported rows and totals.
