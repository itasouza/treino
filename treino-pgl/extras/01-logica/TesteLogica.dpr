program TesteLogica;
{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  uLogica in 'uLogica.pas';

procedure Checar(const ANome: string; AObtido, AEsperado: Boolean);
const
  RES: array[Boolean] of string = ('FALHOU', 'ok');
begin
  Writeln(Format('%-40s %s', [ANome, RES[AObtido = AEsperado]]));
end;

var
  Pesos: array of Double;
  UFs: TStringList;
  Contagem: TDictionary<string, Integer>;
  Par: TPair<string, Integer>;
  I: Integer;
begin
  ReportMemoryLeaksOnShutdown := True;

  Checar('CPF 111.444.777-35',        CPFValido('111.444.777-35'), True);
  Checar('CPF 111.444.777-36',        CPFValido('111.444.777-36'), False);
  Checar('CPF 111.111.111-11',        CPFValido('111.111.111-11'), False);
  Checar('CNPJ 11.222.333/0001-81',   CNPJValido('11.222.333/0001-81'), True);
  Checar('CNPJ 11.222.333/0001-80',   CNPJValido('11.222.333/0001-80'), False);
  Checar('CNPJ alfanum. 12.ABC.345/01DE-35', CNPJValido('12.ABC.345/01DE-35'), True);
  Checar('Rastreio AA473124829GB',    RastreioValido('AA473124829GB'), True);
  Checar('Rastreio PG123456785BR',    RastreioValido('PG123456785BR'), True);
  Checar('Rastreio AA473124828GB',    RastreioValido('AA473124828GB'), False);
  Checar('Palíndromo "Ame a ema"',    EhPalindromo('Ame a ema'), True);

  SetLength(Pesos, 5);
  Pesos[0] := 12.5; Pesos[1] := 0.75; Pesos[2] := 30; Pesos[3] := 5; Pesos[4] := 1.2;
  OrdenarPesos(Pesos);
  Write('Pesos ordenados: ');
  for I := 0 to High(Pesos) do
    Write(FloatToStr(Pesos[I]), ' ');
  Writeln;

  UFs := TStringList.Create;
  try
    UFs.CommaText := 'SP,RJ,SP,MG,SP';
    Contagem := ContarPorUF(UFs);
    try
      for Par in Contagem do
        Writeln(Par.Key, ' = ', Par.Value);
    finally
      Contagem.Free;
    end;
  finally
    UFs.Free;
  end;

  Write('Enter para sair...');
  Readln;
end.
