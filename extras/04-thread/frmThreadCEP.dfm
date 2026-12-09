object FormThreadCEP: TFormThreadCEP
  Left = 0
  Top = 0
  Caption = 'Consulta de CEPs em thread'
  ClientHeight = 420
  ClientWidth = 720
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnClose = FormClose
  TextHeight = 15
  object pnlTopo: TPanel
    Left = 0
    Top = 0
    Width = 720
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object btnIniciar: TButton
      Left = 8
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Consultar'
      TabOrder = 0
      OnClick = btnIniciarClick
    end
    object btnCancelar: TButton
      Left = 114
      Top = 8
      Width = 100
      Height = 25
      Caption = 'Cancelar'
      Enabled = False
      TabOrder = 1
      OnClick = btnCancelarClick
    end
    object barProgresso: TProgressBar
      Left = 224
      Top = 12
      Width = 480
      Height = 17
      TabOrder = 2
    end
  end
  object memCEPs: TMemo
    Left = 0
    Top = 41
    Width = 180
    Height = 379
    Align = alLeft
    Lines.Strings = (
      '01310-100'
      '04583-110'
      '20040-002'
      '30130-010'
      '90010-000'
      '00000-000'
      '40020-000')
    ScrollBars = ssVertical
    TabOrder = 1
  end
  object memResultado: TMemo
    Left = 180
    Top = 41
    Width = 540
    Height = 379
    Align = alClient
    ReadOnly = True
    ScrollBars = ssBoth
    TabOrder = 2
  end
end
