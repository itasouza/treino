unit uConfig;

{ Configuração do ODelphi.
  Os dados ficam EMBUTIDOS no executável, como constantes da unit
  uDadosEmbutidos.pas (configuração, persona e chave embaralhada).
  Assim basta o ODelphi.exe para usar, sem pedir nada.

  Se existir config.ini ou sistema.txt na pasta do exe, eles valem no lugar
  do que está embutido (cada valor presente no config.ini substitui o embutido).

  A chave da API é procurada nesta ordem:
    1) variável de ambiente ODELPHI_API_KEY
    2) variável de ambiente ANTHROPIC_API_KEY
    3) config.ini ao lado do exe, seção [API], "Chave" (se preenchida)
    4) chave embutida

  Para atualizar o que vai embutido (ex.: trocar a chave):
    edite config.ini e sistema.txt ao lado do exe, rode
    ODelphi.exe /gerardados   (regrava a uDadosEmbutidos.pas)
    e faça o Build. }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.IniFiles, System.IOUtils, System.Math,
  uDadosEmbutidos;

type
  TAppConfig = class
  private
    FPasta: string;
    FIniEmbutido: TMemIniFile;
    FIniExterno: TMemIniFile;
    function ArquivoIni: string;
    function ArquivoSistema: string;
    function LerTexto(const ASecao, ANome, APadrao: string): string;
    function LerInteiro(const ASecao, ANome: string; APadrao: Integer): Integer;
    function LerLogico(const ASecao, ANome: string; APadrao: Boolean): Boolean;
    class function Embaralhar(const ADados: TBytes): TBytes;
    class function LiteralPascal(const ATexto: string): string;
  public
    ChaveApi: string;
    OrigemChave: string;
    UrlApi: string;
    Modelo: string;
    MaxTokens: Integer;
    Esforco: string;
    UsarFallback: Boolean;
    TimeoutSegundos: Integer;
    NomeAssistente: string;
    PromptSistema: string;
    constructor Create;
    destructor Destroy; override;
    procedure Carregar;
    procedure SalvarChave(const AChave: string);
    // Regrava a uDadosEmbutidos.pas a partir do config.ini e sistema.txt
    class procedure GerarUnitDados(const APasta: string);
    // Trata "ODelphi.exe /gerardados". Devolve True se tratou (o app não abre)
    class function TratarGerarDados: Boolean;
    property Pasta: string read FPasta;
  end;

implementation

const
  SECAO_API = 'API';
  SECAO_APP = 'App';

  // Embaralhamento simples (XOR): evita a chave em texto puro no exe.
  // Não é criptografia forte: quem tiver o exe consegue recuperar a chave.
  MASCARA: array[0..15] of Byte =
    ($5A, $C3, $17, $9E, $42, $B8, $6D, $F1, $08, $A4, $3C, $E7, $91, $2B, $D6, $74);

{ TAppConfig }

constructor TAppConfig.Create;
var
  Linhas: TStringList;
begin
  inherited Create;
  FPasta := ExtractFilePath(ParamStr(0));

  // Configuração embutida no exe
  FIniEmbutido := TMemIniFile.Create('');
  Linhas := TStringList.Create;
  try
    Linhas.Text := CONFIG_EMBUTIDO;
    FIniEmbutido.SetStrings(Linhas);
  finally
    Linhas.Free;
  end;

  Carregar;
end;

destructor TAppConfig.Destroy;
begin
  FIniExterno.Free;
  FIniEmbutido.Free;
  inherited;
end;

function TAppConfig.ArquivoIni: string;
begin
  Result := TPath.Combine(FPasta, 'config.ini');
end;

function TAppConfig.ArquivoSistema: string;
begin
  Result := TPath.Combine(FPasta, 'sistema.txt');
end;

class function TAppConfig.Embaralhar(const ADados: TBytes): TBytes;
var
  I: Integer;
begin
  SetLength(Result, Length(ADados));
  for I := 0 to High(ADados) do
    Result[I] := ADados[I] xor MASCARA[I mod Length(MASCARA)];
end;

class function TAppConfig.LiteralPascal(const ATexto: string): string;
var
  Linhas: TStringList;
  SB: TStringBuilder;
  I: Integer;
  Linha, Parte: string;
