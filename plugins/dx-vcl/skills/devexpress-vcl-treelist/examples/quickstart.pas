unit TreeListQuickStart;
// DevExpress ExpressQuantumTreeList (VCL) - Quick Start (Delphi)
// Creates an unbound TcxTreeList in code: two bands, three columns, a small
// node hierarchy, and a footer sum summary on the Budget column.
// Requires: DevExpress VCL (ExpressQuantumTreeList) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  cxCustomData, cxDataStorage,  // skSum (TcxSummaryKind); value types
  cxTL;  // Declares TcxTreeList, TcxTreeListColumn, TcxTreeListNode, TcxTreeListBand

type
  TfrmTreeListQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FTreeList: TcxTreeList;
    FColBudget: TcxTreeListColumn;
    procedure BuildTreeList;
  end;

var
  frmTreeListQuickStart: TfrmTreeListQuickStart;

implementation

{$R *.dfm}

procedure TfrmTreeListQuickStart.FormCreate(Sender: TObject);
begin
  FTreeList := TcxTreeList.Create(Self);
  FTreeList.Parent := Self;
  FTreeList.Align := alClient;
  BuildTreeList;
end;

procedure TfrmTreeListQuickStart.BuildTreeList;
var
  AColDepartment, AColLocation: TcxTreeListColumn;
  ARoot, AChild: TcxTreeListNode;
begin
  // Two bands: "Info" holds Department/Location, "Finance" holds Budget
  FTreeList.OptionsView.Bands := True;
  FTreeList.Bands.Add;
  FTreeList.Bands.Add;
  FTreeList.Bands[0].Caption.Text := 'Info';
  FTreeList.Bands[1].Caption.Text := 'Finance';

  AColDepartment := FTreeList.CreateColumn(FTreeList.Bands[0]);
  AColDepartment.Caption.Text := 'Department';
  AColDepartment.DataBinding.ValueTypeClass := TcxStringValueType;

  AColLocation := FTreeList.CreateColumn(FTreeList.Bands[0]);
  AColLocation.Caption.Text := 'Location';
  AColLocation.DataBinding.ValueTypeClass := TcxStringValueType;

  FColBudget := FTreeList.CreateColumn(FTreeList.Bands[1]);
  FColBudget.Caption.Text := 'Budget';
  FColBudget.DataBinding.ValueTypeClass := TcxCurrencyValueType;

  FTreeList.OptionsView.ColumnAutoWidth := True;

  // Populate a small hierarchy. Column order matches creation order above:
  // [Department, Location, Budget]
  ARoot := FTreeList.AddChild(nil);
  ARoot.AssignValues(['Corporate Headquarters', 'Monterey', 1000000]);

  AChild := FTreeList.AddChild(ARoot);
  AChild.AssignValues(['Sales and Marketing', 'San Francisco', 22000]);

  AChild := FTreeList.AddChild(ARoot);
  AChild.AssignValues(['Engineering', 'Boston', 500000]);

  ARoot.Expand(True);

  // Footer sum summary on Budget
  FTreeList.OptionsView.Footer := True;
  FColBudget.Options.Footer := True;
  with FColBudget.Summary.FooterSummaryItems.Add do
  begin
    Kind := skSum;
    Format := 'SUM = $,0.00;-$,0.00';
  end;
end;

end.
