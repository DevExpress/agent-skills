// DevExpress ExpressDataController (VCL) - Quick Start: Provider Mode (C++Builder)
//
// Populates an ExpressQuantumGrid Table View from a plain in-memory list (TPriceList) with
// no TDataSet involved. TUserDataSource derives from TcxCustomDataSource and overrides the
// members the data controller calls to read data: GetRecordCount, GetItemHandle, GetValue,
// and (for fast native sorting/filtering) GetInfoForCompare + IsNativeCompare.
//
// Header (Unit1.h) should #include "cxGrid.hpp" and "cxGridTableView.hpp", forward-declare
//   class TPriceList;
// and declare on TForm1:
//   private:
//     TcxGrid *FGrid;
//     TcxGridTableView *FTableView;
//     TPriceList *FPriceList;
//     void LoadValues();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);
//     void __fastcall FormDestroy(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "Unit1.h"
#include "cxCustomData.hpp"   // Declares TcxCustomDataSource, TcxDataRecordHandle, TcxDataItemHandle
#include "cxDataStorage.hpp"  // Declares TcxStringValueType, TcxIntegerValueType, TcxCurrencyValueType
#include "cxGrid.hpp"         // Declares TcxGrid
#include "cxGridCustomTableView.hpp" // Declares TcxGridItemDataBinding, TcxCustomGridTableItem
#include "cxGridTableView.hpp"       // Declares TcxGridTableView, TcxGridColumn

#pragma package(smart_init)
#pragma link "cxGrid"
#pragma link "cxGridLevel"
#pragma link "cxGridCustomTableView"
#pragma link "cxGridTableView"
#pragma link "cxCustomData"
#pragma link "cxDataStorage"
#pragma resource "*.dfm"
TForm1 *Form1;

//---------------------------------------------------------------------------
// User data: a single price-list entry
struct TListEntry
{
  String Description;
  int OnHand;
  Currency Price;
};
typedef TListEntry* PListEntry;

// Constants used for column identification via TcxGridColumn->DataBinding->Data
static const int DescriptionID = 0;
static const int OnHandID = 1;
static const int PriceID = 2;

//---------------------------------------------------------------------------
// TPriceList: the underlying in-memory data structure (not DevExpress-specific)
class TPriceList
{
public:
  TList *Records;
  TPriceList() { Records = new TList; }
  ~TPriceList() { Clear(); delete Records; }
  void Add(String ADescription, int AOnHand, Currency APrice)
  {
    PListEntry P = new TListEntry;
    P->Description = ADescription;
    P->OnHand = AOnHand;
    P->Price = APrice;
    Records->Add(P);
  }
  void Clear()
  {
    while (Records->Count > 0)
    {
      delete (PListEntry)Records->Items[Records->Count - 1];
      Records->Delete(Records->Count - 1);
    }
  }
};

//---------------------------------------------------------------------------
// TUserDataSource: the ExpressDataController provider-mode adapter over TPriceList
class TUserDataSource : public TcxCustomDataSource
{
private:
  TPriceList *FPriceList;
protected:
  // Returns the column's DataBinding property (set when the column is created) as an
  // item handle. See GenerateColumns below for where DataBinding->Data is assigned.
  void* __fastcall GetItemHandle(int AItemIndex)
  {
    TcxCustomGridTableItem *AColumn =
      (TcxCustomGridTableItem*)DataController->GetItem(AItemIndex);
    return (void*)AColumn->DataBinding;
  }
  // Number of records to display.
  int __fastcall GetRecordCount()
  {
    return FPriceList->Records->Count;
  }
  // Value of a specific record/item, looked up via ADataBinding->Data (set to a small
  // integer identifying the column: DescriptionID/OnHandID/PriceID above).
  Variant __fastcall GetValue(void *ARecordHandle, void *AItemHandle)
  {
    TcxGridItemDataBinding *ADataBinding = (TcxGridItemDataBinding*)AItemHandle;
    PListEntry AEntry = (PListEntry)(*FPriceList->Records)[(int)(NativeInt)ARecordHandle];
    switch ((int)(NativeInt)ADataBinding->Data)
    {
      case DescriptionID: return AEntry->Description;
      case OnHandID:      return AEntry->OnHand;
      case PriceID:       return AEntry->Price;
    }
    return Variant();
  }
  // Fast native comparison support: returns a pointer to the field's memory location
  // instead of going through GetValue/Variant conversion.
  bool __fastcall GetInfoForCompare(void *ARecordHandle, void *AItemHandle,
    char * &PValueBuffer)
  {
    TcxGridItemDataBinding *ADataBinding = (TcxGridItemDataBinding*)AItemHandle;
    PListEntry AEntry = (PListEntry)(*FPriceList->Records)[(int)(NativeInt)ARecordHandle];
    switch ((int)(NativeInt)ADataBinding->Data)
    {
      case DescriptionID: PValueBuffer = (char*)&AEntry->Description; break;
      case OnHandID:      PValueBuffer = (char*)&AEntry->OnHand;      break;
      case PriceID:       PValueBuffer = (char*)&AEntry->Price;       break;
    }
    return true;
  }
  bool __fastcall IsNativeCompare()
  {
    // GetInfoForCompare is implemented above, so fast native comparison is available.
    return true;
  }
public:
  __fastcall TUserDataSource(TPriceList *APriceList) : TcxCustomDataSource()
  {
    FPriceList = APriceList;
  }
};