begin
  // Transforma o texto em  'linha1' + sLineBreak + 'linha2' ...
  Linhas := TStringList.Create;
  SB := TStringBuilder.Create;
  try
    Linhas.Text := ATexto;
    while (Linhas.Count > 0) and (Trim(Linhas[Linhas.Count - 1]) = '') do
      Linhas.Delete(Linhas.Count - 1);
    if Linhas.Count = 0 then
      Exit('    ''''');
    for I := 0 to Linhas.Count - 1 do
    begin
      Linha := Linhas[I];
      SB.Append('    ');
      if Linha = '' then
        SB.Append('''''')
      else
        while Linha <> '' do
        begin
          // Literais curtos, para não passar do limite do compilador
          Parte := Copy(Linha, 1, 200);
          Delete(Linha, 1, 200);
          SB.Append('''').Append(StringReplace(Parte, '''', '''''', [rfReplaceAll])).Append('''');
          if Linha <> '' then
            SB.Append(' +').Append(sLineBreak).Append('    ');
        end;
      if I < Linhas.Count - 1 then
        SB.Append(' + sLineBreak +').Append(sLineBreak);
    end;
    Result := SB.ToString;
  finally
    SB.Free;
    Linhas.Free;
  end;
end;

class procedure TAppConfig.GerarUnitDados(const APasta: string);
var
  Ini, Saida: TStringList;
  I: Integer;
  Chave, Sistema, Bytes: string;
  Dados: TBytes;
begin
  Ini := TStringList.Create;
  Saida := TStringList.Create;
  try
    // config.ini sem a linha da chave (a chave vai embaralhada à parte)
    Chave := '';
    if TFile.Exists(TPath.Combine(APasta, 'config.ini')) then
      Ini.LoadFromFile(TPath.Combine(APasta, 'config.ini'), TEncoding.UTF8);
    for I := Ini.Count - 1 downto 0 do
      if SameText(Copy(Trim(Ini[I]), 1, 6), 'Chave=') then
      begin
        Chave := Trim(Copy(Trim(Ini[I]), 7, MaxInt));
        Ini.Delete(I);
      end;

    if TFile.Exists(TPath.Combine(APasta, 'sistema.txt')) then
      Sistema := TFile.ReadAllText(TPath.Combine(APasta, 'sistema.txt'), TEncoding.UTF8)
    else
      Sistema := SISTEMA_EMBUTIDO;

    Dados := Embaralhar(TEncoding.UTF8.GetBytes(Chave));
    Bytes := '';
    for I := 0 to High(Dados) do
    begin
      if I > 0 then
        Bytes := Bytes + ',';
      if I mod 16 = 0 then
        Bytes := Bytes + sLineBreak + '    '
      else
        Bytes := Bytes + ' ';
      Bytes := Bytes + '$' + IntToHex(Dados[I], 2);
    end;
    if Length(Dados) = 0 then
      Bytes := sLineBreak + '    $00';

    Saida.Add('unit uDadosEmbutidos;');
    Saida.Add('');
    Saida.Add('{ GERADO AUTOMATICAMENTE por "ODelphi.exe /gerardados", a partir do config.ini');
    Saida.Add('  e do sistema.txt da pasta do exe. Não edite à mão: edite esses arquivos,');
    Saida.Add('  rode o comando de novo e faça o Build. }');
    Saida.Add('');
    Saida.Add('interface');
    Saida.Add('');
    Saida.Add('const');
    Saida.Add('  CONFIG_EMBUTIDO =');
    Saida.Add(LiteralPascal(Ini.Text) + ';');
    Saida.Add('');
    Saida.Add('  SISTEMA_EMBUTIDO =');
    Saida.Add(LiteralPascal(Sistema) + ';');
    Saida.Add('');
    Saida.Add('  // Chave da API embaralhada (XOR). Não é criptografia forte.');
    Saida.Add('  CHAVE_TAMANHO = ' + IntToStr(Length(Dados)) + ';');
    Saida.Add('  CHAVE_EMBUTIDA: array[0..' + IntToStr(Max(Length(Dados), 1) - 1) +
      '] of Byte = (' + Bytes + ');');
    Saida.Add('');
    Saida.Add('implementation');
    Saida.Add('');
    Saida.Add('end.');
    Saida.WriteBOM := True;
    Saida.SaveToFile(TPath.Combine(APasta, 'uDadosEmbutidos.pas'), TEncoding.UTF8);
  finally
    Saida.Free;
    Ini.Free;
  end;
end;

class function TAppConfig.TratarGerarDados: Boolean;
var
  Pasta: string;
begin
  Result := FindCmdLineSwitch('gerardados', True);
  if not Result then
    Exit;
  Pasta := ExtractFilePath(ParamStr(0));
  GerarUnitDados(Pasta);
  MessageBox(0, PChar('uDadosEmbutidos.pas gerada em ' + Pasta + sLineBreak +
    'Faça o Build para embutir os dados no exe.'), 'ODelphi', MB_OK or MB_ICONINFORMATION);
end;

function TAppConfig.LerTexto(const ASecao, ANome, APadrao: string): string;
begin
  // O config.ini ao lado do exe tem prioridade sobre o embutido
  if (FIniExterno <> nil) and FIniExterno.ValueExists(ASecao, ANome) then
    Result := FIniExterno.ReadString(ASecao, ANome, APadrao)
  else
    Result := FIniEmbutido.ReadString(ASecao, ANome, APadrao);
end;

function TAppConfig.LerInteiro(const ASecao, ANome: string; APadrao: Integer): Integer;
begin
  Result := StrToIntDef(LerTexto(ASecao, ANome, IntToStr(APadrao)), APadrao);
end;

function TAppConfig.LerLogico(const ASecao, ANome: string; APadrao: Boolean): Boolean;
var
  S: string;
begin
  S := Trim(LerTexto(ASecao, ANome, ''));
  if S = '' then
    Result := APadrao
  else
    Result := (S = '1') or SameText(S, 'true') or SameText(S, 'sim');
end;

procedure TAppConfig.Carregar;
var
  Dados: TBytes;
begin
  // Relê o config.ini externo a cada chamada (mudanças valem no próximo envio)
  FreeAndNil(FIniExterno);
  if TFile.Exists(ArquivoIni) then
    FIniExterno := TMemIniFile.Create(ArquivoIni, TEncoding.UTF8);

  UrlApi := LerTexto(SECAO_API, 'Url', 'https://api.anthropic.com/v1/messages');
  Modelo := LerTexto(SECAO_API, 'Modelo', 'claude-opus-5-5');
  MaxTokens := LerInteiro(SECAO_API, 'MaxTokens', 32000);
  Esforco := LerTexto(SECAO_API, 'Esforco', 'medium');
  UsarFallback := LerLogico(SECAO_API, 'UsarFallback', True);
  TimeoutSegundos := LerInteiro(SECAO_API, 'TimeoutSegundos', 600);
  NomeAssistente := LerTexto(SECAO_APP, 'NomeAssistente', 'ODelphi');

  ChaveApi := Trim(GetEnvironmentVariable('ODELPHI_API_KEY'));
  OrigemChave := 'variável ODELPHI_API_KEY';
  if ChaveApi = '' then
  begin
    ChaveApi := Trim(GetEnvironmentVariable('ANTHROPIC_API_KEY'));
    OrigemChave := 'variável ANTHROPIC_API_KEY';
  end;
  if (ChaveApi = '') and (FIniExterno <> nil) then
  begin
    ChaveApi := Trim(FIniExterno.ReadString(SECAO_API, 'Chave', ''));
    OrigemChave := 'config.ini';
  end;
  if (ChaveApi = '') and (CHAVE_TAMANHO > 0) then
  begin
    SetLength(Dados, CHAVE_TAMANHO);
    Move(CHAVE_EMBUTIDA[0], Dados[0], CHAVE_TAMANHO);
    ChaveApi := Trim(TEncoding.UTF8.GetString(Embaralhar(Dados)));
    OrigemChave := 'embutida';
  end;
  if ChaveApi = '' then
    OrigemChave := '';

  // Persona: sistema.txt ao lado do exe, senão o embutido, senão o padrão
  if TFile.Exists(ArquivoSistema) then
    PromptSistema := Trim(TFile.ReadAllText(ArquivoSistema, TEncoding.UTF8))
  else
    PromptSistema := Trim(SISTEMA_EMBUTIDO);
end;

procedure TAppConfig.SalvarChave(const AChave: string);
var
  Ini: TMemIniFile;
begin
  // Só usado quando não há chave nenhuma: grava no config.ini ao lado do exe
  Ini := TMemIniFile.Create(ArquivoIni, TEncoding.UTF8);
  try
    Ini.WriteString(SECAO_API, 'Chave', Trim(AChave));
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
  Carregar;
end;

end.
