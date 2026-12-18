unit EditorsQuickStart;
// DevExpress ExpressEditors (VCL) - Quick Start (Delphi)
// Creates a TcxImageComboBox in code and populates it with four items.
// Requires: DevExpress VCL (ExpressEditors) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  cxGraphics,        // Declares TcxImageList
  cxImageComboBox;   // Declares TcxImageComboBox, TcxImageComboBoxItem, TcxImageComboBoxProperties

type
  TfrmEditorsQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FImageList: TcxImageList;
    FImageCombo: TcxImageComboBox;
    procedure BuildImageCombo;
  end;

var
  frmEditorsQuickStart: TfrmEditorsQuickStart;

implementation

{$R *.dfm}

procedure TfrmEditorsQuickStart.FormCreate(Sender: TObject);
begin
  // Add 4 glyphs before running, in code via Add/AddImage/LoadFromFile.
  FImageList := TcxImageList.Create(Self);
  FImageList.Width := 16;
  FImageList.Height := 16;

  FImageCombo := TcxImageComboBox.Create(Self);
  FImageCombo.Parent := Self;
  FImageCombo.Left := 16;
  FImageCombo.Top := 16;
  FImageCombo.Width := 200;
  BuildImageCombo;
end;

procedure TfrmEditorsQuickStart.BuildImageCombo;
var
  AItem: TcxImageComboBoxItem;
  AProperties: TcxImageComboBoxProperties;
begin
  AProperties := FImageCombo.Properties;
  AProperties.BeginUpdate;
  try
    AProperties.Images := FImageList;  // Without this, items show text but no glyph even
                                        // though ImageIndex is set below
    AItem := AProperties.Items.Add;
    AItem.ImageIndex := 0;
    AItem.Description := 'Dr';
    AItem.Value := 0;
    AItem := AProperties.Items.Add;
    AItem.ImageIndex := 1;
    AItem.Description := 'Mr';
    AItem.Value := 1;
    AItem := AProperties.Items.Add;
    AItem.ImageIndex := 2;
    AItem.Description := 'Ms';
    AItem.Value := 2;
    AItem := AProperties.Items.Add;
    AItem.ImageIndex := 3;
    AItem.Description := 'Mrs';
    AItem.Value := 3;
  finally
    AProperties.EndUpdate;
  end;
  FImageCombo.EditValue := 0; // Select the first item
end;

end.
