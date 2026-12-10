unit uPrincipal;

{ Exercício: calcular frete e prazo
  Padrão: valor base por UF + valor por kg
    SP = 12,00 + peso x 1,50 | prazo 1 dia
    RJ = 15,00 + peso x 2,00 | prazo 3 dias
    MG = 16,00 + peso x 2,20 | prazo 3 dias
    outras = 20,00 + peso x 2,80 | prazo 5 dias
  Expresso: 60% mais caro que o padrão e metade do prazo (mínimo 1 dia).
  Peso tem que ser maior que zero.
  Teste: 7,5 kg para SP = R$ 23,25 em 1 dia (padrão) | R$ 37,20 em 1 dia (expresso) }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls;

type
  TfrmPrincipal = class(TForm)
    lblPeso: TLabel;
    edtPeso: TEdit;
    lblUF: TLabel;
    edtUF: TEdit;
    rgTipo: TRadioGroup;
    btnCalcular: TButton;
    lblValor: TLabel;
    lblPrazo: TLabel;
    procedure btnCalcularClick(Sender: TObject);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.btnCalcularClick(Sender: TObject);
var
  FS: TFormatSettings;
  Peso: Double;
  UF: string;
  Valor: Currency;
  Prazo: Integer;
begin
  lblValor.Caption := '';
  lblPrazo.Caption := '';

  FS := TFormatSettings.Create;
  FS.DecimalSeparator := ',';

  // Aceita 7,5 ou 7.5
  if not TryStrToFloat(StringReplace(Trim(edtPeso.Text), '.', ',', []), Peso, FS) or (Peso <= 0) then
  begin
    ShowMessage('Informe um peso maior que zero.');
    edtPeso.SetFocus;
    Exit;
  end;

  UF := UpperCase(Trim(edtUF.Text));
  if Length(UF) <> 2 then
  begin
    ShowMessage('Informe a UF com 2 letras.');
    edtUF.SetFocus;
    Exit;
  end;

  // Frete padrão
  if UF = 'SP' then
  begin
    Valor := 12.00 + Peso * 1.50;
    Prazo := 1;
  end
  else if UF = 'RJ' then
  begin
    Valor := 15.00 + Peso * 2.00;
    Prazo := 3;
  end
  else if UF = 'MG' then
  begin
    Valor := 16.00 + Peso * 2.20;
    Prazo := 3;
  end
  else
  begin
    Valor := 20.00 + Peso * 2.80;
    Prazo := 5;
  end;

  // Expresso: 60% mais caro e metade do prazo, nunca menos de 1 dia
  if rgTipo.ItemIndex = 1 then
  begin
    Valor := Valor * 1.6;
    Prazo := Prazo div 2;
    if Prazo < 1 then
      Prazo := 1;
  end;

  lblValor.Caption := 'Frete: ' + FormatCurr('R$ #,##0.00', Valor, FS);
  lblPrazo.Caption := Format('Prazo: %d dia(s)', [Prazo]);
end;

end.
