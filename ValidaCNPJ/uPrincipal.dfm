object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Validar CNPJ'
  ClientHeight = 150
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblCNPJ: TLabel
    Left = 16
    Top = 16
    Caption = 'CNPJ (n'#250'meros ou alfanum'#233'rico, com ou sem m'#225'scara):'
  end
  object edtCNPJ: TEdit
    Left = 16
    Top = 37
    Width = 260
    Height = 23
    TabOrder = 0
    Text = '12.ABC.345/01DE-35'
  end
  object btnValidar: TButton
    Left = 290
    Top = 36
    Width = 110
    Height = 25
    Caption = 'Validar'
    OnClick = btnValidarClick
    Default = True
    TabOrder = 1
  end
  object lblResultado: TLabel
    Left = 16
    Top = 84
    Caption = ''
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
end
