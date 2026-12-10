object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Pal'#237'ndromo'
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
  object lblTexto: TLabel
    Left = 16
    Top = 16
    Caption = 'Texto:'
  end
  object edtTexto: TEdit
    Left = 16
    Top = 37
    Width = 260
    Height = 23
    TabOrder = 0
    Text = 'Ame a ema'
  end
  object btnVerificar: TButton
    Left = 290
    Top = 36
    Width = 110
    Height = 25
    Caption = 'Verificar'
    OnClick = btnVerificarClick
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
