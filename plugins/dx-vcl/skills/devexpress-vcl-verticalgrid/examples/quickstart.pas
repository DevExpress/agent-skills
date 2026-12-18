unit VerticalGridQuickStart;

{
  DevExpress ExpressVerticalGrid (VCL) - Quick Start (Delphi)

  Demonstrates:
    - An unbound TcxVerticalGrid populated entirely in code
    - A category row with nested editor rows (tree-like row structure)
    - Assigning a specific in-place editor (TcxSpinEditProperties) to a row
    - Reading/writing a cell value in unbound mode via Properties.Value
    - Exporting the grid to XLSX

  Required units: cxStyles, cxGraphics, cxEdit, cxSpinEdit, cxControls,
  cxInplaceContainer, cxVGrid, cxExportVGLink, cxDataStorage.

  Declare a TcxVerticalGrid named "cxVerticalGrid1" in the form's .dfm and
  add OnCreate = FormCreate to the form's .dfm block (TForm1.FormCreate below).
}

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, cxStyles, cxGraphics, cxEdit, cxSpinEdit, cxControls,
  cxInplaceContainer, cxVGrid, cxExportVGLink, cxDataStorage;

type
  TForm1 = class(TForm)
    cxVerticalGrid1: TcxVerticalGrid;
    procedure FormCreate(Sender: TObject);
  private
    FGeneralCategory: TcxCategoryRow;
    FNameRow: TcxEditorRow;
    FHPRow: TcxEditorRow;
    procedure BuildRows;
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.BuildRows;
begin
  // Top-level category row groups the two editor rows below it
  FGeneralCategory := cxVerticalGrid1.Add(TcxCategoryRow) as TcxCategoryRow;
  FGeneralCategory.Properties.Caption := 'General';
  FGeneralCategory.Expanded := True;

  // Plain string row, added as a child of the category
  FNameRow := cxVerticalGrid1.AddChild(FGeneralCategory, TcxEditorRow) as TcxEditorRow;
  FNameRow.Properties.Caption := 'Name';
  FNameRow.Properties.DataBinding.ValueTypeClass := TcxStringValueType;
  FNameRow.Properties.Value := 'Sample Car';

  // Numeric row with an explicit spin-edit in-place editor
  FHPRow := cxVerticalGrid1.AddChild(FGeneralCategory, TcxEditorRow) as TcxEditorRow;
  FHPRow.Properties.Caption := 'HP';
  FHPRow.Properties.DataBinding.ValueTypeClass := TcxIntegerValueType;
  FHPRow.Properties.EditPropertiesClass := TcxSpinEditProperties;
  TcxSpinEditProperties(FHPRow.Properties.EditProperties).MinValue := 0;
  TcxSpinEditProperties(FHPRow.Properties.EditProperties).MaxValue := 2000;
  FHPRow.Properties.Value := 310;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  BuildRows;

  // Read/write a cell value directly (unbound mode)
  if FHPRow.Properties.Value > 300 then
    FNameRow.Properties.Value := FNameRow.Properties.Value + ' (High Performance)';

  // Export the populated grid to XLSX
  cxExportVGToXLSX('VerticalGridQuickStart.xlsx', cxVerticalGrid1);
end;

end.
