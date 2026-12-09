unit uViaCep;
{ Exercício 4 - Consumir uma API REST externa (ViaCEP) com
  TRESTClient / TRESTRequest / TRESTResponse. }

interface

uses
  System.SysUtils, System.JSON, REST.Client, REST.Types;

type
  TEndereco = record
    CEP, Logradouro, Bairro, Cidade, UF: string;
  end;

  EConsultaCEP = class(Exception);

function ConsultarCEP(const ACEP: string): TEndereco;

implementation

function Valor(AObj: TJSONObject; const ANome: string): string;
var
  V: TJSONValue;
begin
  V := AObj.GetValue(ANome);
  if V = nil then
    Result := ''
  else
    Result := V.Value;
end;

function ConsultarCEP(const ACEP: string): TEndereco;
var
  Client: TRESTClient;
  Request: TRESTRequest;
  Response: TRESTResponse;
  Json: TJSONObject;
begin
  Client := TRESTClient.Create('https://viacep.com.br/ws');
  Request := TRESTRequest.Create(nil);
  Response := TRESTResponse.Create(nil);
  try
    Request.Client := Client;
    Request.Response := Response;
    Request.Method := rmGET;
    Request.Resource := '{cep}/json/';
    Request.AddParameter('cep', ACEP, pkURLSEGMENT);
    Request.Timeout := 10000;                   // 10 s: nunca deixe sem timeout
    Request.Execute;

    if Response.StatusCode <> 200 then
      raise EConsultaCEP.CreateFmt('Erro HTTP %d ao consultar CEP %s', [Response.StatusCode, ACEP]);

    Json := TJSONObject.ParseJSONValue(Response.Content) as TJSONObject;
    if Json = nil then
      raise EConsultaCEP.Create('Resposta inválida do ViaCEP.');
    try
      if Json.GetValue('erro') <> nil then      // ViaCEP responde 200 com {"erro": true}
        raise EConsultaCEP.CreateFmt('CEP %s não encontrado.', [ACEP]);
      Result.CEP        := Valor(Json, 'cep');
      Result.Logradouro := Valor(Json, 'logradouro');
      Result.Bairro     := Valor(Json, 'bairro');
      Result.Cidade     := Valor(Json, 'localidade');
      Result.UF         := Valor(Json, 'uf');
    finally
      Json.Free;
    end;
  finally
    Response.Free;
    Request.Free;
    Client.Free;
  end;
end;

end.
