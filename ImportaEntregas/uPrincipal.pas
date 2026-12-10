unit uPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ComCtrls,
  Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf,
  FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async,
  FireDAC.Phys, FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef, FireDAC.VCLUI.Wait,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client, FireDAC.Comp.UI,
  FireDAC.Phys.ODBCBase;

type
  TfrmPrincipal = class(TForm)
    lblArquivo: TLabel;
    edtArquivo: TEdit;
    btnArquivo: TButton;
    btnImportar: TButton;
    ProgressBar1: TProgressBar;
    memLog: TMemo;
    FDConnection1: TFDConnection;
    qryInsert: TFDQuery;
    FDPhysMSSQLDriverLink1: TFDPhysMSSQLDriverLink;
    FDGUIxWaitCursor1: TFDGUIxWaitCursor;
    OpenDialog1: TOpenDialog;
    procedure btnArquivoClick(Sender: TObject);
    procedure btnImportarClick(Sender: TObject);
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

procedure TfrmPrincipal.btnArquivoClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
    edtArquivo.Text := OpenDialog1.FileName;
end;

procedure TfrmPrincipal.btnImportarClick(Sender: TObject);
const
  LOTE = 1000;
var
  Leitor: TStreamReader;
  Campos: TStringList;
  Linha: string;
  NumLinha, Qtd, Total, Ignoradas: Integer;
begin
  if not FileExists(edtArquivo.Text) then
  begin
    ShowMessage('Selecione um arquivo CSV válido.');
    Exit;
  end;

  memLog.Clear;
  ProgressBar1.Position := 0;
  btnImportar.Enabled := False;
  btnArquivo.Enabled := False;

  Campos := TStringList.Create;
  Leitor := TStreamReader.Create(edtArquivo.Text, TEncoding.UTF8, True);
  try
    Campos.Delimiter := ';';
    Campos.StrictDelimiter := True;

    NumLinha := 0;
    Qtd := 0;
    Total := 0;
    Ignoradas := 0;

    FDConnection1.Connected := True;
    qryInsert.Params.ArraySize := LOTE;

    memLog.Lines.Add('Início: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
    FDConnection1.StartTransaction;
    try
      // Pula o cabeçalho: PedidoId;CodigoRastreio;CEP;UF;PesoKg
      if not Leitor.EndOfStream then
      begin
        Leitor.ReadLine;
        Inc(NumLinha);
      end;

      while not Leitor.EndOfStream do
      begin
        Linha := Leitor.ReadLine;
        Inc(NumLinha);

        if Trim(Linha) = '' then
          Continue;

        Campos.DelimitedText := Linha;
        if Campos.Count <> 5 then
        begin
          Inc(Ignoradas);
          memLog.Lines.Add(Format('Linha %d ignorada: %d colunas.', [NumLinha, Campos.Count]));
          Continue;
        end;

        // Ordem dos params: PEDIDO_ID, CODIGO_RASTREIO, CEP, UF, PESO_KG
        qryInsert.Params[0].AsIntegers[Qtd] := StrToInt(Trim(Campos[0]));
        qryInsert.Params[1].AsStrings[Qtd]  := Trim(Campos[1]);
        qryInsert.Params[2].AsStrings[Qtd]  := StringReplace(Trim(Campos[2]), '-', '', [rfReplaceAll]);
        qryInsert.Params[3].AsStrings[Qtd]  := UpperCase(Trim(Campos[3]));
        qryInsert.Params[4].AsBCDs[Qtd]     := StrToCurr(StringReplace(Trim(Campos[4]), ',', '.', []),
                                                         TFormatSettings.Invariant);
        Inc(Qtd);

        if Qtd = LOTE then
        begin
          qryInsert.Execute(Qtd, 0);
          Inc(Total, Qtd);
          Qtd := 0;

          ProgressBar1.Position := Round(Leitor.BaseStream.Position * 100 / Leitor.BaseStream.Size);
          ProgressBar1.Update;
          memLog.Lines.Add(Format('%d registros enviados...', [Total]));
          memLog.Update;
        end;
      end;

      if Qtd > 0 then
      begin
        qryInsert.Execute(Qtd, 0);
        Inc(Total, Qtd);
      end;

      FDConnection1.Commit;
      ProgressBar1.Position := 100;
      memLog.Lines.Add(Format('Concluído. Gravados: %d | Ignorados: %d', [Total, Ignoradas]));
      memLog.Lines.Add('Fim: ' + FormatDateTime('dd/mm/yyyy hh:nn:ss', Now));
    except
      on E: Exception do
      begin
        FDConnection1.Rollback;
        memLog.Lines.Add(Format('ERRO (próximo à linha %d): %s', [NumLinha, E.Message]));
        memLog.Lines.Add('Rollback executado. Nenhum registro foi gravado.');
      end;
    end;
  finally
    Leitor.Free;
    Campos.Free;
    btnImportar.Enabled := True;
    btnArquivo.Enabled := True;
  end;
end;

end.