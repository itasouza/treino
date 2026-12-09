unit uImportacaoCSV;
{ Exercício 5 - Importação em massa de planilha (CSV) para o banco usando
  Array DML do FireDAC: um único round-trip por lote, dentro de transação.
  Formato esperado (com cabeçalho):
  PedidoId;CodigoRastreio;CEP;UF;PesoKg }

interface

uses
  System.SysUtils, System.Classes, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB;

function ImportarEntregasCSV(AConexao: TFDConnection; const AArquivo: string): Integer;

implementation

function ImportarEntregasCSV(AConexao: TFDConnection; const AArquivo: string): Integer;
const
  TAM_LOTE = 500;
var
  Linhas, Campos: TStringList;
  Q: TFDQuery;
  I, Pos: Integer;
  FS: TFormatSettings;

  procedure GravarLote(AQtd: Integer);
  begin
    if AQtd > 0 then
      Q.Execute(AQtd, 0);            // envia AQtd linhas de uma vez
  end;

begin
  Result := 0;
  FS := TFormatSettings.Create;
  FS.DecimalSeparator := ',';        // planilha brasileira

  Linhas := TStringList.Create;
  Campos := TStringList.Create;
  Q := TFDQuery.Create(nil);
  try
    Linhas.LoadFromFile(AArquivo, TEncoding.UTF8);
    Campos.StrictDelimiter := True;
    Campos.Delimiter := ';';

    Q.Connection := AConexao;
    Q.SQL.Text :=
      'INSERT INTO dbo.Entrega (PedidoId, CodigoRastreio, CEPDestino, UFDestino, PesoKg) ' +
      'VALUES (:PedidoId, :Codigo, :CEP, :UF, :Peso)';
    Q.Params.ArraySize := TAM_LOTE;

    AConexao.StartTransaction;
    try
      Pos := 0;
      for I := 1 to Linhas.Count - 1 do          // linha 0 = cabeçalho
      begin
        if Trim(Linhas[I]) = '' then
          Continue;
        Campos.DelimitedText := Linhas[I];
        if Campos.Count < 5 then
          raise Exception.CreateFmt('Linha %d com colunas faltando: %s', [I + 1, Linhas[I]]);

        Q.ParamByName('PedidoId').AsIntegers[Pos] := StrToInt(Campos[0]);
        Q.ParamByName('Codigo').AsStrings[Pos]    := Trim(Campos[1]);
        Q.ParamByName('CEP').AsStrings[Pos]       := StringReplace(Campos[2], '-', '', [rfReplaceAll]);
        Q.ParamByName('UF').AsStrings[Pos]        := UpperCase(Trim(Campos[3]));
        Q.ParamByName('Peso').AsFloats[Pos]       := StrToFloat(Campos[4], FS);
        Inc(Pos);
        Inc(Result);

        if Pos = TAM_LOTE then
        begin
          GravarLote(Pos);
          Pos := 0;
        end;
      end;
      GravarLote(Pos);
      AConexao.Commit;
    except
      AConexao.Rollback;            // erro em qualquer linha desfaz a importação inteira
      raise;
    end;
  finally
    Q.Free;
    Campos.Free;
    Linhas.Free;
  end;
end;

end.
