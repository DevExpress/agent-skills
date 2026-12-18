unit PivotGridQuickStart;
// DevExpress ExpressPivotGrid (VCL) - Quick Start (Delphi)
// Creates an unbound TcxPivotGrid in code with a row field (Car Name), a column field (Year),
// and a summed data field (Payment Amount), then populates three sample records.
// Requires: DevExpress VCL (ExpressPivotGrid Suite) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  cxCustomPivotGrid,  // Declares TcxCustomPivotGrid, TcxPivotGridField, TcxPivotGridSummaryType
  cxPivotGrid;         // Declares TcxPivotGrid (unbound entry point)

type
  TfrmPivotGridQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FPivotGrid: TcxPivotGrid;
    procedure BuildReport;
  end;

var
  frmPivotGridQuickStart: TfrmPivotGridQuickStart;

implementation

{$R *.dfm}

procedure TfrmPivotGridQuickStart.FormCreate(Sender: TObject);
begin
  FPivotGrid := TcxPivotGrid.Create(Self);
  FPivotGrid.Parent := Self;
  FPivotGrid.Align := alClient;
  BuildReport;
end;

procedure TfrmPivotGridQuickStart.BuildReport;
var
  AYearField, ACarNameField, AAmountField: TcxPivotGridField;
  I: Integer;
begin
  // Unbound mode: allocate records BEFORE BeginUpdate - field Values[] resolve rows, which are not
  // rebuilt while updates are locked ("RowIndex out of range" otherwise).
  FPivotGrid.DataController.RecordCount := 3;
  FPivotGrid.BeginUpdate;
  try
    AYearField := FPivotGrid.CreateField;
    AYearField.Caption := 'Year';
    AYearField.Visible := True;
    AYearField.Area := faColumn;
    AYearField.DataBinding.ValueType := 'DateTime';
    AYearField.GroupInterval := giDateYear; // Groups the (day-precision) sample values by year

    ACarNameField := FPivotGrid.CreateField;
    ACarNameField.Caption := 'Car Name';
    ACarNameField.Visible := True;
    ACarNameField.Area := faRow;
    ACarNameField.DataBinding.ValueType := 'String';

    AAmountField := FPivotGrid.CreateField;
    AAmountField.Caption := 'Payment Amount';
    AAmountField.Visible := True;
    AAmountField.Area := faData;
    AAmountField.SummaryType := stSum;
    AAmountField.DisplayFormat := '$,0.00'; // FormatFloat pattern; leave empty for the locale currency format
    AAmountField.DataBinding.ValueType := 'Currency';

    // Populate the unbound fields with sample data (3 records)
    for I := 0 to 2 do
    begin
      AYearField.Values[I] := EncodeDate(2002 + I, 1, 1);
      ACarNameField.Values[I] := 'Model ' + IntToStr(I);
      AAmountField.Values[I] := 1000 * (I + 1);
    end;
  finally
    FPivotGrid.EndUpdate;
  end;
end;

end.
