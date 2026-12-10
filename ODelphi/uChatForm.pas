unit uChatForm;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
  System.SysUtils, System.Variants, System.Classes, System.JSON, System.IOUtils,
  System.UITypes, System.Generics.Collections, System.Diagnostics,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ComCtrls, Vcl.Clipbrd,
  uConfig, uIAClient, uMarkdownView;

type
  TfrmChat = class(TForm)
    pnlTopo: TPanel;
    btnNova: TButton;
    btnAbrir: TButton;
    btnSalvar: TButton;
    btnExportarMd: TButton;
    btnConfig: TButton;
    reChat: TRichEdit;
    splDireita: TSplitter;
    pnlDireita: TPanel;
    lblCodigos: TLabel;
    lbCodigos: TListBox;
    btnCopiar: TButton;
    btnSalvarCodigo: TButton;
    btnSalvarTodos: TButton;
    splEntrada: TSplitter;
    pnlEntrada: TPanel;
    mmoPergunta: TRichEdit;
    btnEnviar: TButton;
    sbStatus: TStatusBar;
    tmrEspera: TTimer;
    dlgSalvar: TSaveDialog;
    dlgAbrir: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure btnEnviarClick(Sender: TObject);
    procedure btnNovaClick(Sender: TObject);
    procedure btnAbrirClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExportarMdClick(Sender: TObject);
    procedure btnConfigClick(Sender: TObject);
    procedure btnCopiarClick(Sender: TObject);
    procedure btnSalvarCodigoClick(Sender: TObject);
    procedure btnSalvarTodosClick(Sender: TObject);
    procedure mmoPerguntaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure mmoPerguntaKeyPress(Sender: TObject; var Key: Char);
    procedure tmrEsperaTimer(Sender: TObject);
  private
    FConfig: TAppConfig;
    FConversa: TConversa;
    FBlocos: TObjectList<TBlocoCodigo>;
    FUltimaUnit: string;
    FOcupado: Boolean;
    FCronometro: TStopwatch;
    FTotalEntrada: Integer;
    FTotalSaida: Integer;
    procedure AtivarCorretor(ARich: TRichEdit);
    procedure DefinirOcupado(AValor: Boolean);
    function GarantirChave: Boolean;
    procedure MostrarUsuario(const ATexto: string);
    procedure MostrarAssistente(const ATexto: string);
    procedure MostrarAviso(const ATexto: string);
    procedure ProcessarResultado(const AResultado: TResultadoIA; AConteudo: TJSONArray);
    procedure AtualizarListaCodigos;
    procedure RedesenharConversa;
    procedure AtualizarStatus(const ATexto: string);
    function BlocoSelecionado: TBlocoCodigo;
    function NomeUnico(const APasta, ANome: string): string;
  public
  end;

var
  frmChat: TfrmChat;

implementation

{$R *.dfm}

const
  // Corretor ortográfico nativo do RichEdit (Windows 8 ou superior)
  RE_EM_SETLANGOPTIONS = WM_USER + 120;
  RE_EM_GETLANGOPTIONS = WM_USER + 121;
  RE_EM_SETEDITSTYLE = WM_USER + 204;
  RE_EM_SETCHARFORMAT = WM_USER + 68;
  RE_IMF_SPELLCHECKING = $0800;
  RE_SES_USECTF = $00010000;
  RE_SES_CTFALLOWEMBED = $00200000;
  RE_SES_CTFALLOWSMARTTAG = $00400000;
  RE_SES_CTFALLOWPROOFING = $00800000;
  RE_SCF_DEFAULT = $0000;
  RE_SCF_ALL = $0004;
  RE_CFM_LCID = $02000000;
  LCID_PT_BR = $0416;

