unit uPrincipal;

{ Exercício: ordenar sem Sort (bubble sort)
  Digite um peso por linha e ordene do menor para o maior sem usar Sort.
  Pergunta que costuma vir depois:
  - Complexidade do bubble sort? O(n²).
  - E o TList.Sort? QuickSort, O(n log n) em média. }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TfrmPrincipal = class(TForm)
    lblPesos: TLabel;
    memPesos: TMemo;
    btnOrdenar: TButton;
    lblOrdenados: TLabel;
    memOrdenados: TMemo;
    lblResultado: TLabel;
    procedure btnOrdenarClick(Sender: TObject);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.btnOrdenarClick(Sender: TObject);
var
  Pesos: array of Double;
  FS: TFormatSettings;
  Linha: string;
  I, J, Qtd, Trocas: Integer;
  Aux: Double;
  Trocou: Boolean;
begin
  FS := TFormatSettings.Create;
  FS.DecimalSeparator := ',';

  // Lê o memo para o array (aceita 1,5 ou 1.5 e pula linha vazia)
  SetLength(Pesos, memPesos.Lines.Count);
  Qtd := 0;
  for I := 0 to memPesos.Lines.Count - 1 do
  begin
    Linha := StringReplace(Trim(memPesos.Lines[I]), '.', ',', []);
    if Linha = '' then
      Continue;
    if not TryStrToFloat(Linha, Pesos[Qtd], FS) then
    begin
      ShowMessage(Format('Linha %d não é um número: %s', [I + 1, memPesos.Lines[I]]));
      Exit;
    end;
    Inc(Qtd);
  end;
  SetLength(Pesos, Qtd);

  // Bubble sort: a cada volta o maior "sobe" para o fim
  Trocas := 0;
  for I := High(Pesos) downto 1 do
  begin
    Trocou := False;
    for J := 0 to I - 1 do
      if Pesos[J] > Pesos[J + 1] then
      begin
        Aux := Pesos[J];
        Pesos[J] := Pesos[J + 1];
        Pesos[J + 1] := Aux;
        Trocou := True;
        Inc(Trocas);
      end;
    if not Trocou then
      Break;                       // nenhuma troca: já está ordenado
  end;

  memOrdenados.Lines.BeginUpdate;
  try
    memOrdenados.Clear;
    for I := 0 to High(Pesos) do
      memOrdenados.Lines.Add(FormatFloat('0.000', Pesos[I], FS));
  finally
    memOrdenados.Lines.EndUpdate;
  end;

  lblResultado.Caption := Format('%d pesos ordenados com %d trocas.', [Qtd, Trocas]);
end;

end.
