unit LayoutQuickStart;
// DevExpress ExpressLayoutControl (VCL) - Quick Start (Delphi)
// Builds a captioned "Order" layout in code with three editors, a separator,
// and an empty-space spacer.
// Requires: DevExpress VCL (ExpressLayoutControl + ExpressEditors) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, System.DateUtils, Vcl.Controls, Vcl.Forms,
  dxLayoutControl, dxLayoutContainer,   // layout control + containers
  cxCalendar, cxCurrencyEdit, cxSpinEdit; // editors hosted in the layout

type
  TfrmLayoutQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FLayoutControl: TdxLayoutControl;
    procedure BuildLayout;
  end;

var
  frmLayoutQuickStart: TfrmLayoutQuickStart;

implementation

{$R *.dfm}

procedure TfrmLayoutQuickStart.FormCreate(Sender: TObject);
begin
  AutoSize := True;  // The form adopts the layout's size
  FLayoutControl := TdxLayoutControl.Create(Self);
  FLayoutControl.Parent := Self;
  BuildLayout;
end;

procedure TfrmLayoutQuickStart.BuildLayout;
var
  ALayoutGroup: TdxLayoutGroup;
  ALayoutItem: TdxLayoutItem;
  ACalendar: TcxDateEdit;
  ACurrencyEdit: TcxCurrencyEdit;
  ASpinEdit: TcxSpinEdit;
begin
  FLayoutControl.BeginUpdate;
  try
    FLayoutControl.AutoSize := True;
    ALayoutGroup := FLayoutControl.Items.CreateGroup;
    ALayoutGroup.CaptionOptions.Text := 'Order';

    ACalendar := TcxDateEdit.Create(Self);
    ACalendar.Properties.Kind := ckDate;
    ACalendar.EditValue := Today;
    ALayoutItem := ALayoutGroup.CreateItemForControl(ACalendar);
    ALayoutItem.CaptionOptions.Text := 'Purchase Date: ';

    ACurrencyEdit := TcxCurrencyEdit.Create(Self);
    ACurrencyEdit.Value := 0;
    ALayoutItem := ALayoutGroup.CreateItemForControl(ACurrencyEdit);
    ALayoutItem.CaptionOptions.Text := 'Price: ';

    ASpinEdit := TcxSpinEdit.Create(Self);
    ALayoutItem := ALayoutGroup.CreateItemForControl(ASpinEdit);
    ALayoutItem.CaptionOptions.Text := 'Quantity: ';

    ALayoutGroup.CreateItem(TdxLayoutSeparatorItem);
    (ALayoutGroup.CreateItem(TdxLayoutEmptySpaceItem) as TdxLayoutEmptySpaceItem).Height := 20;

    ACurrencyEdit := TcxCurrencyEdit.Create(Self);
    ACurrencyEdit.Properties.ReadOnly := True;
    ACurrencyEdit.Value := 0;
    ALayoutItem := ALayoutGroup.CreateItemForControl(ACurrencyEdit);
    ALayoutItem.CaptionOptions.Text := 'Payment Amount: ';
  finally
    FLayoutControl.EndUpdate;
  end;
end;

end.