type
  // Equivale ao CHARFORMAT2W do Windows (só usamos dwMask e lcid)
  TFormatoCaractere = record
    cbSize: UINT;
    dwMask: DWORD;
    dwEffects: DWORD;
    yHeight: Longint;
    yOffset: Longint;
    crTextColor: COLORREF;
    bCharSet: Byte;
    bPitchAndFamily: Byte;
    szFaceName: array[0..LF_FACESIZE - 1] of WideChar;
    wWeight: Word;
    sSpacing: Smallint;
    crBackColor: COLORREF;
    lcid: DWORD;
    dwReserved: DWORD;
    sStyle: Smallint;
    wKerning: Word;
    bUnderlineType: Byte;
    bAnimation: Byte;
    bRevAuthor: Byte;
    bReserved1: Byte;
  end;

const
  COR_USUARIO = TColor($00A05000);   // azul
  COR_ASSISTENTE = TColor($00306000); // verde escuro
  COR_AVISO = clRed;

{ TfrmChat }

procedure TfrmChat.FormCreate(Sender: TObject);
begin
  FConfig := TAppConfig.Create;
  FConversa := TConversa.Create;
  FBlocos := TObjectList<TBlocoCodigo>.Create(True);
  reChat.MaxLength := $7FFFFFF0;
  Caption := FConfig.NomeAssistente;
  dlgAbrir.Filter := 'Conversa (*.json)|*.json';
  dlgAbrir.DefaultExt := 'json';
  AtualizarStatus('Pronto');
  AtivarCorretor(mmoPergunta);
end;

procedure TfrmChat.AtivarCorretor(ARich: TRichEdit);
var
  Opcoes: LRESULT;
  Estilo: WPARAM;
  Fmt: TFormatoCaractere;
begin
  // Idioma do texto: português do Brasil (o corretor usa o idioma do texto)
  FillChar(Fmt, SizeOf(Fmt), 0);
  Fmt.cbSize := SizeOf(Fmt);
  Fmt.dwMask := RE_CFM_LCID;
  Fmt.lcid := LCID_PT_BR;
  SendMessage(ARich.Handle, RE_EM_SETCHARFORMAT, RE_SCF_DEFAULT, LPARAM(@Fmt));
  SendMessage(ARich.Handle, RE_EM_SETCHARFORMAT, RE_SCF_ALL, LPARAM(@Fmt));

  // Liga o suporte de revisão de texto do Windows e o corretor
  Estilo := RE_SES_USECTF or RE_SES_CTFALLOWEMBED or RE_SES_CTFALLOWSMARTTAG or
    RE_SES_CTFALLOWPROOFING;
  SendMessage(ARich.Handle, RE_EM_SETEDITSTYLE, Estilo, Estilo);
  Opcoes := SendMessage(ARich.Handle, RE_EM_GETLANGOPTIONS, 0, 0);
  SendMessage(ARich.Handle, RE_EM_SETLANGOPTIONS, 0, Opcoes or RE_IMF_SPELLCHECKING);
end;

procedure TfrmChat.FormDestroy(Sender: TObject);
begin
  FBlocos.Free;
  FConversa.Free;
  FConfig.Free;
end;

procedure TfrmChat.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not FOcupado;
  if not CanClose then
    MessageDlg('Aguarde a resposta terminar antes de fechar.', mtInformation, [mbOK], 0);
end;

procedure TfrmChat.AtualizarStatus(const ATexto: string);
begin
  sbStatus.Panels[0].Text := ATexto;
end;

procedure TfrmChat.DefinirOcupado(AValor: Boolean);
begin
  FOcupado := AValor;
  btnEnviar.Enabled := not AValor;
  btnNova.Enabled := not AValor;
  btnAbrir.Enabled := not AValor;
  tmrEspera.Enabled := AValor;
  if AValor then
  begin
    FCronometro := TStopwatch.StartNew;
    AtualizarStatus('Pensando... 0 s');
    Screen.Cursor := crAppStart;
  end
  else
  begin
    FCronometro.Stop;
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmChat.tmrEsperaTimer(Sender: TObject);
begin
  AtualizarStatus(Format('Pensando... %d s', [FCronometro.ElapsedMilliseconds div 1000]));
end;

function TfrmChat.GarantirChave: Boolean;
var
  Chave: string;
