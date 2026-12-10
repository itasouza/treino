object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Status da entrega'
  ClientHeight = 330
  ClientWidth = 440
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblAtual: TLabel
    Left = 16
    Top = 16
    Caption = 'Situa'#231#227'o atual:'
  end
  object cbAtual: TComboBox
    Left = 16
    Top = 37
    Width = 200
    Height = 23
    Style = csDropDownList
    ItemIndex = 0
    TabOrder = 0
    Text = 'POSTADO'
    Items.Strings = (
      'POSTADO'
      'EM_TRANSITO'
      'SAIU_PARA_ENTREGA'
      'ENTREGUE'
      'OCORRENCIA')
  end
  object btnAvancar: TButton
    Left = 228
    Top = 36
    Width = 120
    Height = 25
    Caption = 'Avan'#231'ar'
    OnClick = btnAvancarClick
    TabOrder = 1
  end
  object lblPara: TLabel
    Left = 16
    Top = 72
    Caption = 'Mudar para:'
  end
  object cbPara: TComboBox
    Left = 16
    Top = 93
    Width = 200
    Height = 23
    Style = csDropDownList
    ItemIndex = 0
    TabOrder = 2
    Text = 'POSTADO'
    Items.Strings = (
      'POSTADO'
      'EM_TRANSITO'
      'SAIU_PARA_ENTREGA'
      'ENTREGUE'
      'OCORRENCIA')
  end
  object btnPodeMudar: TButton
    Left = 228
    Top = 92
    Width = 120
    Height = 25
    Caption = 'Pode mudar?'
    OnClick = btnPodeMudarClick
    TabOrder = 3
  end
  object lblResultado: TLabel
    Left = 16
    Top = 132
    Caption = ''
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblHistorico: TLabel
    Left = 16
    Top = 168
    Caption = 'Hist'#243'rico:'
  end
  object memHistorico: TMemo
    Left = 16
    Top = 189
    Width = 408
    Height = 125
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    ReadOnly = True
    Lines.Strings = (
      'POSTADO')
    TabOrder = 4
  end
end
