unit uLayoutFixo;
{ Parte 3 - Solução: leitura de arquivo de layout fixo com validação. }

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections;

type
  TOcorrencia = record
    Linha: Integer;
    CodigoRastreio: string;
    Codigo: string;
    DataHora: TDateTime;
    Observacao: string;
  end;

  TResultadoImportacao = class
  public
    Ocorrencias: TList<TOcorrencia>;
    Erros: TStringList;
    CNPJTransportadora: string;
    constructor Create;
    destructor Destroy; override;
  end;

function LerOcorrencias(const AArquivo: string): TResultadoImportacao;

implementation

uses
  uLogica;   // RastreioValido (Parte 1)

constructor TResultadoImportacao.Create;
begin
  inherited Create;
  Ocorrencias := TList<TOcorrencia>.Create;
  Erros := TStringList.Create;
end;

destructor TResultadoImportacao.Destroy;
begin
  Erros.Free;
  Ocorrencias.Free;
  inherited;
end;

{ Converte AAAAMMDD + HHMM em TDateTime; False se for inválido }
function TentarDataHora(const AData, AHora: string; out ADataHora: TDateTime): Boolean;
var
  Ano, Mes, Dia, Hora, Min: Integer;
  D, T: TDateTime;
begin
  Result :=
    TryStrToInt(Copy(AData, 1, 4), Ano) and
    TryStrToInt(Copy(AData, 5, 2), Mes) and
    TryStrToInt(Copy(AData, 7, 2), Dia) and
    TryStrToInt(Copy(AHora, 1, 2), Hora) and
    TryStrToInt(Copy(AHora, 3, 2), Min) and
    TryEncodeDate(Ano, Mes, Dia, D) and
    TryEncodeTime(Hora, Min, 0, 0, T);
  if Result then
    ADataHora := D + T;
end;

function LerOcorrencias(const AArquivo: string): TResultadoImportacao;
var
  Linhas: TStringList;
  I, QtdRodape, Qtd100: Integer;
  Linha, Tipo: string;
  Oc: TOcorrencia;
  TemRodape: Boolean;
begin
  Result := TResultadoImportacao.Create;
  Linhas := TStringList.Create;
  try
    try
      Linhas.LoadFromFile(AArquivo);
      if (Linhas.Count = 0) or (Copy(Linhas[0], 1, 3) <> '000') then
        raise Exception.Create('Arquivo sem cabeçalho 000.');
      Result.CNPJTransportadora := Copy(Linhas[0], 4, 14);

      Qtd100 := 0;
      QtdRodape := -1;
      TemRodape := False;

      for I := 1 to Linhas.Count - 1 do
      begin
        Linha := Linhas[I];
        if Trim(Linha) = '' then
          Continue;
        Tipo := Copy(Linha, 1, 3);

        if Tipo = '100' then
        begin
          Inc(Qtd100);
          Oc.Linha := I + 1;
          Oc.CodigoRastreio := Copy(Linha, 4, 13);
          Oc.Codigo := Copy(Linha, 17, 2);
          Oc.Observacao := TrimRight(Copy(Linha, 31, 30));

          if not RastreioValido(Oc.CodigoRastreio) then
            Result.Erros.Add(Format('Linha %d: código de rastreio inválido (%s)', [Oc.Linha, Oc.CodigoRastreio]))
          else if not TentarDataHora(Copy(Linha, 19, 8), Copy(Linha, 27, 4), Oc.DataHora) then
            Result.Erros.Add(Format('Linha %d: data ou hora inválida', [Oc.Linha]))
          else
            Result.Ocorrencias.Add(Oc);
        end
        else if Tipo = '999' then
        begin
          TemRodape := True;
          if not TryStrToInt(Copy(Linha, 4, 6), QtdRodape) then
            Result.Erros.Add(Format('Linha %d: quantidade do rodapé inválida', [I + 1]));
        end
        else
          Result.Erros.Add(Format('Linha %d: tipo de registro desconhecido (%s)', [I + 1, Tipo]));
      end;

      if not TemRodape then
        Result.Erros.Add('Arquivo sem rodapé 999.')
      else if QtdRodape <> Qtd100 then
        Result.Erros.Add(Format('Rodapé informa %d ocorrências, mas o arquivo tem %d.', [QtdRodape, Qtd100]));
    except
      Result.Free;      // não devolve objeto pela metade
      raise;
    end;
  finally
    Linhas.Free;
  end;
end;

end.
