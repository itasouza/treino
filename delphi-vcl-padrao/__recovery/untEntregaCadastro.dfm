object frmEntregaCadastro: TfrmEntregaCadastro
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Cadastro de Entrega'
  ClientHeight = 330
  ClientWidth = 470
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  KeyPreview = True
  Position = poOwnerFormCenter
  OnClose = FormClose
  OnKeyDown = FormKeyDown
  OnKeyPress = FormKeyPress
  OnShow = FormShow
  TextHeight = 13
  object pnlPrincipal: TPanel
    Left = 0
    Top = 0
    Width = 470
    Height = 281
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 0
    object lblPedido: TLabel
      Left = 16
      Top = 12
      Width = 32
      Height = 13
      Caption = 'Pedido'
      FocusControl = dbcbPedido
    end
    object lblCodigo: TLabel
      Left = 312
      Top = 12
      Width = 40
      Height = 13
      Caption = 'Rastreio'
    end
    object lblCEP: TLabel
      Left = 16
      Top = 60
      Width = 19
      Height = 13
      Caption = 'CEP'
      FocusControl = dbeCEP
    end
    object lblEndereco: TLabel
      Left = 16
      Top = 104
      Width = 437
      Height = 13
      AutoSize = False
      Caption = '(endere'#231'o)'
    end
    object lblUF: TLabel
      Left = 16
      Top = 126
      Width = 13
      Height = 13
      Caption = 'UF'
      FocusControl = dbeUF
    end
    object lblPeso: TLabel
      Left = 80
      Top = 126
      Width = 45
      Height = 13
      Caption = 'Peso (kg)'
      FocusControl = dbePeso
    end
    object lblFrete: TLabel
      Left = 16
      Top = 228
      Width = 26
      Height = 13
      Caption = 'Frete'
    end
    object lblPrazo: TLabel
      Left = 136
      Top = 248
      Width = 38
      Height = 13
      Caption = 'Prazo: -'
    end
    object dbcbPedido: TDBLookupComboBox
      Left = 16
      Top = 28
      Width = 281
      Height = 21
      DataField = 'PedidoId'
      DataSource = dstGenerico
      KeyField = 'PedidoId'
      ListField = 'Descricao'
      ListSource = dstPedidoAberto
      TabOrder = 0
    end
    object dbeCodigo: TDBEdit
      Left = 312
      Top = 28
      Width = 140
      Height = 21
      TabStop = False
      Color = clBtnFace
      DataField = 'CodigoRastreio'
      DataSource = dstGenerico
      ReadOnly = True
      TabOrder = 1
    end
    object dbeCEP: TDBEdit
      Left = 16
      Top = 76
      Width = 100
      Height = 21
      DataField = 'CEPDestino'
      DataSource = dstGenerico
      TabOrder = 2
      OnKeyPress = dbeCEPKeyPress
    end
    object btnBuscarCEP: TButton
      Left = 124
      Top = 74
      Width = 100
      Height = 25
      Caption = 'Buscar CEP'
      TabOrder = 3
      OnClick = btnBuscarCEPClick
    end
    object dbeUF: TDBEdit
      Left = 16
      Top = 142
      Width = 49
      Height = 21
      CharCase = ecUpperCase
      DataField = 'UFDestino'
      DataSource = dstGenerico
      TabOrder = 4
    end
    object dbePeso: TDBEdit
      Left = 80
      Top = 142
      Width = 100
      Height = 21
      DataField = 'PesoKg'
      DataSource = dstGenerico
      TabOrder = 5
    end
    object rgFrete: TRadioGroup
      Left = 16
      Top = 172
      Width = 209
      Height = 49
      Caption = 'Tipo de frete'
      Columns = 2
      ItemIndex = 0
      Items.Strings = (
        'Padr'#227'o'
        'Expresso')
      TabOrder = 6
    end
    object btnCalcular: TButton
      Left = 240
      Top = 190
      Width = 100
      Height = 25
      Caption = 'Calcular frete'
      TabOrder = 7
      OnClick = btnCalcularClick
    end
    object dbeFrete: TDBEdit
      Left = 16
      Top = 244
      Width = 100
      Height = 21
      TabStop = False
      Color = clBtnFace
      DataField = 'ValorFrete'
      DataSource = dstGenerico
      ReadOnly = True
      TabOrder = 8
    end
  end
  object pnlPrincipalBottom: TPanel
    Left = 0
    Top = 281
    Width = 470
    Height = 49
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object btnCancelar: TButton
      Left = 16
      Top = 10
      Width = 100
      Height = 28
      Caption = 'Cancelar'
      TabOrder = 0
      OnClick = btnCancelarClick
    end
    object btnGravar: TButton
      Left = 122
      Top = 10
      Width = 100
      Height = 28
      Caption = 'Gravar'
      TabOrder = 1
      OnClick = btnGravarClick
    end
    object btnApagar: TButton
      Left = 228
      Top = 10
      Width = 100
      Height = 28
      Caption = 'Apagar'
      TabOrder = 2
      OnClick = btnApagarClick
    end
  end
  object dstGenerico: TDataSource
    DataSet = dtmTreino.cdsEntregaCadastro
    Left = 392
    Top = 64
  end
  object dstPedidoAberto: TDataSource
    DataSet = dtmTreino.cdsPedidoAberto
    Left = 392
    Top = 120
  end
  object RESTClient: TRESTClient
    BaseURL = 'https://viacep.com.br/ws'
    Params = <>
    SynchronizedEvents = False
    Left = 288
    Top = 104
  end
  object RESTRequest: TRESTRequest
    Client = RESTClient
    Params = <>
    Response = RESTResponse
    SynchronizedEvents = False
    Left = 360
    Top = 272
  end
  object RESTResponse: TRESTResponse
    Left = 400
    Top = 208
  end
end
