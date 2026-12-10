unit uIAClient;

{ Comunicação com a API de mensagens (POST /v1/messages), só com recursos nativos:
  System.Net.HttpClient + System.JSON.

  Pontos importantes:
  - A API não guarda a conversa: o histórico inteiro vai em cada chamada.
  - A resposta do assistente é guardada EXATAMENTE como veio (array "content"),
    incluindo blocos de raciocínio ("thinking"). O modelo exige que esses blocos
    voltem sem alteração nas próximas chamadas; por isso não guardamos só o texto. }

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.IOUtils,
  System.Net.HttpClient, System.Net.URLClient, uConfig;

type
  TResultadoIA = record
    Sucesso: Boolean;
    Texto: string;          // texto pronto para exibir (só blocos "text")
    MotivoParada: string;   // end_turn, max_tokens, refusal...
    Erro: string;
    ModeloUsado: string;
    TokensEntrada: Integer;
    TokensSaida: Integer;
    TokensCache: Integer;
  end;

  TConversa = class
  private
    FMensagens: TJSONArray;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Limpar;
    procedure AdicionarUsuario(const ATexto: string);
    // Assume a posse de AConteudo
    procedure AdicionarAssistente(AConteudo: TJSONArray);
    procedure RemoverUltima;
    function Quantidade: Integer;
    function Papel(AIndice: Integer): string;
    function Texto(AIndice: Integer): string;
    // Cópia independente para enviar em outra thread (quem chama libera)
    function CopiaMensagens: TJSONArray;
    procedure SalvarEmArquivo(const AArquivo: string);
    procedure CarregarDeArquivo(const AArquivo: string);
  end;

  TClienteIA = class
  private
    FConfig: TAppConfig;
    function MontarCorpo(AMensagens: TJSONArray): string;
    function DescreverErro(AStatus: Integer; AObj: TJSONObject): string;
  public
    constructor Create(AConfig: TAppConfig);
    // Assume a posse de AMensagens. Em caso de sucesso, AConteudo recebe o
    // array "content" da resposta (quem chama passa a ser o dono).
    function Enviar(AMensagens: TJSONArray; out AConteudo: TJSONArray): TResultadoIA;
  end;

function TextoDosBlocos(AConteudo: TJSONArray): string;

implementation

const
  VERSAO_API = '2026-10-21';
  BETA_FALLBACK = 'server-side-fallback-2026-07-01';

function StrDe(AObj: TJSONObject; const ANome: string): string;
var
  V: TJSONValue;
begin
  Result := '';
  if AObj = nil then
    Exit;
  V := AObj.GetValue(ANome);
  if V is TJSONString then
    Result := TJSONString(V).Value;
end;

function IntDe(AObj: TJSONObject; const ANome: string): Integer;
var
  V: TJSONValue;
begin
  Result := 0;
  if AObj = nil then
    Exit;
  V := AObj.GetValue(ANome);
  if V is TJSONNumber then
    Result := TJSONNumber(V).AsInt;
end;

function ObjDe(AObj: TJSONObject; const ANome: string): TJSONObject;
var
  V: TJSONValue;
begin
  Result := nil;
  if AObj = nil then
    Exit;
  V := AObj.GetValue(ANome);
  if V is TJSONObject then
    Result := TJSONObject(V);
end;

function TextoDosBlocos(AConteudo: TJSONArray): string;
var
  Item: TJSONValue;
  SB: TStringBuilder;
begin
  SB := TStringBuilder.Create;
  try
    if AConteudo <> nil then
      for Item in AConteudo do
        if (Item is TJSONObject) and (StrDe(TJSONObject(Item), 'type') = 'text') then
        begin
          if SB.Length > 0 then
            SB.Append(sLineBreak);
          SB.Append(StrDe(TJSONObject(Item), 'text'));
        end;
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

{ TConversa }

constructor TConversa.Create;
begin
  inherited Create;
  FMensagens := TJSONArray.Create;
end;

destructor TConversa.Destroy;
begin
  FMensagens.Free;
  inherited;
