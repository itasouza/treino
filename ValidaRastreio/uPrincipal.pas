unit uPrincipal;

{ Exercício: validar código de rastreio (padrão S10, usado pelos Correios)
  - Formato: 2 letras + 8 números + 1 dígito verificador + 2 letras.
    Ex.: AA473124829GB
  - Pesos dos 8 números: 8 6 4 2 3 5 9 7. Resto = Soma mod 11.
  - Dígito: resto 0 = 5 | resto 1 = 0 | senão 11 - resto.
  Teste: AA473124829GB = válido | PG123456785BR = válido
         AA473124828GB = inválido }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TfrmPrincipal = class(TForm)
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    btnValidar: TButton;
    lblResultado: TLabel;
    procedure btnValidarClick(Sender: TObject);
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

procedure TfrmPrincipal.btnValidarClick(Sender: TObject);
const
  PESOS: array[1..8] of Integer = (8, 6, 4, 2, 3, 5, 9, 7);
var
  Codigo: string;
  I, Soma, Resto, Digito: Integer;
begin
  Codigo := UpperCase(Trim(edtCodigo.Text));

  if Length(Codigo) <> 13 then
  begin
    MostrarResultado(False, 'O código precisa ter 13 caracteres.');
    Exit;
  end;

  // Posições 1, 2, 12 e 13 são letras
  if not (CharInSet(Codigo[1], ['A'..'Z']) and CharInSet(Codigo[2], ['A'..'Z']) and
          CharInSet(Codigo[12], ['A'..'Z']) and CharInSet(Codigo[13], ['A'..'Z'])) then
  begin
    MostrarResultado(False, 'Inválido: começa e termina com 2 letras.');
    Exit;
  end;

  // Posições 3 a 11 são números (8 do código + 1 dígito)
  for I := 3 to 11 do
    if not CharInSet(Codigo[I], ['0'..'9']) then
    begin
      MostrarResultado(False, 'Inválido: do 3º ao 11º caractere são números.');
      Exit;
    end;

  Soma := 0;
  for I := 1 to 8 do
    Soma := Soma + StrToInt(Codigo[I + 2]) * PESOS[I];

  Resto := Soma mod 11;
  case Resto of
    0: Digito := 5;
    1: Digito := 0;
  else
    Digito := 11 - Resto;
  end;

  if StrToInt(Codigo[11]) = Digito then
    MostrarResultado(True, 'Código de rastreio válido.')
  else
    MostrarResultado(False, Format('Inválido: o dígito deveria ser %d.', [Digito]));
end;

end.
