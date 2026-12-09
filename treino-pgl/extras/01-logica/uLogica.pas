unit uLogica;
{ Parte 1 - Soluções de lógica. Compatível com Delphi 10 Seattle. }

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections;

function SoDigitos(const ATexto: string): string;
function CPFValido(const ACPF: string): Boolean;
function CNPJValido(const ACNPJ: string): Boolean;
function RastreioValido(const ACodigo: string): Boolean;
function EhPalindromo(const ATexto: string): Boolean;
procedure OrdenarPesos(var APesos: array of Double);
function ContarPorUF(AUFs: TStrings): TDictionary<string, Integer>;

implementation

function SoDigitos(const ATexto: string): string;
var
  C: Char;
begin
  Result := '';
  for C in ATexto do
    if CharInSet(C, ['0'..'9']) then
      Result := Result + C;
end;

function TodosIguais(const S: string): Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 2 to Length(S) do
    if S[I] <> S[1] then
      Exit(False);
end;

function DigitoMod11(ASoma: Integer): Integer;
var
  Resto: Integer;
begin
  Resto := ASoma mod 11;
  if Resto < 2 then
    Result := 0
  else
    Result := 11 - Resto;
end;

function CPFValido(const ACPF: string): Boolean;
var
  CPF: string;
  I, Soma, Digito, Pos: Integer;
begin
  Result := False;
  CPF := SoDigitos(ACPF);
  if (Length(CPF) <> 11) or TodosIguais(CPF) then
    Exit;

  for Pos := 9 to 10 do                   // Pos = quantos dígitos entram na conta
  begin
    Soma := 0;
    for I := 1 to Pos do
      Soma := Soma + StrToInt(CPF[I]) * (Pos + 2 - I);   // pesos 10..2 e depois 11..2
    Digito := DigitoMod11(Soma);
    if StrToInt(CPF[Pos + 1]) <> Digito then
      Exit;
  end;
  Result := True;
end;

function CNPJValido(const ACNPJ: string): Boolean;
const
  PESOS1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  PESOS2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  CNPJ: string;
  C: Char;
  I, Soma: Integer;
begin
  Result := False;

  // Mantém letras e números (CNPJ alfanumérico), descarta a máscara
  CNPJ := '';
  for C in UpperCase(ACNPJ) do
    if CharInSet(C, ['0'..'9', 'A'..'Z']) then
      CNPJ := CNPJ + C;

  if (Length(CNPJ) <> 14) or TodosIguais(CNPJ) then
    Exit;
  if not (CharInSet(CNPJ[13], ['0'..'9']) and CharInSet(CNPJ[14], ['0'..'9'])) then
    Exit;                                 // dígitos verificadores são sempre numéricos

  // Valor de cada caractere = Ord - 48 ('0'..'9' = 0..9, 'A' = 17 ...)
  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + (Ord(CNPJ[I]) - 48) * PESOS1[I];
  if (Ord(CNPJ[13]) - 48) <> DigitoMod11(Soma) then
    Exit;

  Soma := 0;
  for I := 1 to 13 do
    Soma := Soma + (Ord(CNPJ[I]) - 48) * PESOS2[I];
  if (Ord(CNPJ[14]) - 48) <> DigitoMod11(Soma) then
    Exit;

  Result := True;
end;

function RastreioValido(const ACodigo: string): Boolean;
const
  PESOS: array[1..8] of Integer = (8, 6, 4, 2, 3, 5, 9, 7);
var
  Cod: string;
  I, Soma, Resto, Digito: Integer;
begin
  Result := False;
  Cod := UpperCase(Trim(ACodigo));
  if Length(Cod) <> 13 then
    Exit;
  if not (CharInSet(Cod[1], ['A'..'Z']) and CharInSet(Cod[2], ['A'..'Z']) and
          CharInSet(Cod[12], ['A'..'Z']) and CharInSet(Cod[13], ['A'..'Z'])) then
    Exit;
  for I := 3 to 11 do
    if not CharInSet(Cod[I], ['0'..'9']) then
      Exit;

  Soma := 0;
  for I := 1 to 8 do
    Soma := Soma + StrToInt(Cod[I + 2]) * PESOS[I];
  Resto := Soma mod 11;
  case Resto of
    0: Digito := 5;
    1: Digito := 0;
  else
    Digito := 11 - Resto;
  end;
  Result := StrToInt(Cod[11]) = Digito;
end;

function EhPalindromo(const ATexto: string): Boolean;
var
  Limpo: string;
  I, Tam: Integer;
begin
  Limpo := LowerCase(StringReplace(ATexto, ' ', '', [rfReplaceAll]));
  Tam := Length(Limpo);
  for I := 1 to Tam div 2 do
    if Limpo[I] <> Limpo[Tam - I + 1] then
      Exit(False);
  Result := True;
end;

procedure OrdenarPesos(var APesos: array of Double);
var
  I, J: Integer;
  Aux: Double;
  Trocou: Boolean;
begin
  for I := High(APesos) downto Low(APesos) + 1 do
  begin
    Trocou := False;
    for J := Low(APesos) to I - 1 do
      if APesos[J] > APesos[J + 1] then
      begin
        Aux := APesos[J];
        APesos[J] := APesos[J + 1];
        APesos[J + 1] := Aux;
        Trocou := True;
      end;
    if not Trocou then
      Break;                              // já está ordenado: para antes
  end;
end;

function ContarPorUF(AUFs: TStrings): TDictionary<string, Integer>;
var
  UF: string;
  Qtd: Integer;
begin
  Result := TDictionary<string, Integer>.Create;   // quem chama libera
  for UF in AUFs do
  begin
    if Result.TryGetValue(UF, Qtd) then
      Result[UF] := Qtd + 1
    else
      Result.Add(UF, 1);
  end;
end;

end.
