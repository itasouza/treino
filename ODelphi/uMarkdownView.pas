unit uMarkdownView;

{ Exibe o texto (markdown simples) no TRichEdit e separa os blocos de código
  (```linguagem ... ```) numa lista, para copiar ou salvar em arquivo. }

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.RegularExpressions, System.UITypes, Vcl.Graphics, Vcl.ComCtrls;

type
  TBlocoCodigo = class
  public
    Linguagem: string;
    Codigo: string;
    NomeSugerido: string;
  end;

  TRenderizador = class
  private
    class procedure Escrever(ARich: TRichEdit; const ATexto, AFonte: string;
      ATamanho: Integer; ACor: TColor; AEstilo: TFontStyles);
    class function ExtrairNomeIndicado(const ALinha: string): string;
    class function Extensao(const ALinguagem: string): string;
  public
    class procedure AdicionarCabecalho(ARich: TRichEdit; const ATitulo: string; ACor: TColor);
    class procedure AdicionarTextoSimples(ARich: TRichEdit; const ATexto: string; ACor: TColor);
    class procedure AdicionarMarkdown(ARich: TRichEdit; const ATexto: string;
      ABlocos: TObjectList<TBlocoCodigo>; var AUltimaUnit: string);
    class function SugerirNomeArquivo(const ALinguagem, ACodigo: string;
      AIndice: Integer; var AUltimaUnit: string): string;
  end;

const
  FONTE_TEXTO = 'Segoe UI';
  FONTE_CODIGO = 'Consolas';
  COR_CODIGO = TColor($00603000);   // azul escuro (formato BGR)
  COR_ROTULO = TColor($00707070);   // cinza

implementation

{ TRenderizador }

class procedure TRenderizador.Escrever(ARich: TRichEdit; const ATexto, AFonte: string;
  ATamanho: Integer; ACor: TColor; AEstilo: TFontStyles);
begin
  // Posição além do fim é ajustada pelo controle para o fim do texto
  ARich.SelStart := ARich.GetTextLen;
  ARich.SelLength := 0;
  ARich.SelAttributes.Name := AFonte;
  ARich.SelAttributes.Size := ATamanho;
  ARich.SelAttributes.Color := ACor;
  ARich.SelAttributes.Style := AEstilo;
  ARich.SelText := ATexto;
end;

class procedure TRenderizador.AdicionarCabecalho(ARich: TRichEdit; const ATitulo: string;
  ACor: TColor);
begin
  Escrever(ARich, sLineBreak + ATitulo + sLineBreak, FONTE_TEXTO, 10, ACor, [fsBold]);
end;

class procedure TRenderizador.AdicionarTextoSimples(ARich: TRichEdit; const ATexto: string;
  ACor: TColor);
begin
  Escrever(ARich, ATexto + sLineBreak, FONTE_TEXTO, 10, ACor, []);
end;

class function TRenderizador.ExtrairNomeIndicado(const ALinha: string): string;
var
  S: string;
  M: TMatch;
begin
  // Aceita "Arquivo: uX.pas", "**Arquivo:** `uX.pas`", "### Arquivo: uX.pas"
  S := ALinha.Replace('*', '').Replace('`', '').Replace('#', '').Trim;
  M := TRegEx.Match(S, '^(?:arquivo|file)\s*:\s*(\S+)$', [roIgnoreCase]);
  if M.Success then
    Result := M.Groups[1].Value
  else
    Result := '';
end;

class function TRenderizador.Extensao(const ALinguagem: string): string;
var
  L: string;
begin
  L := LowerCase(ALinguagem);
  if (L = 'pascal') or (L = 'delphi') or (L = 'pas') or (L = 'objectpascal') then
    Result := '.pas'
  else if L = 'dfm' then
    Result := '.dfm'
  else if L = 'sql' then
    Result := '.sql'
  else if L = 'json' then
    Result := '.json'
  else if L = 'xml' then
    Result := '.xml'
  else if L = 'ini' then
    Result := '.ini'
  else if (L = 'bat') or (L = 'cmd') or (L = 'batch') then
    Result := '.bat'
  else if (L = 'powershell') or (L = 'ps1') then
    Result := '.ps1'
  else if (L = 'markdown') or (L = 'md') then
    Result := '.md'
  else
    Result := '.txt';
end;

class function TRenderizador.SugerirNomeArquivo(const ALinguagem, ACodigo: string;
  AIndice: Integer; var AUltimaUnit: string): string;