end;

procedure TConversa.Limpar;
begin
  FMensagens.Free;
  FMensagens := TJSONArray.Create;
end;

procedure TConversa.AdicionarUsuario(const ATexto: string);
var
  Msg: TJSONObject;
begin
  Msg := TJSONObject.Create;
  Msg.AddPair('role', 'user');
  Msg.AddPair('content', ATexto);
  FMensagens.AddElement(Msg);
end;

procedure TConversa.AdicionarAssistente(AConteudo: TJSONArray);
var
  Msg: TJSONObject;
begin
  Msg := TJSONObject.Create;
  Msg.AddPair('role', 'assistant');
  Msg.AddPair('content', AConteudo);
  FMensagens.AddElement(Msg);
end;

procedure TConversa.RemoverUltima;
begin
  if FMensagens.Count > 0 then
    FMensagens.Remove(FMensagens.Count - 1).Free;
end;

function TConversa.Quantidade: Integer;
begin
  Result := FMensagens.Count;
end;

function TConversa.Papel(AIndice: Integer): string;
begin
  Result := StrDe(FMensagens.Items[AIndice] as TJSONObject, 'role');
end;

function TConversa.Texto(AIndice: Integer): string;
var
  Msg: TJSONObject;
  V: TJSONValue;
begin
  Result := '';
  Msg := FMensagens.Items[AIndice] as TJSONObject;
  V := Msg.GetValue('content');
  if V is TJSONString then
    Result := TJSONString(V).Value
  else if V is TJSONArray then
    Result := TextoDosBlocos(TJSONArray(V));
end;

function TConversa.CopiaMensagens: TJSONArray;
begin
  Result := FMensagens.Clone as TJSONArray;
end;

procedure TConversa.SalvarEmArquivo(const AArquivo: string);
begin
  TFile.WriteAllText(AArquivo, FMensagens.ToJSON, TEncoding.UTF8);
end;

procedure TConversa.CarregarDeArquivo(const AArquivo: string);
var
  V: TJSONValue;
begin
  V := TJSONObject.ParseJSONValue(TFile.ReadAllText(AArquivo, TEncoding.UTF8));
  if not (V is TJSONArray) then
  begin
    V.Free;
    raise Exception.Create('Arquivo de conversa inválido.');
  end;
  FMensagens.Free;
  FMensagens := TJSONArray(V);
end;

{ TClienteIA }

constructor TClienteIA.Create(AConfig: TAppConfig);
begin
  inherited Create;
  FConfig := AConfig;
end;

function TClienteIA.MontarCorpo(AMensagens: TJSONArray): string;
var
  Obj: TJSONObject;
begin
  Obj := TJSONObject.Create;
  try
    Obj.AddPair('model', FConfig.Modelo);
    Obj.AddPair('max_tokens', TJSONNumber.Create(FConfig.MaxTokens));
    if FConfig.PromptSistema <> '' then
      Obj.AddPair('system', FConfig.PromptSistema);
    // Profundidade de raciocínio: low, medium, high, xhigh, max
    if FConfig.Esforco <> '' then
      Obj.AddPair('output_config', TJSONObject.Create.AddPair('effort', FConfig.Esforco));
    // Se o filtro de segurança recusar por engano, a API tenta outro modelo
    if FConfig.UsarFallback then
      Obj.AddPair('fallbacks', 'default');
    // Cache automático do histórico: barateia conversas longas
    Obj.AddPair('cache_control', TJSONObject.Create.AddPair('type', 'ephemeral'));
    Obj.AddPair('messages', AMensagens); // Obj passa a ser o dono
    Result := Obj.ToJSON;
  finally
    Obj.Free;
  end;
end;

function TClienteIA.DescreverErro(AStatus: Integer; AObj: TJSONObject): string;
var
  Erro: TJSONObject;
  Msg: string;
