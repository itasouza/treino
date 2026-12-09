object FormPrincipal: TFormPrincipal
  Left = 0
  Top = 0
  Caption = 'Treino PGL - Entregas'
  ClientHeight = 520
  ClientWidth = 900
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 900
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object btnIncluir: TButton
      Left = 8
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Incluir'
      TabOrder = 0
      OnClick = btnIncluirClick
    end
    object btnAlterarPeso: TButton
      Left = 114
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Alterar peso'
      TabOrder = 1
      OnClick = btnAlterarPesoClick
    end
    object btnExcluir: TButton
      Left = 220
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Excluir'
      TabOrder = 2
      OnClick = btnExcluirClick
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
  end
  object pnlFiltro: TPanel
    Left = 0
    Top = 41
    Width = 900
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object lblCliente: TLabel
      Left = 8
      Top = 12
      Width = 37
      Height = 15
      Caption = 'Cliente'
    end
    object lblSituacao: TLabel
      Left = 232
      Top = 12
      Width = 46
      Height = 15
      Caption = 'Situa'#231#227'o'
    end
    object edtCliente: TEdit
      Left = 56
      Top = 9
      Width = 160
      Height = 23
      TabOrder = 0
    end
    object cbSituacao: TComboBox
      Left = 288
      Top = 9
      Width = 160
      Height = 23
      Style = csDropDownList
      TabOrder = 1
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
  object grdEntregas: TDBGrid
    Left = 0
    Top = 82
    Width = 900
    Height = 438
    Align = alClient
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit]
    ReadOnly = True
    TabOrder = 2
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
  end
  object dlgAbrir: TOpenDialog
    Filter = 'Arquivo CSV (*.csv)|*.csv'
    Left = 800
    Top = 8
  end
end
