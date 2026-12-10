object frmChat: TfrmChat
  Left = 0
  Top = 0
  Caption = 'ODelphi'
  ClientHeight = 680
  ClientWidth = 1100
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 1100
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object btnNova: TButton
      Left = 8
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Nova conversa'
      TabOrder = 0
      OnClick = btnNovaClick
    end
    object btnAbrir: TButton
      Left = 124
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Abrir conversa...'
      TabOrder = 1
      OnClick = btnAbrirClick
    end
    object btnSalvar: TButton
      Left = 240
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Salvar conversa...'
      TabOrder = 2
      OnClick = btnSalvarClick
    end
    object btnExportarMd: TButton
      Left = 356
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Exportar .md...'
      TabOrder = 3
      OnClick = btnExportarMdClick
    end
    object btnConfig: TButton
      Left = 472
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Configura'#231#245'es'
      TabOrder = 4
      OnClick = btnConfigClick
    end
  end
  object reChat: TRichEdit
    Left = 0
    Top = 41
    Width = 815
    Height = 495
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object splDireita: TSplitter
    Left = 815
    Top = 41
    Width = 5
    Height = 495
    Align = alRight
  end
  object pnlDireita: TPanel
    Left = 820
    Top = 41
    Width = 280
    Height = 495
    Align = alRight
    BevelOuter = bvNone
    TabOrder = 2
    object lblCodigos: TLabel
      Left = 0
      Top = 0
      Width = 280
      Height = 15
      Align = alTop
      Caption = ' Blocos de c'#243'digo (duplo clique copia)'
    end
    object lbCodigos: TListBox
      Left = 0
      Top = 15
      Width = 280
      Height = 405
      Align = alClient
      ItemHeight = 15
      TabOrder = 0
      OnDblClick = btnCopiarClick
    end
    object btnCopiar: TButton
      Left = 0
      Top = 420
      Width = 280
      Height = 25
      Align = alBottom
      Caption = 'Copiar c'#243'digo'
      TabOrder = 1
      OnClick = btnCopiarClick
    end
    object btnSalvarCodigo: TButton
      Left = 0
      Top = 445
      Width = 280
      Height = 25
      Align = alBottom
      Caption = 'Salvar este arquivo...'
      TabOrder = 2
      OnClick = btnSalvarCodigoClick
    end
    object btnSalvarTodos: TButton
      Left = 0
      Top = 470
      Width = 280
      Height = 25
      Align = alBottom
      Caption = 'Salvar todos em uma pasta...'
      TabOrder = 3
      OnClick = btnSalvarTodosClick
    end
  end
  object splEntrada: TSplitter
    Left = 0
    Top = 536
    Width = 1100
    Height = 5
    Cursor = crVSplit
    Align = alBottom
  end
  object pnlEntrada: TPanel
    Left = 0
    Top = 541
    Width = 1100
    Height = 120
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    object mmoPergunta: TRichEdit
      Left = 0
      Top = 0
      Width = 990
      Height = 120
      Align = alClient
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      ScrollBars = ssVertical
      TabOrder = 0
      OnKeyDown = mmoPerguntaKeyDown
      OnKeyPress = mmoPerguntaKeyPress
    end
    object btnEnviar: TButton
      Left = 990
      Top = 0
      Width = 110
      Height = 120
      Hint = 'Ctrl+Enter'
      Align = alRight
      Caption = 'Enviar'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = btnEnviarClick
    end
  end
  object sbStatus: TStatusBar
    Left = 0
    Top = 661
    Width = 1100
    Height = 19
    Panels = <
      item
        Width = 250
      end
      item
        Width = 330
      end
      item
        Width = 250
      end>
  end
  object tmrEspera: TTimer
    Enabled = False
    OnTimer = tmrEsperaTimer
    Left = 40
    Top = 80
  end
  object dlgSalvar: TSaveDialog
    Options = [ofOverwritePrompt, ofHideReadOnly, ofEnableSizing]
    Left = 120
    Top = 80
  end
  object dlgAbrir: TOpenDialog
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 200
    Top = 80
  end
end