//---------------------------------------------------------------------------
static void GenerateColumns(TcxGridTableView *AGridTableView)
{
  AGridTableView->OptionsSelection->HideFocusRect = false;
  AGridTableView->OptionsSelection->MultiSelect = true;
  AGridTableView->ClearItems();

  TcxGridColumn *AColumn = AGridTableView->CreateColumn();
  AColumn->Caption = "Description";
  AColumn->DataBinding->ValueTypeClass = __classid(TcxStringValueType);
  AColumn->DataBinding->Data = (TObject*)(NativeInt)DescriptionID;
  AColumn->Width = 150;

  AColumn = AGridTableView->CreateColumn();
  AColumn->Caption = "On Hand";
  AColumn->DataBinding->ValueTypeClass = __classid(TcxIntegerValueType);
  AColumn->DataBinding->Data = (TObject*)(NativeInt)OnHandID;
  AColumn->Width = 100;

  AColumn = AGridTableView->CreateColumn();
  AColumn->Caption = "Price";
  AColumn->DataBinding->ValueTypeClass = __classid(TcxCurrencyValueType);
  AColumn->DataBinding->Data = (TObject*)(NativeInt)PriceID;
  AColumn->Width = 100;
}

//---------------------------------------------------------------------------
void TForm1::LoadValues()
{
  FPriceList->Add("Dive kayak", 24, 3999.95);
  FPriceList->Add("Underwater Diver Vehicle", 5, 1680.00);
  FPriceList->Add("Regulator System", 165, 250.00);
  FPriceList->Add("Personal Dive Sonar", 46, 235.00);
  FPriceList->Add("Depth/Pressure Gauge", 128, 206.00);
  // Notify the data controller that the underlying data changed so it re-reads GetRecordCount.
  FTableView->DataController->CustomDataSource->DataChanged();
}

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  FPriceList = new TPriceList();

  FGrid = new TcxGrid(this);
  FGrid->Align = alClient;
  FGrid->Parent = this;

  FTableView = (TcxGridTableView*)FGrid->CreateView(__classid(TcxGridTableView));
  FGrid->Levels->Add()->GridView = FTableView;

  GenerateColumns(FTableView);
  FTableView->OptionsView->Footer = true;
  TcxDataSummaryItem *ASummaryItem = FTableView->DataController->Summary->FooterSummaryItems->Add();
  ASummaryItem->Kind = skCount;
  ASummaryItem->ItemLink = FTableView->Columns[0];

  // Enter provider mode: the data controller now reads records through TUserDataSource
  // instead of an unbound in-memory table or a TDataSet.
  FTableView->DataController->CustomDataSource = new TUserDataSource(FPriceList);

  LoadValues();
}

void __fastcall TForm1::FormDestroy(TObject *Sender)
{
  // The data controller does not own the custom data source: free it first (it detaches itself),
  // then free the user data.
  delete FTableView->DataController->CustomDataSource;
  delete FPriceList;
}
//---------------------------------------------------------------------------
