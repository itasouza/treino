object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Calcular frete'
  ClientHeight = 220
  ClientWidth = 400
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblPeso: TLabel
    Left = 16
    Top = 16
    Caption = 'Peso (kg):'
  end
  object edtPeso: TEdit
    Left = 16
    Top = 37
    Width = 100
    Height = 23
    TabOrder = 0
    Text = '7,5'
  end
  object lblUF: TLabel
    Left = 132
    Top = 16
    Caption = 'UF:'
  end
  object edtUF: TEdit
    Left = 132
    Top = 37
    Width = 50
    Height = 23
    CharCase = ecUpperCase
    MaxLength = 2
    TabOrder = 1
    Text = 'SP'
  end
  object rgTipo: TRadioGroup
    Left = 200
    Top = 16
    Width = 180
    Height = 70
    Caption = ' Tipo '
    ItemIndex = 0
    Items.Strings = (
      'Padr'#227'o'
      'Expresso')
    TabOrder = 2
  end
  object btnCalcular: TButton
    Left = 16
    Top = 72
    Width = 100
    Height = 25
    Caption = 'Calcular'
    OnClick = btnCalcularClick
    Default = True
    TabOrder = 3
  end
  object lblValor: TLabel
    Left = 16
    Top = 112
    Caption = ''
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object lblPrazo: TLabel
    Left = 16
    Top = 148
    Caption = ''
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
end
