unit uLogica;

interface

uses
  System.SysUtils, System.Classes, System.Character, System.Generics.Collections;

function CPFValido(const ACPF: string): Boolean;
function CNPJValido(const ACNPJ: string): Boolean;
function RastreioValido(const ACodigo: string): Boolean;
function EhPalindromo(const ATexto: string): Boolean;
procedure OrdenarPesos(var APesos: array of Double);

// Quem chama é responsável por liberar o dicionário retornado (Free).
function ContarEntregasPorUF(AUFs: TStrings): TDictionary<string, Integer>;

implementation

{ ---------- Auxiliares ---------- }

// Remove apenas caracteres de máscara. Qualquer outro caractere inválido
// permanece e será rejeitado na validação.
function RemoverMascara(const AValor: string): string;
var
  C: Char;
begin
  Result := '';
  for C in AValor do
    if not CharInSet(C, ['.', '-', '/', ' ']) then
      Result := Result + C;
end;

function TodosIguais(const AValor: string): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 2 to Length(AValor) do
    if AValor[I] <> AValor[1] then
      Exit(False);
end;

// Regra módulo 11 usada por CPF e CNPJ: resto < 2 -> 0, senão 11 - resto.
// Usa os primeiros N valores, onde N = quantidade de pesos.
function DigitoMod11(const AValores: array of Integer;
  const APesos: array of Integer): Integer;
var
  I, Soma, Resto: Integer;
begin
  Soma := 0;
  for I := 0 to High(APesos) do
    Soma := Soma + AValores[I] * APesos[I];

  Resto := Soma mod 11;
  if Resto < 2 then
    Result := 0
  else
    Result := 11 - Resto;
end;

{ ---------- 1. CPF ---------- }

function CPFValido(const ACPF: string): Boolean;
var
  S: string;
  Valores: array[0..10] of Integer;
  I: Integer;
begin
  Result := False;

  S := RemoverMascara(Trim(ACPF));
  if Length(S) <> 11 then
    Exit;

  for I := 1 to 11 do
  begin
    if not CharInSet(S[I], ['0'..'9']) then
      Exit;
    Valores[I - 1] := Ord(S[I]) - Ord('0');
  end;

  if TodosIguais(S) then
    Exit;

  if DigitoMod11(Valores, [10, 9, 8, 7, 6, 5, 4, 3, 2]) <> Valores[9] then
    Exit;

  Result := DigitoMod11(Valores, [11, 10, 9, 8, 7, 6, 5, 4, 3, 2]) = Valores[10];
end;

{ ---------- 2. CNPJ (numérico e alfanumérico) ---------- }

function CNPJValido(const ACNPJ: string): Boolean;
var
  S: string;
  Valores: array[0..13] of Integer;
  I: Integer;
begin
  Result := False;

  S := UpperCase(RemoverMascara(Trim(ACNPJ)));
  if Length(S) <> 14 then
    Exit;

  // 12 primeiras posições: dígitos ou letras A..Z
  for I := 1 to 12 do
    if not CharInSet(S[I], ['0'..'9', 'A'..'Z']) then
      Exit;

  // 2 dígitos verificadores: sempre numéricos
  for I := 13 to 14 do
    if not CharInSet(S[I], ['0'..'9']) then
      Exit;

  if TodosIguais(S) then
    Exit;

  // Ord(C) - 48: '0'..'9' -> 0..9, 'A' -> 17, 'B' -> 18 ...
  for I := 1 to 14 do
    Valores[I - 1] := Ord(S[I]) - 48;

  if DigitoMod11(Valores, [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]) <> Valores[12] then
    Exit;

  Result := DigitoMod11(Valores, [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]) = Valores[13];
end;

{ ---------- 3. Rastreio S10 ---------- }

function RastreioValido(const ACodigo: string): Boolean;
const
  PESOS: array[0..7] of Integer = (8, 6, 4, 2, 3, 5, 9, 7);
var
  S: string;
  I, Soma, Resto, DV: Integer;
begin
  Result := False;

  S := UpperCase(Trim(ACodigo));
  if Length(S) <> 13 then
    Exit;

  // Formato: LL 99999999 9 LL
  if not (CharInSet(S[1], ['A'..'Z']) and CharInSet(S[2], ['A'..'Z']) and
          CharInSet(S[12], ['A'..'Z']) and CharInSet(S[13], ['A'..'Z'])) then
    Exit;

  for I := 3 to 11 do
    if not CharInSet(S[I], ['0'..'9']) then
      Exit;

  Soma := 0;
  for I := 0 to 7 do
    Soma := Soma + (Ord(S[I + 3]) - Ord('0')) * PESOS[I];

  Resto := Soma mod 11;
  case Resto of
    0: DV := 5;
    1: DV := 0;
  else
    DV := 11 - Resto;
  end;

  Result := DV = Ord(S[11]) - Ord('0');
end;

{ ---------- 4. Palíndromo ---------- }

function EhPalindromo(const ATexto: string): Boolean;
var
  S: string;
  C: Char;
  I, J: Integer;
begin
  S := '';
  for C in AnsiLowerCase(ATexto) do
    if not C.IsWhiteSpace then
      S := S + C;

  // Texto vazio (ou só espaços) não é considerado palíndromo
  if S = '' then
    Exit(False);

  I := 1;
  J := Length(S);
  while I < J do
  begin
    if S[I] <> S[J] then
      Exit(False);
    Inc(I);
    Dec(J);
  end;

  Result := True;
end;

{ ---------- 5. Bubble sort ---------- }

procedure OrdenarPesos(var APesos: array of Double);
var
  I, J: Integer;
  Temp: Double;
  Trocou: Boolean;
begin
  // A cada passada o maior elemento "borbulha" para o fim
  for I := High(APesos) downto 1 do
  begin
    Trocou := False;
    for J := 0 to I - 1 do
      if APesos[J] > APesos[J + 1] then
      begin
        Temp := APesos[J];
        APesos[J] := APesos[J + 1];
        APesos[J + 1] := Temp;
        Trocou := True;
      end;

    // Nenhuma troca: já está ordenado (melhor caso O(n))
    if not Trocou then
      Break;
  end;
end;

{ ---------- 6. Contagem por UF ---------- }

function ContarEntregasPorUF(AUFs: TStrings): TDictionary<string, Integer>;
var
  Linha, UF: string;
  Qtd: Integer;
begin
  Result := TDictionary<string, Integer>.Create;
  try
    for Linha in AUFs do
    begin
      UF := UpperCase(Trim(Linha));
      if UF = '' then
        Continue;

      if Result.TryGetValue(UF, Qtd) then
        Result[UF] := Qtd + 1
      else
        Result.Add(UF, 1);
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.