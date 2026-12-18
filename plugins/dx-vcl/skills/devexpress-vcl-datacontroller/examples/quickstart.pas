unit Unit1;

{
  ExpressDataController quickstart: provider mode.

  Populates an ExpressQuantumGrid Table View from a plain in-memory list (TPriceList) with
  no TDataSet involved. TUserDataSource derives from TcxCustomDataSource and overrides the
  members the data controller calls to read data: GetRecordCount, GetItemHandle, GetValue,
  and (for fast native sorting/filtering) GetInfoForCompare + IsNativeCompare.
}

interface

uses
  System.SysUtils, System.Types, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls,
  cxCustomData, cxDataStorage, cxGrid, cxGridCustomTableView, cxGridTableView;

type
  { User data: a single price-list entry }
  PListEntry = ^TListEntry;
  TListEntry = packed record
    Description: string;
    OnHand: Integer;
    Price: Currency;
  end;

  { TPriceList: the underlying in-memory data structure (not DevExpress-specific) }
  TPriceList = class
  private
    FRecords: TList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Add(ADescription: string; AOnHand: Integer; APrice: Currency);
    procedure Clear;
    property Records: TList read FRecords;
  end;

  { TUserDataSource: the ExpressDataController provider-mode adapter over TPriceList }
  TUserDataSource = class(TcxCustomDataSource)
  private
    FPriceList: TPriceList;
  protected
    // Returns the column's DataBinding property (set when the column is created) as an
    // item handle. See GenerateColumns below for where DataBinding.Data is assigned.
    function GetItemHandle(AItemIndex: Integer): TcxDataItemHandle; override;
    // Number of records to display.
    function GetRecordCount: Integer; override;
    // Value of a specific record/item, looked up via ADataBinding.Data (set to a small
    // integer identifying the column: DescriptionID/OnHandID/PriceID below).
    function GetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle): Variant; override;
    // Fast native comparison support: returns a pointer to the field's memory location
    // instead of going through GetValue/Variant conversion.
    function GetInfoForCompare(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle; var PValueBuffer: PAnsiChar): Boolean; override;
    function IsNativeCompare: Boolean; override;
  public
    constructor Create(APriceList: TPriceList);
  end;

  TForm1 = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FGrid: TcxGrid;
    FTableView: TcxGridTableView;
    FPriceList: TPriceList;
    procedure LoadValues;
  public
    property Grid: TcxGrid read FGrid;
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

const
  // Constants used for column identification via TcxGridColumn.DataBinding.Data
  DescriptionID = 0;
  OnHandID = 1;
  PriceID = 2;

{ TPriceList }

constructor TPriceList.Create;
begin
  FRecords := TList.Create;
end;

destructor TPriceList.Destroy;
begin
  Clear;
  FRecords.Free;
  inherited Destroy;
end;

procedure TPriceList.Add(ADescription: string; AOnHand: Integer; APrice: Currency);
var
  P: PListEntry;
begin
  New(P);
  FRecords.Add(P);
  P^.Description := ADescription;
  P^.OnHand := AOnHand;
  P^.Price := APrice;
end;

procedure TPriceList.Clear;
begin
  while FRecords.Count > 0 do
  begin
    Dispose(PListEntry(FRecords[FRecords.Count - 1]));
    FRecords.Delete(FRecords.Count - 1);
  end;
end;

{ TUserDataSource }

constructor TUserDataSource.Create(APriceList: TPriceList);
begin
  inherited Create;
  FPriceList := APriceList;
end;

function TUserDataSource.GetItemHandle(AItemIndex: Integer): TcxDataItemHandle;
begin
  Result := TcxDataItemHandle(TcxCustomGridTableItem(DataController.GetItem(AItemIndex)).DataBinding);
end;

function TUserDataSource.GetRecordCount: Integer;
begin
  Result := FPriceList.Records.Count;
end;

function TUserDataSource.GetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle): Variant;
var
  ADataBinding: TcxGridItemDataBinding;
begin
  ADataBinding := TcxGridItemDataBinding(AItemHandle);
  with PListEntry(FPriceList.Records[Integer(ARecordHandle)])^ do
  begin
    case Integer(ADataBinding.Data) of
      DescriptionID: Result := Description;
      OnHandID: Result := OnHand;
      PriceID: Result := Price;
    end;
  end;
end;

function TUserDataSource.GetInfoForCompare(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle; var PValueBuffer: PAnsiChar): Boolean;
var
  ADataBinding: TcxGridItemDataBinding;
begin
  ADataBinding := TcxGridItemDataBinding(AItemHandle);
  with PListEntry(FPriceList.Records[Integer(ARecordHandle)])^ do
  begin
    case Integer(ADataBinding.Data) of
      DescriptionID: PValueBuffer := @Description;
      OnHandID: PValueBuffer := @OnHand;
      PriceID: PValueBuffer := @Price;
    end;
  end;
  Result := True;
end;

function TUserDataSource.IsNativeCompare: Boolean;
begin
  // GetInfoForCompare is implemented above, so fast native comparison is available.
  Result := True;
end;

{ routines }

procedure GenerateColumns(AGridTableView: TcxGridTableView);
begin
  with AGridTableView do
  begin
    OptionsSelection.HideFocusRect := False;
    OptionsSelection.MultiSelect := True;
    ClearItems;
    with CreateColumn as TcxGridColumn do
    begin
      Caption := 'Description';
      DataBinding.ValueTypeClass := TcxStringValueType;
      DataBinding.Data := Pointer(DescriptionID);
      Width := 150;
    end;
    with CreateColumn as TcxGridColumn do
    begin
      Caption := 'On Hand';
      DataBinding.ValueTypeClass := TcxIntegerValueType;
      DataBinding.Data := Pointer(OnHandID);
      Width := 100;
    end;
    with CreateColumn as TcxGridColumn do
    begin
      Caption := 'Price';
      DataBinding.ValueTypeClass := TcxCurrencyValueType;
      DataBinding.Data := Pointer(PriceID);
      Width := 100;
    end;
  end;
end;

{ TForm1 }

procedure TForm1.LoadValues;
begin
  FPriceList.Add('Dive kayak', 24, 3999.95);
  FPriceList.Add('Underwater Diver Vehicle', 5, 1680.00);
  FPriceList.Add('Regulator System', 165, 250.00);
  FPriceList.Add('Personal Dive Sonar', 46, 235.00);
  FPriceList.Add('Depth/Pressure Gauge', 128, 206.00);
  // Notify the data controller that the underlying data changed so it re-reads GetRecordCount.
  FTableView.DataController.CustomDataSource.DataChanged;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FPriceList := TPriceList.Create;

  FGrid := TcxGrid.Create(Self);
  FGrid.Align := alClient;
  FGrid.Parent := Self;

  FTableView := FGrid.CreateView(TcxGridTableView) as TcxGridTableView;
  FGrid.Levels.Add.GridView := FTableView;

  GenerateColumns(FTableView);
  FTableView.OptionsView.Footer := True;
  with FTableView.DataController.Summary.FooterSummaryItems.Add do
  begin
    Kind := skCount;
    ItemLink := FTableView.Columns[0];
  end;

  // Enter provider mode: the data controller now reads records through TUserDataSource
  // instead of an unbound in-memory table or a TDataSet.
  FTableView.DataController.CustomDataSource := TUserDataSource.Create(FPriceList);

  LoadValues;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  // The data controller does not own the custom data source: free it first (it detaches itself),
  // then free the user data.
  FTableView.DataController.CustomDataSource.Free;
  FPriceList.Free;
end;

end.
