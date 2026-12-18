// DevExpress ExpressPivotGrid (VCL) - Quick Start (C++Builder)
// Creates an unbound TcxPivotGrid in code with a row field (Car Name), a column field (Year),
// and a summed data field (Payment Amount), then populates three sample records.
// Requires: DevExpress VCL (ExpressPivotGrid Suite) installed via the DevExpress VCL installer.
//
// PivotGridQuickStart.h
//---------------------------------------------------------------------------
#ifndef PivotGridQuickStartH
#define PivotGridQuickStartH
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include "cxCustomPivotGrid.hpp"  // Declares TcxCustomPivotGrid, TcxPivotGridField, TcxPivotGridSummaryType
#include "cxPivotGrid.hpp"        // Declares TcxPivotGrid (unbound entry point)
//---------------------------------------------------------------------------
class TfrmPivotGridQuickStart : public TForm
{
__published:
  void __fastcall FormCreate(TObject *Sender);
private:
  TcxPivotGrid *FPivotGrid;
  void __fastcall BuildReport();
public:
  __fastcall TfrmPivotGridQuickStart(TComponent* Owner);
};
//---------------------------------------------------------------------------
extern PACKAGE TfrmPivotGridQuickStart *frmPivotGridQuickStart;
#endif

// PivotGridQuickStart.cpp
//---------------------------------------------------------------------------
#include <vcl.h>
#pragma hdrstop

#include "PivotGridQuickStart.h"
#pragma package(smart_init)
#pragma link "cxCustomPivotGrid"
#pragma link "cxPivotGrid"
#pragma resource "*.dfm"
TfrmPivotGridQuickStart *frmPivotGridQuickStart;
//---------------------------------------------------------------------------
__fastcall TfrmPivotGridQuickStart::TfrmPivotGridQuickStart(TComponent* Owner)
  : TForm(Owner)
{
}
//---------------------------------------------------------------------------
void __fastcall TfrmPivotGridQuickStart::FormCreate(TObject *Sender)
{
  FPivotGrid = new TcxPivotGrid(this);
  FPivotGrid->Parent = this;
  FPivotGrid->Align = alClient;
  BuildReport();
}
//---------------------------------------------------------------------------
void __fastcall TfrmPivotGridQuickStart::BuildReport()
{
  // Unbound mode: allocate records BEFORE BeginUpdate - field Values[] resolve rows, which are not
  // rebuilt while updates are locked ("RowIndex out of range" otherwise).
  FPivotGrid->DataController->RecordCount = 3;
  FPivotGrid->BeginUpdate();
  try {
    TcxPivotGridField *AYearField = FPivotGrid->CreateField();
    AYearField->Caption = "Year";
    AYearField->Visible = true;
    AYearField->Area = faColumn;
    AYearField->DataBinding->ValueType = "DateTime";
    AYearField->GroupInterval = giDateYear; // Groups the (day-precision) sample values by year

    TcxPivotGridField *ACarNameField = FPivotGrid->CreateField();
    ACarNameField->Caption = "Car Name";
    ACarNameField->Visible = true;
    ACarNameField->Area = faRow;
    ACarNameField->DataBinding->ValueType = "String";

    TcxPivotGridField *AAmountField = FPivotGrid->CreateField();
    AAmountField->Caption = "Payment Amount";
    AAmountField->Visible = true;
    AAmountField->Area = faData;
    AAmountField->SummaryType = stSum;
    AAmountField->DisplayFormat = "$,0.00"; // FormatFloat pattern; leave empty for the locale currency format
    AAmountField->DataBinding->ValueType = "Currency";

    // Populate the unbound fields with sample data (3 records)
    for (int i = 0; i < 3; i++) {
      AYearField->Values[i] = EncodeDate(2002 + i, 1, 1);
      ACarNameField->Values[i] = String("Model ") + IntToStr(i);
      AAmountField->Values[i] = 1000 * (i + 1);
    }
  }
  __finally {
    FPivotGrid->EndUpdate();
  }
}
//---------------------------------------------------------------------------
