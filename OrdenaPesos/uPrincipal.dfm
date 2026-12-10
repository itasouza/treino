object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Ordenar pesos sem Sort'
  ClientHeight = 330
  ClientWidth = 420
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblPesos: TLabel
    Left = 16
    Top = 16
    Caption = 'Pesos (um por linha):'
  end
  object memPesos: TMemo
    Left = 16
    Top = 37
    Width = 150
    Height = 240
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    Lines.Strings = (
      '7,5'
      '1,25'
      '12'
      '0,48'
      '3,75'
      '5,32'
      '0,3')
    TabOrder = 0
  end
  object btnOrdenar: TButton
    Left = 180
    Top = 37
    Width = 90
    Height = 25
    Caption = 'Ordenar >>'
    OnClick = btnOrdenarClick
    TabOrder = 1
  end
  object lblOrdenados: TLabel
    Left = 284
    Top = 16
    Caption = 'Ordenados:'
  end
  object memOrdenados: TMemo
    Left = 284
    Top = 37
    Width = 120
    Height = 240
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    ReadOnly = True
    TabOrder = 2
  end
  object lblResultado: TLabel
    Left = 16
    Top = 292
    Caption = ''
  end
end
