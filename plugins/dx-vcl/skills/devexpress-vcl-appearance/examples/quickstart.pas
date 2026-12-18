unit ApplySkinAndPalette;

interface

uses
  System.Classes, Vcl.Forms, dxForms, dxSkinsForm, cxLookAndFeels,
  dxSkinWXI;  // Registers the 'WXI'/'WXICompact' painters; skip if <Project>.dxSettings lists it

type
  TMyForm = class(TdxForm)
    dxSkinController1: TdxSkinController;
    procedure FormCreate(Sender: TObject);  // .dfm, form object: OnCreate = FormCreate
  end;

implementation

{$R *.dfm}

procedure TMyForm.FormCreate(Sender: TObject);
begin
  dxSkinController1.BeginUpdate;
  try
    dxSkinController1.UseSkins := True;
    dxSkinController1.NativeStyle := False;
    dxSkinController1.SkinName := 'WXICompact';
    dxSkinController1.SkinPaletteName := 'Sharpness';
  finally
    dxSkinController1.EndUpdate;
  end;
end;

end.
