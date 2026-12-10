unit uPrincipal;

{ Exercício: consultar CEP no ViaCEP (REST)
  - TRESTClient, TRESTRequest e TRESTResponse no form (BaseURL no designer).
  - Timeout definido (nunca deixar sem).
  - Conferir o status HTTP.
  - O ViaCEP responde 200 com {"erro": true} quando o CEP não existe.
  Teste: 04583110 = encontra | 00000000 = não encontrado }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  System.JSON, REST.Types, REST.Client, Data.Bind.Components, Data.Bind.ObjectScope;

type
  TfrmPrincipal = class(TForm)
    lblCEP: TLabel;
    edtCEP: TEdit;
    btnConsultar: TButton;
    lblLogradouro: TLabel;
    edtLogradouro: TEdit;
    lblBairro: TLabel;
    edtBairro: TEdit;
    lblCidade: TLabel;
    edtCidade: TEdit;
    lblUF: TLabel;
    edtUF: TEdit;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    procedure btnConsultarClick(Sender: TObject);
    procedure edtCEPKeyPress(Sender: TObject; var Key: Char);
  private
    procedure LimparEndereco;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.LimparEndereco;
begin
  edtLogradouro.Clear;
  edtBairro.Clear;
  edtCidade.Clear;
  edtUF.Clear;
end;

// CEP só aceita número
procedure TfrmPrincipal.edtCEPKeyPress(Sender: TObject; var Key: Char);
begin
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

procedure TfrmPrincipal.btnConsultarClick(Sender: TObject);
var
  Json: TJSONObject;
begin
  LimparEndereco;

  if Length(edtCEP.Text) <> 8 then
  begin
    ShowMessage('Informe o CEP com 8 números.');
    edtCEP.SetFocus;
    Exit;
  end;

  Screen.Cursor := crHourGlass;
  try
    try
      RESTRequest1.Resource := edtCEP.Text + '/json/';
      RESTRequest1.Timeout := 10000;   // 10 s
      RESTRequest1.Execute;

      if RESTResponse1.StatusCode <> 200 then
        raise Exception.CreateFmt('Erro HTTP %d ao consultar o CEP.', [RESTResponse1.StatusCode]);

      Json := RESTResponse1.JSONValue as TJSONObject;   // quem libera é o RESTResponse
      if Json.GetValue('erro') <> nil then
        raise Exception.Create('CEP não encontrado.');

      edtLogradouro.Text := Json.GetValue('logradouro').Value;
      edtBairro.Text     := Json.GetValue('bairro').Value;
      edtCidade.Text     := Json.GetValue('localidade').Value;
      edtUF.Text         := Json.GetValue('uf').Value;
    except
      on E: Exception do
        MessageDlg('Erro ao consultar o CEP: ' + E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

end.
