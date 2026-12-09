unit frmThreadCEP;
{ Parte 4 - Solução: consulta de vários CEPs numa TThread, com barra de
  progresso e cancelamento, sem travar a tela. }

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.ComCtrls, Vcl.ExtCtrls;

type
  TConsultaCEPThread = class(TThread)
  private
    FCEPs: TStringList;
    FOnLinha: TProc<string>;
    FOnProgresso: TProc<Integer>;
    procedure Notificar(ATexto: string; APosicao: Integer);
  protected
    procedure Execute; override;
  public
    constructor Create(const ACEPs: TStrings; AOnLinha: TProc<string>; AOnProgresso: TProc<Integer>);
    destructor Destroy; override;
  end;

  TFormThreadCEP = class(TForm)
    pnlTopo: TPanel;
    btnIniciar: TButton;
    btnCancelar: TButton;
    barProgresso: TProgressBar;
    memCEPs: TMemo;
    memResultado: TMemo;
    procedure btnIniciarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    FThread: TConsultaCEPThread;
    procedure ThreadTerminou(Sender: TObject);
  end;

var
  FormThreadCEP: TFormThreadCEP;

implementation

{$R *.dfm}

uses
  uViaCep;

{ TConsultaCEPThread }

constructor TConsultaCEPThread.Create(const ACEPs: TStrings;
  AOnLinha: TProc<string>; AOnProgresso: TProc<Integer>);
begin
  inherited Create(True);              // cria suspensa: só começa com Start
  FCEPs := TStringList.Create;
  FCEPs.Assign(ACEPs);                 // cópia: a thread não lê o Memo da tela
  FOnLinha := AOnLinha;
  FOnProgresso := AOnProgresso;
end;

destructor TConsultaCEPThread.Destroy;
begin
  FCEPs.Free;
  inherited;
end;

procedure TConsultaCEPThread.Notificar(ATexto: string; APosicao: Integer);
begin
  // Cada chamada tem seus próprios ATexto/APosicao: o método anônimo captura
  // estes parâmetros, e não as variáveis do laço (que mudam antes da tela atualizar).
  Queue(
    procedure
    begin
      FOnLinha(ATexto);
      FOnProgresso(APosicao);
    end);
end;

procedure TConsultaCEPThread.Execute;
var
  I: Integer;
  CEP, Texto: string;
  Endereco: TEndereco;
begin
  for I := 0 to FCEPs.Count - 1 do
  begin
    if Terminated then                 // cancelamento cooperativo
      Break;

    CEP := Trim(FCEPs[I]);
    if CEP = '' then
      Continue;
    try
      Endereco := ConsultarCEP(StringReplace(CEP, '-', '', [rfReplaceAll]));
      Texto := Format('%s: %s, %s - %s/%s',
        [CEP, Endereco.Logradouro, Endereco.Bairro, Endereco.Cidade, Endereco.UF]);
    except
      on E: Exception do
        Texto := Format('%s: ERRO - %s', [CEP, E.Message]);   // um CEP ruim não para os outros
    end;

    Notificar(Texto, I + 1);           // nada de mexer na tela aqui dentro
  end;
end;

{ TFormThreadCEP }

procedure TFormThreadCEP.btnIniciarClick(Sender: TObject);
begin
  if Assigned(FThread) then
  begin
    if not FThread.Finished then
      Exit;                            // ainda rodando
    FreeAndNil(FThread);               // libera a execução anterior
  end;

  memResultado.Clear;
  barProgresso.Position := 0;
  barProgresso.Max := memCEPs.Lines.Count;

  FThread := TConsultaCEPThread.Create(memCEPs.Lines,
    procedure(ALinha: string)
    begin
      memResultado.Lines.Add(ALinha);
    end,
    procedure(APosicao: Integer)
    begin
      barProgresso.Position := APosicao;
    end);
  FThread.OnTerminate := ThreadTerminou;   // OnTerminate já roda na thread principal
  btnIniciar.Enabled := False;
  btnCancelar.Enabled := True;
  FThread.Start;
end;

procedure TFormThreadCEP.btnCancelarClick(Sender: TObject);
begin
  if Assigned(FThread) then
    FThread.Terminate;                 // só pede para parar; a thread confere Terminated
end;

procedure TFormThreadCEP.ThreadTerminou(Sender: TObject);
begin
  // Não libera a thread aqui: ela ainda está terminando. Quem libera é o
  // próximo Iniciar ou o fechamento da tela (o formulário é o dono dela).
  btnIniciar.Enabled := True;
  btnCancelar.Enabled := False;
  memResultado.Lines.Add('--- fim ---');
end;

procedure TFormThreadCEP.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if Assigned(FThread) then
  begin
    FThread.OnTerminate := nil;
    FThread.Terminate;                 // pede para parar
    FThread.WaitFor;                   // espera sair do Execute
    TThread.RemoveQueuedEvents(FThread);   // descarta atualizações de tela pendentes
    FreeAndNil(FThread);
  end;
end;

end.