begin
  Result := FConfig.ChaveApi <> '';
  if Result then
    Exit;
  Chave := '';
  // #31 no início do prompt faz o InputQuery esconder o texto digitado
  if InputQuery('Chave da API', #31'Informe a chave da API (fica salva no config.ini):', Chave)
     and (Trim(Chave) <> '') then
  begin
    FConfig.SalvarChave(Chave);
    Result := FConfig.ChaveApi <> '';
  end;
end;

procedure TfrmChat.MostrarUsuario(const ATexto: string);
begin
  TRenderizador.AdicionarCabecalho(reChat, 'Você', COR_USUARIO);
  TRenderizador.AdicionarTextoSimples(reChat, ATexto, clBlack);
end;

procedure TfrmChat.MostrarAssistente(const ATexto: string);
begin
  TRenderizador.AdicionarCabecalho(reChat, FConfig.NomeAssistente, COR_ASSISTENTE);
  TRenderizador.AdicionarMarkdown(reChat, ATexto, FBlocos, FUltimaUnit);
  AtualizarListaCodigos;
end;

procedure TfrmChat.MostrarAviso(const ATexto: string);
begin
  TRenderizador.AdicionarTextoSimples(reChat, ATexto, COR_AVISO);
end;

procedure TfrmChat.AtualizarListaCodigos;
var
  I: Integer;
begin
  lbCodigos.Items.BeginUpdate;
  try
    lbCodigos.Items.Clear;
    for I := 0 to FBlocos.Count - 1 do
      lbCodigos.Items.Add(Format('%d. %s', [I + 1, FBlocos[I].NomeSugerido]));
  finally
    lbCodigos.Items.EndUpdate;
  end;
  if lbCodigos.Count > 0 then
    lbCodigos.ItemIndex := lbCodigos.Count - 1;
end;

procedure TfrmChat.RedesenharConversa;
var
  I: Integer;
begin
  reChat.Lines.BeginUpdate;
  try
    reChat.Clear;
    FBlocos.Clear;
    FUltimaUnit := '';
    for I := 0 to FConversa.Quantidade - 1 do
      if FConversa.Papel(I) = 'user' then
        MostrarUsuario(FConversa.Texto(I))
      else
        MostrarAssistente(FConversa.Texto(I));
  finally
    reChat.Lines.EndUpdate;
  end;
  AtualizarListaCodigos;
end;

procedure TfrmChat.btnEnviarClick(Sender: TObject);
var
  Pergunta: string;
  Copia: TJSONArray;
  Cliente: TClienteIA;
begin
  if FOcupado then
    Exit;
  Pergunta := Trim(mmoPergunta.Text);
  if Pergunta = '' then
    Exit;

  FConfig.Carregar; // aplica mudanças no config.ini / sistema.txt sem reiniciar
  if not GarantirChave then
  begin
    MostrarAviso('Envio cancelado: sem chave de API.');
    Exit;
  end;

  FConversa.AdicionarUsuario(Pergunta);
  MostrarUsuario(Pergunta);
  mmoPergunta.Clear;
  DefinirOcupado(True);

  Copia := FConversa.CopiaMensagens;
  Cliente := TClienteIA.Create(FConfig);

  TThread.CreateAnonymousThread(
    procedure
    var
      R: TResultadoIA;
      Conteudo: TJSONArray;
    begin
      Conteudo := nil;
      try
        try
          R := Cliente.Enviar(Copia, Conteudo);
        except
          on E: Exception do
          begin
            R := Default(TResultadoIA);
            R.Erro := 'Erro inesperado: ' + E.Message;
          end;
        end;
      finally
        Cliente.Free;
      end;
      TThread.Queue(nil,
        procedure
        begin
          ProcessarResultado(R, Conteudo);
        end);
    end).Start;
end;

procedure TfrmChat.ProcessarResultado(const AResultado: TResultadoIA; AConteudo: TJSONArray);
begin
  DefinirOcupado(False);

  if not AResultado.Sucesso then
  begin
    AConteudo.Free;
    // Tira a pergunta do histórico para a conversa continuar válida
    // e devolve o texto ao campo, para reenviar ou ajustar
    if FConversa.Quantidade > 0 then
    begin
      if Trim(mmoPergunta.Text) = '' then
        mmoPergunta.Text := FConversa.Texto(FConversa.Quantidade - 1);
      FConversa.RemoverUltima;
    end;
    MostrarAviso(AResultado.Erro);
    AtualizarStatus('Erro');
    Exit;
  end;

  FConversa.AdicionarAssistente(AConteudo);
  MostrarAssistente(AResultado.Texto);

  if AResultado.MotivoParada = 'max_tokens' then
    MostrarAviso('A resposta foi cortada pelo limite de tamanho (MaxTokens). ' +
      'Peça "continue" ou aumente MaxTokens no config.ini.');

  Inc(FTotalEntrada, AResultado.TokensEntrada);
  Inc(FTotalSaida, AResultado.TokensSaida);
  AtualizarStatus(Format('Pronto em %d s', [FCronometro.ElapsedMilliseconds div 1000]));
  sbStatus.Panels[1].Text := Format('Última: %d entrada (%d do cache) / %d saída',
    [AResultado.TokensEntrada, AResultado.TokensCache, AResultado.TokensSaida]);
  sbStatus.Panels[2].Text := Format('Sessão: %d / %d tokens', [FTotalEntrada, FTotalSaida]);

  reChat.SelStart := reChat.GetTextLen;
  reChat.Perform(EM_SCROLLCARET, 0, 0);
end;

procedure TfrmChat.btnNovaClick(Sender: TObject);
begin
  if FConversa.Quantidade > 0 then
    if MessageDlg('Começar uma nova conversa? A atual será descartada se não foi salva.',
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
  FConversa.Limpar;
  RedesenharConversa;
  AtualizarStatus('Nova conversa');
end;

procedure TfrmChat.btnAbrirClick(Sender: TObject);
begin
  if not dlgAbrir.Execute then
    Exit;
  try
    FConversa.CarregarDeArquivo(dlgAbrir.FileName);
    RedesenharConversa;
    AtualizarStatus('Conversa aberta: ' + ExtractFileName(dlgAbrir.FileName));
  except
    on E: Exception do
      MessageDlg('Não foi possível abrir: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmChat.btnSalvarClick(Sender: TObject);
begin
  if FConversa.Quantidade = 0 then
    Exit;
  dlgSalvar.Filter := 'Conversa (*.json)|*.json';
  dlgSalvar.DefaultExt := 'json';
  dlgSalvar.FileName := 'conversa-' + FormatDateTime('yyyy-mm-dd-hhnn', Now) + '.json';
  if dlgSalvar.Execute then
  begin
    FConversa.SalvarEmArquivo(dlgSalvar.FileName);
    AtualizarStatus('Conversa salva');
  end;
end;

procedure TfrmChat.btnExportarMdClick(Sender: TObject);
var
  SB: TStringBuilder;
  I: Integer;
begin
  if FConversa.Quantidade = 0 then
    Exit;
  dlgSalvar.Filter := 'Markdown (*.md)|*.md';
  dlgSalvar.DefaultExt := 'md';
  dlgSalvar.FileName := 'conversa-' + FormatDateTime('yyyy-mm-dd-hhnn', Now) + '.md';
  if not dlgSalvar.Execute then
    Exit;
  SB := TStringBuilder.Create;
  try
    for I := 0 to FConversa.Quantidade - 1 do
    begin
      if FConversa.Papel(I) = 'user' then
        SB.Append('## Você').Append(sLineBreak)
      else
        SB.Append('## ').Append(FConfig.NomeAssistente).Append(sLineBreak);
      SB.Append(sLineBreak).Append(FConversa.Texto(I)).Append(sLineBreak).Append(sLineBreak);
    end;
    TFile.WriteAllText(dlgSalvar.FileName, SB.ToString, TEncoding.UTF8);
    AtualizarStatus('Exportado: ' + ExtractFileName(dlgSalvar.FileName));
  finally
    SB.Free;
  end;
end;

procedure TfrmChat.btnConfigClick(Sender: TObject);
begin
  // Abre a pasta com config.ini e sistema.txt; as mudanças valem no próximo envio
  ShellExecute(Handle, 'open', PChar(FConfig.Pasta), nil, nil, SW_SHOWNORMAL);
end;

function TfrmChat.BlocoSelecionado: TBlocoCodigo;
begin
  Result := nil;
  if (lbCodigos.ItemIndex >= 0) and (lbCodigos.ItemIndex < FBlocos.Count) then
    Result := FBlocos[lbCodigos.ItemIndex];
end;

procedure TfrmChat.btnCopiarClick(Sender: TObject);
var
  Bloco: TBlocoCodigo;
begin
  Bloco := BlocoSelecionado;
  if Bloco = nil then
    Exit;
  Clipboard.AsText := Bloco.Codigo;
  AtualizarStatus('Copiado: ' + Bloco.NomeSugerido);
end;

procedure TfrmChat.btnSalvarCodigoClick(Sender: TObject);
var
  Bloco: TBlocoCodigo;
begin
  Bloco := BlocoSelecionado;
  if Bloco = nil then
    Exit;
  dlgSalvar.Filter := 'Todos os arquivos (*.*)|*.*';
  dlgSalvar.DefaultExt := '';
  dlgSalvar.FileName := Bloco.NomeSugerido;
  if dlgSalvar.Execute then
  begin
    TFile.WriteAllText(dlgSalvar.FileName, Bloco.Codigo, TEncoding.UTF8);
    AtualizarStatus('Salvo: ' + dlgSalvar.FileName);
  end;
end;

function TfrmChat.NomeUnico(const APasta, ANome: string): string;
var
  Base, Ext: string;
  N: Integer;
begin
  Result := TPath.Combine(APasta, ANome);
  Base := TPath.GetFileNameWithoutExtension(ANome);
  Ext := TPath.GetExtension(ANome);
  N := 2;
  while TFile.Exists(Result) do
  begin
    Result := TPath.Combine(APasta, Format('%s_%d%s', [Base, N, Ext]));
    Inc(N);
  end;
end;

procedure TfrmChat.btnSalvarTodosClick(Sender: TObject);
var
  Dlg: TFileOpenDialog;
  Pasta, Arquivo: string;
  Bloco: TBlocoCodigo;
  Qtd: Integer;
  Sobrescrever: Boolean;
begin
  if FBlocos.Count = 0 then
    Exit;
  Dlg := TFileOpenDialog.Create(nil);
  try
    Dlg.Title := 'Escolha a pasta para salvar os arquivos';
    Dlg.Options := [fdoPickFolders, fdoPathMustExist];
    if not Dlg.Execute then
      Exit;
    Pasta := Dlg.FileName;
  finally
    Dlg.Free;
  end;

  // Por padrão grava a versão mais recente de cada arquivo por cima da anterior
  Sobrescrever := MessageDlg('Se já existir um arquivo com o mesmo nome, sobrescrever?' +
    sLineBreak + '(Não = cria uma cópia com sufixo _2, _3...)',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes;

  Qtd := 0;
  for Bloco in FBlocos do
  begin
    if Sobrescrever then
      Arquivo := TPath.Combine(Pasta, Bloco.NomeSugerido)
    else
      Arquivo := NomeUnico(Pasta, Bloco.NomeSugerido);
    TFile.WriteAllText(Arquivo, Bloco.Codigo, TEncoding.UTF8);
    Inc(Qtd);
  end;
  AtualizarStatus(Format('%d arquivo(s) salvos em %s', [Qtd, Pasta]));
end;

procedure TfrmChat.mmoPerguntaKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ssCtrl in Shift) then
  begin
    Key := 0;
    btnEnviar.Click;
  end;
end;

procedure TfrmChat.mmoPerguntaKeyPress(Sender: TObject; var Key: Char);
begin
  // Ctrl+Enter gera #10; evita a quebra de linha extra no memo
  if Key = #10 then
    Key := #0;
end;

end.
