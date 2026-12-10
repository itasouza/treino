unit uPrincipal;

{ Exercício: contar entregas por UF
  Dada uma lista de UFs repetidas (SP, RJ, SP, MG, SP), mostrar o total
  por UF (SP=3, RJ=1, MG=1).
  Dica: TDictionary<string, Integer> (unit System.Generics.Collections). }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  System.Generics.Collections;

type
  TfrmPrincipal = class(TForm)
    lblUFs: TLabel;
    memUFs: TMemo;
    btnContar: TButton;
    lblTotais: TLabel;
    memTotais: TMemo;
    procedure btnContarClick(Sender: TObject);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.btnContarClick(Sender: TObject);
var
  Contagem: TDictionary<string, Integer>;
  Chaves: TStringList;
  UF: string;
  I, Qtd: Integer;
begin
  Contagem := TDictionary<string, Integer>.Create;
  Chaves := TStringList.Create;
  try
    for I := 0 to memUFs.Lines.Count - 1 do
    begin
      UF := UpperCase(Trim(memUFs.Lines[I]));
      if UF = '' then
        Continue;

      // Já existe: soma 1. Não existe: começa com 1
      if Contagem.TryGetValue(UF, Qtd) then
        Contagem[UF] := Qtd + 1
      else
        Contagem.Add(UF, 1);
    end;

    // O dicionário não tem ordem: copia as chaves e ordena só para exibir
    for UF in Contagem.Keys do
      Chaves.Add(UF);
    Chaves.Sort;

    memTotais.Clear;
    for I := 0 to Chaves.Count - 1 do
      memTotais.Lines.Add(Format('%s = %d', [Chaves[I], Contagem[Chaves[I]]]));
  finally
    Chaves.Free;
    Contagem.Free;
  end;
end;

end.
