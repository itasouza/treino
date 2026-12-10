object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Contar entregas por UF'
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
  object lblUFs: TLabel
    Left = 16
    Top = 16
    Caption = 'UFs (uma por linha):'
  end
  object memUFs: TMemo
    Left = 16
    Top = 37
    Width = 150
    Height = 270
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ScrollBars = ssVertical
    Lines.Strings = (
      'SP'
      'RJ'
      'SP'
      'MG'
      'SP'
      'BA'
      'rj'
      'SP')
    TabOrder = 0
  end
  object btnContar: TButton
    Left = 180
    Top = 37
    Width = 90
    Height = 25
    Caption = 'Contar >>'
    OnClick = btnContarClick
    TabOrder = 1
  end
  object lblTotais: TLabel
    Left = 284
    Top = 16
    Caption = 'Total por UF:'
  end
  object memTotais: TMemo
    Left = 284
    Top = 37
    Width = 120
    Height = 270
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
end
