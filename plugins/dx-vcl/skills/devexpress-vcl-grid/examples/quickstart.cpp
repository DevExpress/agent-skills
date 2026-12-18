// DevExpress ExpressQuantumGrid (VCL) - Quick Start (C++Builder)
// Creates a TcxGrid with one Table View bound to a dataset, with three data-aware columns.
// Requires: DevExpress VCL (ExpressQuantumGrid) installed via the DevExpress VCL installer.
//
// Assumes DataSource1 (TDataSource) is declared in the form's .dfm and its DataSet
// is already active before FormCreate runs.
//
// Header (GridQuickStart.h) should declare, in class TfrmGridQuickStart:
//   __published:
//     TDataSource *DataSource1;
//     void __fastcall FormCreate(TObject *Sender);
//   private:
//     TcxGrid *FGrid;
//     void __fastcall CreateGrid();

#include <vcl.h>
#pragma hdrstop

#include "GridQuickStart.h"
#include "cxGrid.hpp"             // Declares TcxGrid
#include "cxGridLevel.hpp"        // Declares TcxGridLevel
#include "cxGridTableView.hpp"    // Declares TcxGridTableView, TcxGridColumn
#include "cxGridDBTableView.hpp"  // Declares TcxGridDBTableView, TcxGridDBColumn
#include "cxGridCustomView.hpp"   // Declares TcxCustomGridView / TcxCustomGrid ancestors

#pragma package(smart_init)
#pragma link "cxGrid"
#pragma link "cxGridLevel"
#pragma link "cxGridCustomView"
#pragma link "cxGridTableView"
#pragma link "cxGridDBTableView"
#pragma resource "*.dfm"

void __fastcall TfrmGridQuickStart::CreateGrid()
{
  FGrid = new TcxGrid(this);
  FGrid->Parent = this;
  FGrid->Align = alClient;

  // A grid needs at least one root level with an assigned View
  TcxGridLevel *ALevel = FGrid->Levels->Add();
  TcxGridDBTableView *AView =
    (TcxGridDBTableView *)FGrid->CreateView(__classid(TcxGridDBTableView));
  ALevel->GridView = AView;

  // Bind the View to a dataset through DataSource1
  AView->DataController->DataSource = DataSource1;

  // Add data-aware columns bound to dataset fields
  TcxGridDBColumn *AColumn = AView->CreateColumn();
  AColumn->DataBinding->FieldName = "CustomerName";
  AColumn->Caption = "Customer";

  AColumn = AView->CreateColumn();
  AColumn->DataBinding->FieldName = "City";

  AColumn = AView->CreateColumn();
  AColumn->DataBinding->FieldName = "OrderTotal";

  AView->ApplyBestFit();
}

void __fastcall TfrmGridQuickStart::FormCreate(TObject *Sender)
{
  CreateGrid();
}
