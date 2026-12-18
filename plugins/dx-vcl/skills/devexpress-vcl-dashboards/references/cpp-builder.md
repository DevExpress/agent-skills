# VCL Dashboards in C++Builder

Read this when the project is a C++Builder project (`.cbproj`, `.cpp`). Everything else in the skill applies as
written: the units of the Required Units table are the header names, and the members are the same.

## Includes, links, and the package library

```cpp
#include "dxDashboard.Control.hpp"
#include "dxBackend.hpp"
#include "dxBackend.ConnectionString.JSON.DataSet.hpp"
#pragma link "dxBackend"
#pragma comment(lib, "dxDashboardsRS29")   // RS29 = RAD Studio 12; match the installed version
```

The project must link the ExpressDashboards package library `dxDashboardsRS<nn>.lib`. The IDE adds it only when you
drop a `TdxDashboard`/`TdxDashboardControl` on a form in the Form Designer, so when you write the `.dfm` or the code
yourself, always add the `#pragma comment(lib, ...)` line (in the unit that uses the dashboard units, a console tool
included). Without it the linker stops with "Unable to open file 'DXDASHBOARD.CONTROL.OBJ'" (or another
`DX*.OBJ`); a `#pragma link` of an object file does not replace the library.

Add a `#pragma link` only for units without a dot in their name. Dotted units (`dxBackend.ConnectionString.SQL`,
`dxBackend.ConnectionString.JSON.DataSet`) need none: the package library contains them. Without an extension the
linker reads the last segment as one and stops with "Unable to open file 'DXBACKEND.CONNECTIONSTRING.SQL'"; if a
project links a dotted unit anyway, name the object file: `"<unit>.obj"` (Win32) or `"<unit>.o"` (Win64).

## Members

Dashboard parameter values from code: `Parameters->ParamByName["P"]->Value` (`Parameters["P"]` does not compile).

## Forms

Forms derive from `TdxForm`: `#include "dxForms.hpp"`, `#pragma link "dxForms"`, `: public TdxForm`, constructor
`: TdxForm(Owner)`. A form built in code without a `.dfm` is created with `new TdxForm(this, 0)`.

## Quick Start

```cpp
// Form1.h: class TForm1 : public TdxForm { __published: TDataSource *dsOrders;
//   void __fastcall FormCreate(TObject *Sender); private: TdxDashboardControl *FDashboard; ... };
// OrdersDashboardXml: a String with the Dashboard XML (see examples/DashboardQuickStart.cpp)
void __fastcall TForm1::FormCreate(TObject *Sender)
{
  TdxBackendDataSetJSONConnection *AConnection = new TdxBackendDataSetJSONConnection(this);
  AConnection->DisplayName = "OrdersConnection";                 // = JsonDataSource ConnectionName
  AConnection->DataSets->Add("Orders", dsOrders);                // alias = JsonDataSource RootElement

  FDashboard = new TdxDashboardControl(this);
  FDashboard->Parent = this;
  FDashboard->Align = alClient;
  FDashboard->DashboardName = "Orders";                          // mandatory
  FDashboard->Layout->Text = OrdersDashboardXml;
}
```

Complete units: [examples/DashboardQuickStart.cpp](../examples/DashboardQuickStart.cpp) + `.h` + `.dfm`.

## Verify

Export the dashboard to PDF with `scripts/harness/Build-CppHarness.ps1 -Project <project>.cbproj -OutDir <folder>`
([verification.md](verification.md), section "3. Export and read the text") and check the rows and totals in the text.
