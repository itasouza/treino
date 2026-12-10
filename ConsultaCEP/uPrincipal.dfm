object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Consulta CEP (ViaCEP)'
  ClientHeight = 250
  ClientWidth = 440
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object lblCEP: TLabel
    Left = 16
    Top = 16
    Caption = 'CEP (s'#243' n'#250'meros):'
  end
  object edtCEP: TEdit
    Left = 16
    Top = 37
    Width = 120
    Height = 23
    MaxLength = 8
    TabOrder = 0
    Text = '04583110'
    OnKeyPress = edtCEPKeyPress
  end
  object btnConsultar: TButton
    Left = 148
    Top = 36
    Width = 100
    Height = 25
    Caption = 'Consultar'
    OnClick = btnConsultarClick
    Default = True
    TabOrder = 1
  end
  object lblLogradouro: TLabel
    Left = 16
    Top = 76
    Caption = 'Logradouro:'
  end
  object edtLogradouro: TEdit
    Left = 16
    Top = 97
    Width = 408
    Height = 23
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 2
  end
  object lblBairro: TLabel
    Left = 16
    Top = 130
    Caption = 'Bairro:'
  end
  object edtBairro: TEdit
    Left = 16
    Top = 151
    Width = 408
    Height = 23
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 3
  end
  object lblCidade: TLabel
    Left = 16
    Top = 184
    Caption = 'Cidade:'
  end
  object edtCidade: TEdit
    Left = 16
    Top = 205
    Width = 340
    Height = 23
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 4
  end
  object lblUF: TLabel
    Left = 368
    Top = 184
    Caption = 'UF:'
  end
  object edtUF: TEdit
    Left = 368
    Top = 205
    Width = 56
    Height = 23
    Color = clBtnFace
    ReadOnly = True
    TabOrder = 5
  end
  object RESTClient1: TRESTClient
    BaseURL = 'https://viacep.com.br/ws'
    Params = <>
    Left = 296
    Top = 16
  end
  object RESTRequest1: TRESTRequest
    Client = RESTClient1
    Params = <>
    Response = RESTResponse1
    Left = 352
    Top = 16
  end
  object RESTResponse1: TRESTResponse
    Left = 400
    Top = 16
  end
end
