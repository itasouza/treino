object frmEntregaListagem: TfrmEntregaListagem
  Left = 0
  Top = 0
  Caption = 'Treino PGL - Entregas'
  ClientHeight = 520
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poScreenCenter
  OnShow = FormShow
  TextHeight = 13
  object pnlFiltro: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblCliente: TLabel
      Left = 8
      Top = 13
      Width = 37
      Height = 13
      Caption = 'Cliente'
    end
    object lblSituacao: TLabel
      Left = 232
      Top = 13
      Width = 46
      Height = 13
      Caption = 'Situa'#231#227'o'
    end
    object edtCliente: TEdit
      Left = 56
      Top = 10
      Width = 160
      Height = 21
      TabOrder = 0
    end
    object cbSituacao: TComboBox
      Left = 288
      Top = 10
      Width = 160
      Height = 21
      Style = csDropDownList
      ItemIndex = 0
      TabOrder = 1
      Text = '(todas)'
      Items.Strings = (
        '(todas)'
        'POSTADO'
        'EM_TRANSITO'
        'SAIU_PARA_ENTREGA'
        'ENTREGUE'
        'OCORRENCIA')
    end
    object chkAtrasadas: TCheckBox
      Left = 464
      Top = 12
      Width = 110
      Height = 17
      Caption = 'S'#243' atrasadas'
      TabOrder = 2
    end
    object btnFiltrar: TButton
      Left = 584
      Top = 8
      Width = 90
      Height = 25
      Caption = 'Filtrar'
      Default = True
      TabOrder = 3
      OnClick = btnFiltrarClick
    end
    object btnLimpar: TButton
      Left = 680
      Top = 8
      Width = 90
      Height = 25
      Caption = 'Limpar'
      TabOrder = 4
      OnClick = btnLimparClick
    end
  end
  object grdListagem: TDBGrid
    Left = 0
    Top = 41
    Width = 900
    Height = 438
    Align = alClient
    DataSource = dstGenerico
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgCancelOnExit]
    ReadOnly = True
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    OnDblClick = btnModificarClick
    Columns = <
      item
        Expanded = False
        FieldName = 'CodigoRastreio'
        Width = 110
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Cliente'
        Width = 200
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'UF'
        Width = 30
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PesoKg'
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ValorFrete'
        Width = 70
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'PrazoPrevisto'
        Width = 80
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'DataEntrega'
        Width = 80
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'Situacao'
        Width = 140
        Visible = True
      end>
  end
  object pnlBotoes: TPanel
    Left = 0
    Top = 479
    Width = 900
    Height = 41
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnNovo: TButton
      Left = 8
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Novo'
      TabOrder = 0
      OnClick = btnNovoClick
    end
    object btnModificar: TButton
      Left = 114
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Alterar peso'
      TabOrder = 1
      OnClick = btnModificarClick
    end
    object btnApagar: TButton
      Left = 220
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnApagarClick
    end
    object btnAvancarStatus: TButton
      Left = 326
      Top = 8
      Width = 120
      Height = 25
      Caption = 'Avan'#231'ar status'
      TabOrder = 3
      OnClick = btnAvancarStatusClick
    end
    object btnImportar: TButton
      Left = 452
      Top = 8
      Width = 110
      Height = 25
      Caption = 'Importar CSV'
      TabOrder = 4
      OnClick = btnImportarClick
    end
    object btnFechar: TButton
      Left = 792
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Fechar'
      TabOrder = 5
      OnClick = btnFecharClick
    end
  end
  object dstGenerico: TDataSource
    DataSet = dtmTreino.cdsEntregaListagem
    Left = 800
    Top = 104
  end
  object dlgAbrir: TOpenDialog
    Filter = 'Arquivo CSV (*.csv)|*.csv'
    Left = 800
    Top = 160
  end
end
