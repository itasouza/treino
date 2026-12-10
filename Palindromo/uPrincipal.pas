unit uPrincipal;

{ Exercício: palíndromo
  Diz se o texto é igual lido de trás para frente,
  ignorando espaços e maiúsculas/minúsculas.
  Teste: 'Ame a ema' = sim | 'Delphi' = não }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TfrmPrincipal = class(TForm)
    lblTexto: TLabel;
    edtTexto: TEdit;
    btnVerificar: TButton;
    lblResultado: TLabel;
    procedure btnVerificarClick(Sender: TObject);
  private
    procedure MostrarResultado(Ok: Boolean; const Texto: string);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.MostrarResultado(Ok: Boolean; const Texto: string);
begin
  lblResultado.Caption := Texto;
  if Ok then
    lblResultado.Font.Color := clGreen
  else
    lblResultado.Font.Color := clRed;
end;

procedure TfrmPrincipal.btnVerificarClick(Sender: TObject);
var
  Limpo: string;
  I, Tam: Integer;
begin
  // Tira os espaços e passa tudo para minúsculo
  Limpo := LowerCase(StringReplace(edtTexto.Text, ' ', '', [rfReplaceAll]));
  Tam := Length(Limpo);

  if Tam = 0 then
  begin
    MostrarResultado(False, 'Digite um texto.');
    Exit;
  end;

  // Compara o 1º com o último, o 2º com o penúltimo... até o meio
  for I := 1 to Tam div 2 do
    if Limpo[I] <> Limpo[Tam - I + 1] then
    begin
      MostrarResultado(False, 'Não é palíndromo.');
      Exit;
    end;

  MostrarResultado(True, 'É palíndromo.');
end;

end.
