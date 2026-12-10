unit uPrincipal;

{ Exercício: validar CNPJ, inclusive o novo CNPJ alfanumérico
  - Pesos do 1º dígito: 5 4 3 2 9 8 7 6 5 4 3 2
  - Pesos do 2º dígito: 6 5 4 3 2 9 8 7 6 5 4 3 2
  - Resto = Soma mod 11. Dígito = 0 se resto < 2, senão 11 - resto.
  - Alfanumérico: as 12 primeiras posições podem ter letras. O valor de cada
    caractere é Ord(caractere) - 48 ('0'..'9' = 0..9, 'A' = 17).
    Os 2 dígitos verificadores continuam numéricos.
  Teste: 11.222.333/0001-81 = válido | 12.ABC.345/01DE-35 = válido
         11.222.333/0001-80 = inválido }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TfrmPrincipal = class(TForm)
    lblCNPJ: TLabel;
    edtCNPJ: TEdit;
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
  PESOS1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  PESOS2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  Texto, CNPJ: string;
  I, Soma, Resto, Digito1, Digito2: Integer;
  Iguais: Boolean;
begin
  // Fica com letras e números (tira ponto, barra e traço)
  Texto := UpperCase(edtCNPJ.Text);
  CNPJ := '';
  for I := 1 to Length(Texto) do
    if CharInSet(Texto[I], ['0'..'9', 'A'..'Z']) then
      CNPJ := CNPJ + Texto[I];

  if Length(CNPJ) <> 14 then
  begin
    MostrarResultado(False, 'O CNPJ precisa ter 14 caracteres.');
    Exit;
  end;

  // Os 2 dígitos verificadores são sempre números
  if not (CharInSet(CNPJ[13], ['0'..'9']) and CharInSet(CNPJ[14], ['0'..'9'])) then
  begin
    MostrarResultado(False, 'CNPJ inválido: os 2 últimos têm que ser números.');
    Exit;
  end;

  Iguais := True;
  for I := 2 to 14 do
    if CNPJ[I] <> CNPJ[1] then
      Iguais := False;
  if Iguais then
  begin
    MostrarResultado(False, 'CNPJ inválido: todos os caracteres iguais.');
    Exit;
  end;

  // 1º dígito: 12 primeiros caracteres
  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + (Ord(CNPJ[I]) - 48) * PESOS1[I];
  Resto := Soma mod 11;
  if Resto < 2 then
    Digito1 := 0
  else
    Digito1 := 11 - Resto;

  // 2º dígito: 13 primeiros caracteres (já com o 1º dígito)
  Soma := 0;
  for I := 1 to 13 do
    Soma := Soma + (Ord(CNPJ[I]) - 48) * PESOS2[I];
  Resto := Soma mod 11;
  if Resto < 2 then
    Digito2 := 0
  else
    Digito2 := 11 - Resto;

  if (Ord(CNPJ[13]) - 48 = Digito1) and (Ord(CNPJ[14]) - 48 = Digito2) then
    MostrarResultado(True, 'CNPJ válido.')
  else
    MostrarResultado(False, Format('CNPJ inválido: os dígitos deveriam ser %d%d.', [Digito1, Digito2]));
end;

end.
