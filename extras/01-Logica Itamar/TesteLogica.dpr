program TesteLogica;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  uLogica in 'uLogica.pas';

var
  Total: Integer = 0;
  Falhas: Integer = 0;

procedure Checar(const ADescricao: string; AObtido, AEsperado: Boolean);
begin
  Inc(Total);
  if AObtido = AEsperado then
    Writeln('[OK]     ', ADescricao)
  else
  begin
    Inc(Falhas);
    Writeln('[FALHOU] ', ADescricao, ' -> obtido ', BoolToStr(AObtido, True),
      ', esperado ', BoolToStr(AEsperado, True));
  end;
end;

procedure TestarCPF;
begin
  Writeln('--- 1. CPF ---');
  Checar('CPF 111.444.777-35', CPFValido('111.444.777-35'), True);
  Checar('CPF 11144477735', CPFValido('11144477735'), True);
  Checar('CPF 111.444.777-36', CPFValido('111.444.777-36'), False);
  Checar('CPF 111.111.111-11 (repetido)', CPFValido('111.111.111-11'), False);
  Checar('CPF curto', CPFValido('1114447773'), False);
  Checar('CPF com letra', CPFValido('111.444.77A-35'), False);
  Checar('CPF vazio', CPFValido(''), False);
end;

procedure TestarCNPJ;
begin
  Writeln('--- 2. CNPJ ---');
  Checar('CNPJ 11.222.333/0001-81', CNPJValido('11.222.333/0001-81'), True);
  Checar('CNPJ 11222333000181', CNPJValido('11222333000181'), True);
  Checar('CNPJ alfanumérico 12.ABC.345/01DE-35', CNPJValido('12.ABC.345/01DE-35'), True);
  Checar('CNPJ alfanumérico minúsculo', CNPJValido('12.abc.345/01de-35'), True);
  Checar('CNPJ 11.222.333/0001-80', CNPJValido('11.222.333/0001-80'), False);
  Checar('CNPJ 00.000.000/0000-00 (repetido)', CNPJValido('00.000.000/0000-00'), False);
  Checar('CNPJ com letra no DV', CNPJValido('12.ABC.345/01DE-3A'), False);
end;

procedure TestarRastreio;
begin
  Writeln('--- 3. Rastreio S10 ---');
  Checar('AA473124829GB', RastreioValido('AA473124829GB'), True);
  Checar('PG123456785BR', RastreioValido('PG123456785BR'), True);
  Checar('pg123456785br (minúsculo)', RastreioValido('pg123456785br'), True);
  Checar('AA473124828GB', RastreioValido('AA473124828GB'), False);
  Checar('A1473124829GB (formato)', RastreioValido('A1473124829GB'), False);
  Checar('AA47312482GB (curto)', RastreioValido('AA47312482GB'), False);
end;

procedure TestarPalindromo;
begin
  Writeln('--- 4. Palíndromo ---');
  Checar('Ame a ema', EhPalindromo('Ame a ema'), True);
  Checar('Arara', EhPalindromo('Arara'), True);
  Checar('Delphi', EhPalindromo('Delphi'), False);
  Checar('Vazio', EhPalindromo(''), False);
end;

function EstaOrdenado(const AValores: TArray<Double>): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 1 to High(AValores) do
    if AValores[I - 1] > AValores[I] then
      Exit(False);
end;

procedure TestarOrdenacao;
var
  Pesos, Vazio, Unico: TArray<Double>;
  Peso: Double;
  Linha: string;
begin
  Writeln('--- 5. Bubble sort ---');
  Pesos := [3.5, 1.2, 10.0, 0.5, 7.25, 1.2];
  OrdenarPesos(Pesos);

  Linha := '';
  for Peso in Pesos do
    Linha := Linha + FormatFloat('0.00', Peso) + ' ';
  Writeln('Resultado: ', Linha);

  Checar('Pesos ordenados', EstaOrdenado(Pesos), True);

  Vazio := [];
  OrdenarPesos(Vazio);
  Checar('Array vazio não quebra', Length(Vazio) = 0, True);

  Unico := [42.0];
  OrdenarPesos(Unico);
  Checar('Array com 1 elemento', Unico[0] = 42.0, True);
end;

procedure TestarContagemUF;
var
  Lista, Vistos: TStringList;
  Contagem: TDictionary<string, Integer>;
  UF, Saida: string;
begin
  Writeln('--- 6. Entregas por UF ---');
  Lista := TStringList.Create;
  Vistos := TStringList.Create;
  try
    Lista.CommaText := 'SP,RJ,SP,MG,SP';

    Contagem := ContarEntregasPorUF(Lista);
    try
      // Imprime na ordem da primeira ocorrência (o dicionário não garante ordem)
      Saida := '';
      for UF in Lista do
        if Vistos.IndexOf(UF) < 0 then
        begin
          Vistos.Add(UF);
          if Saida <> '' then
            Saida := Saida + ', ';
          Saida := Saida + UF + '=' + Contagem[UF].ToString;
        end;
      Writeln('Resultado: ', Saida);

      Checar('SP = 3', Contagem['SP'] = 3, True);
      Checar('RJ = 1', Contagem['RJ'] = 1, True);
      Checar('MG = 1', Contagem['MG'] = 1, True);
      Checar('3 UFs distintas', Contagem.Count = 3, True);
    finally
      Contagem.Free;
    end;
  finally
    Vistos.Free;
    Lista.Free;
  end;
end;

begin
  try
    TestarCPF;
    TestarCNPJ;
    TestarRastreio;
    TestarPalindromo;
    TestarOrdenacao;
    TestarContagemUF;

    Writeln;
    Writeln(Format('Total: %d testes, %d falha(s).', [Total, Falhas]));
    if Falhas > 0 then
      ExitCode := 1;
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;

  Writeln('Pressione Enter para sair...');
  Readln;
end.