var
  M: TMatch;
  Tipo: string;
begin
  M := TRegEx.Match(ACodigo, '^\s*(unit|program|library|package)\s+([\w\.]+)\s*;',
    [roIgnoreCase, roMultiLine]);
  if M.Success then
  begin
    Tipo := LowerCase(M.Groups[1].Value);
    if Tipo = 'unit' then
    begin
      AUltimaUnit := M.Groups[2].Value;
      Exit(AUltimaUnit + '.pas');
    end
    else if Tipo = 'package' then
      Exit(M.Groups[2].Value + '.dpk')
    else
      Exit(M.Groups[2].Value + '.dpr');
  end;

  if SameText(ALinguagem, 'dfm') or
     TRegEx.IsMatch(ACodigo, '^\s*(object|inherited)\s+\w+\s*:\s*T\w+', [roIgnoreCase]) then
  begin
    if AUltimaUnit <> '' then
      Exit(AUltimaUnit + '.dfm')
    else
      Exit('Form' + AIndice.ToString + '.dfm');
  end;

  Result := 'codigo' + AIndice.ToString + Extensao(ALinguagem);
end;

class procedure TRenderizador.AdicionarMarkdown(ARich: TRichEdit; const ATexto: string;
  ABlocos: TObjectList<TBlocoCodigo>; var AUltimaUnit: string);
var
  Linhas: TStringList;
  Codigo: TStringBuilder;
  I: Integer;
  Linha, Aparada, Lang, NomeIndicado, Nome: string;
  DentroCodigo: Boolean;

  procedure FecharBloco;
  var
    Bloco: TBlocoCodigo;
    TextoCodigo: string;
  begin
    TextoCodigo := Codigo.ToString.TrimRight;
    Bloco := TBlocoCodigo.Create;
    Bloco.Linguagem := Lang;
    Bloco.Codigo := TextoCodigo;
    if NomeIndicado <> '' then
    begin
      Bloco.NomeSugerido := NomeIndicado;
      if SameText(ExtractFileExt(NomeIndicado), '.pas') then
        AUltimaUnit := ChangeFileExt(NomeIndicado, '');
    end
    else
      Bloco.NomeSugerido := SugerirNomeArquivo(Lang, TextoCodigo, ABlocos.Count + 1, AUltimaUnit);
    NomeIndicado := '';
    ABlocos.Add(Bloco);

    Escrever(ARich, Format('[Código %d: %s]', [ABlocos.Count, Bloco.NomeSugerido]) + sLineBreak,
      FONTE_TEXTO, 9, COR_ROTULO, [fsBold]);
    Escrever(ARich, TextoCodigo + sLineBreak, FONTE_CODIGO, 10, COR_CODIGO, []);
  end;

begin
  Linhas := TStringList.Create;
  Codigo := TStringBuilder.Create;
  try
    Linhas.Text := ATexto;
    DentroCodigo := False;
    NomeIndicado := '';
    Lang := '';

    for I := 0 to Linhas.Count - 1 do
    begin
      Linha := Linhas[I];
      Aparada := Linha.Trim;

      if Aparada.StartsWith('```') then
      begin
        if not DentroCodigo then
        begin
          DentroCodigo := True;
          Lang := LowerCase(Aparada.Substring(3).Trim);
          Codigo.Clear;
        end
        else
        begin
          DentroCodigo := False;
          FecharBloco;
        end;
        Continue;
      end;

      if DentroCodigo then
      begin
        Codigo.Append(Linha).Append(sLineBreak);
        Continue;
      end;

      Nome := ExtrairNomeIndicado(Aparada);
      if Nome <> '' then
        NomeIndicado := Nome;

      if Aparada.StartsWith('#') then
        Escrever(ARich, Aparada.TrimLeft(['#']).Trim.Replace('**', '') + sLineBreak,
          FONTE_TEXTO, 12, clBlack, [fsBold])
      else if Aparada.StartsWith('- ') or Aparada.StartsWith('* ') then
        Escrever(ARich, '   • ' + Aparada.Substring(2).Replace('**', '') + sLineBreak,
          FONTE_TEXTO, 10, clBlack, [])
      else
        Escrever(ARich, Linha.Replace('**', '') + sLineBreak, FONTE_TEXTO, 10, clBlack, []);
    end;

    // Resposta cortada no meio de um bloco: guarda o que veio
    if DentroCodigo then
      FecharBloco;
  finally
    Codigo.Free;
    Linhas.Free;
  end;
end;

end.
