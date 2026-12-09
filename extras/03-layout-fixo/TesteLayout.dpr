program TesteLayout;
{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  uLogica in '..\01-logica\uLogica.pas',
  uLayoutFixo in 'uLayoutFixo.pas';

var
  R: TResultadoImportacao;
  Oc: TOcorrencia;
  Erro: string;
begin
  ReportMemoryLeaksOnShutdown := True;
  R := LerOcorrencias('ocorrencias.txt');
  try
    Writeln('Transportadora: ', R.CNPJTransportadora);
    Writeln('Ocorrências válidas: ', R.Ocorrencias.Count);
    for Oc in R.Ocorrencias do
      Writeln(Format('  %s  %s  %s  %s',
        [Oc.CodigoRastreio, Oc.Codigo, FormatDateTime('dd/mm/yyyy hh:nn', Oc.DataHora), Oc.Observacao]));
    Writeln('Erros: ', R.Erros.Count);
    for Erro in R.Erros do
      Writeln('  ', Erro);
  finally
    R.Free;
  end;
  Write('Enter para sair...');
  Readln;
end.
