unit GridQuickStart;
// DevExpress ExpressQuantumGrid (VCL) - Quick Start (Delphi)
// Creates a TcxGrid with one Table View bound to a dataset, with three data-aware columns.
// Requires: DevExpress VCL (ExpressQuantumGrid) installed via the DevExpress VCL installer.
//
// Assumes DataSource1 (TDataSource) is declared in the form's .dfm and its DataSet
// is already active before FormCreate runs.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Data.DB,
  cxGrid,             // Declares TcxGrid
  cxGridLevel,        // Declares TcxGridLevel
  cxGridTableView,    // Declares TcxGridTableView, TcxGridColumn
  cxGridDBTableView,  // Declares TcxGridDBTableView, TcxGridDBColumn
  cxGridCustomView;   // Declares TcxCustomGridView / TcxCustomGrid ancestors

type
  TfrmGridQuickStart = class(TForm)
    DataSource1: TDataSource;
    procedure FormCreate(Sender: TObject);
  private
    FGrid: TcxGrid;
    procedure CreateGrid;
  end;

var
  frmGridQuickStart: TfrmGridQuickStart;

implementation

{$R *.dfm}

procedure TfrmGridQuickStart.CreateGrid;
var
  ALevel: TcxGridLevel;
  AView: TcxGridDBTableView;
  AColumn: TcxGridDBColumn;
begin
  FGrid := TcxGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;

  // A grid needs at least one root level with an assigned View
  ALevel := FGrid.Levels.Add;
  AView := FGrid.CreateView(TcxGridDBTableView) as TcxGridDBTableView;
  ALevel.GridView := AView;

  // Bind the View to a dataset through DataSource1
  AView.DataController.DataSource := DataSource1;

  // Add data-aware columns bound to dataset fields
  AColumn := AView.CreateColumn;
  AColumn.DataBinding.FieldName := 'CustomerName';
  AColumn.Caption := 'Customer';

  AColumn := AView.CreateColumn;
  AColumn.DataBinding.FieldName := 'City';

  AColumn := AView.CreateColumn;
  AColumn.DataBinding.FieldName := 'OrderTotal';

  AView.ApplyBestFit;
end;

procedure TfrmGridQuickStart.FormCreate(Sender: TObject);
begin
  CreateGrid;
end;

end.