begin
  Erro := ObjDe(AObj, 'error');
  Msg := StrDe(Erro, 'message');
  case AStatus of
    400: Result := 'Requisição inválida';
    401: Result := 'Chave da API inválida ou ausente';
    403: Result := 'Sem permissão para este recurso';
    404: Result := 'Modelo ou endereço não encontrado (confira "Modelo" e "Url" no config.ini)';
    413: Result := 'Conversa grande demais para uma requisição';
    429: Result := 'Limite de uso atingido; aguarde um pouco e tente de novo';
    500: Result := 'Erro interno do serviço; tente de novo';
    529: Result := 'Serviço sobrecarregado; tente de novo em instantes';
  else
    Result := 'Erro HTTP ' + AStatus.ToString;
  end;
  if Msg <> '' then
    Result := Result + ': ' + Msg;
end;

function TClienteIA.Enviar(AMensagens: TJSONArray; out AConteudo: TJSONArray): TResultadoIA;
var
  Http: THTTPClient;
  Corpo: TStringStream;
  Resp: IHTTPResponse;
  TextoResp, Categoria: string;
  Json, V: TJSONValue;
  Obj, Uso: TJSONObject;
  Conteudo: TJSONArray;
begin
  Result := Default(TResultadoIA);
  AConteudo := nil;

  Corpo := TStringStream.Create(MontarCorpo(AMensagens), TEncoding.UTF8);
  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := 30000;
    Http.ResponseTimeout := FConfig.TimeoutSegundos * 1000;
    Http.ContentType := 'application/json';
    Http.Accept := 'application/json';
    Http.CustomHeaders['x-api-key'] := FConfig.ChaveApi;
    Http.CustomHeaders['anthropic-version'] := VERSAO_API;
    if FConfig.UsarFallback then
      Http.CustomHeaders['anthropic-beta'] := BETA_FALLBACK;

    try
      Resp := Http.Post(FConfig.UrlApi, Corpo);
    except
      on E: Exception do
      begin
        Result.Erro := 'Falha de conexão: ' + E.Message;
        Exit;
      end;
    end;

    TextoResp := Resp.ContentAsString(TEncoding.UTF8);
    Json := TJSONObject.ParseJSONValue(TextoResp);
    try
      if not (Json is TJSONObject) then
      begin
        Result.Erro := Format('Resposta inesperada (HTTP %d): %s',
          [Resp.StatusCode, Copy(TextoResp, 1, 500)]);
        Exit;
      end;
      Obj := TJSONObject(Json);

      if Resp.StatusCode <> 200 then
      begin
        Result.Erro := DescreverErro(Resp.StatusCode, Obj);
        Exit;
      end;

      Result.MotivoParada := StrDe(Obj, 'stop_reason');
      Result.ModeloUsado := StrDe(Obj, 'model');
      Uso := ObjDe(Obj, 'usage');
      Result.TokensEntrada := IntDe(Uso, 'input_tokens') +
        IntDe(Uso, 'cache_creation_input_tokens') + IntDe(Uso, 'cache_read_input_tokens');
      Result.TokensCache := IntDe(Uso, 'cache_read_input_tokens');
      Result.TokensSaida := IntDe(Uso, 'output_tokens');

      if Result.MotivoParada = 'refusal' then
      begin
        Categoria := StrDe(ObjDe(Obj, 'stop_details'), 'category');
        Result.Erro := 'O pedido foi recusado pelo filtro de segurança do serviço';
        if Categoria <> '' then
          Result.Erro := Result.Erro + ' (categoria: ' + Categoria + ')';
        Result.Erro := Result.Erro + '. Tente reformular a pergunta.';
        Exit;
      end;

      V := Obj.GetValue('content');
      if not (V is TJSONArray) or (TJSONArray(V).Count = 0) then
      begin
        Result.Erro := 'A resposta veio vazia.';
        Exit;
      end;

      Conteudo := TJSONArray(V.Clone);
      Result.Texto := TextoDosBlocos(Conteudo);
      Result.Sucesso := True;
      AConteudo := Conteudo;
    finally
      Json.Free;
    end;
  finally
    Http.Free;
    Corpo.Free;
  end;
end;

end.
