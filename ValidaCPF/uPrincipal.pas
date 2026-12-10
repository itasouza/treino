unit uPrincipal;

{ Exercício: validar CPF
  - Aceita com ou sem máscara (111.444.777-35 ou 11144477735).
  - Todos os dígitos iguais (111.111.111-11) é inválido.
  - 1º dígito: 9 primeiros números x pesos 10, 9 ... 2. Resto = Soma mod 11.
    Dígito = 0 se resto < 2, senão 11 - resto.
  - 2º dígito: o mesmo com os 10 primeiros números e pesos 11, 10 ... 2.
  Teste: 111.444.777-35 = válido | 111.444.777-36 = inválido }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TfrmPrincipal = class(TForm)
    lblCPF: TLabel;
    edtCPF: TEdit;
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
var
  Texto, CPF: string;
  I, Qtd, Soma, Resto, Digito: Integer;
  Iguais: Boolean;
begin
  // Fica só com os números (tira pontos e traço)
  Texto := edtCPF.Text;
  CPF := '';
  for I := 1 to Length(Texto) do
    if CharInSet(Texto[I], ['0'..'9']) then
      CPF := CPF + Texto[I];

  if Length(CPF) <> 11 then
  begin
    MostrarResultado(False, 'O CPF precisa ter 11 números.');
    Exit;
  end;

  // 111.111.111-11 passa na conta, mas não é CPF válido
  Iguais := True;
  for I := 2 to 11 do
    if CPF[I] <> CPF[1] then
      Iguais := False;
  if Iguais then
  begin
    MostrarResultado(False, 'CPF inválido: todos os dígitos iguais.');
    Exit;
  end;

  // Qtd = quantos números entram na conta: 9 para o 1º dígito, 10 para o 2º
  for Qtd := 9 to 10 do
  begin
    Soma := 0;
    for I := 1 to Qtd do
      Soma := Soma + StrToInt(CPF[I]) * (Qtd + 2 - I);   // pesos 10..2 e depois 11..2

    Resto := Soma mod 11;
    if Resto < 2 then
      Digito := 0
    else
      Digito := 11 - Resto;

    if StrToInt(CPF[Qtd + 1]) <> Digito then
    begin
      MostrarResultado(False, Format('CPF inválido: o %dº dígito deveria ser %d.', [Qtd - 8, Digito]));
      Exit;
    end;
  end;

  MostrarResultado(True, 'CPF válido.');
end;

end.
