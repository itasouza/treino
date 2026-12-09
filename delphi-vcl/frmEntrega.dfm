object FormEntrega: TFormEntrega
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Nova entrega'
  ClientHeight = 330
  ClientWidth = 460
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poOwnerFormCenter
  TextHeight = 15
  object lblPedido: TLabel
    Left = 16
    Top = 16
    Width = 40
    Height = 15
    Caption = 'Pedido'
  end
  object lblCEP: TLabel
    Left = 16
    Top = 66
    Width = 21
    Height = 15
    Caption = 'CEP'
  end
  object lblEndereco: TLabel
    Left = 16
    Top = 114
    Width = 420
    Height = 15
    AutoSize = False
    Caption = '(endere'#231'o)'
  end
  object lblUF: TLabel
    Left = 16
    Top = 140
    Width = 14
    Height = 15
    Caption = 'UF'
  end
  object lblPeso: TLabel
    Left = 104
    Top = 140
    Width = 51
    Height = 15
    Caption = 'Peso (kg)'
  end
  object lblFrete: TLabel
    Left = 16
    Top = 252
    Width = 420
    Height = 15
    AutoSize = False
    Caption = 'Frete: -'
  end
  object edtPedido: TEdit
    Left = 16
    Top = 34
    Width = 80
    Height = 23
    TabOrder = 0
  end
  object edtCEP: TEdit
    Left = 16
    Top = 84
    Width = 120
    Height = 23
    TabOrder = 1
  end
  object btnBuscarCEP: TButton
    Left = 144
    Top = 83
    Width = 100
    Height = 25
    Caption = 'Buscar CEP'
    TabOrder = 2
    OnClick = btnBuscarCEPClick
  end
  object edtUF: TEdit
    Left = 16
    Top = 158
    Width = 50
    Height = 23
    CharCase = ecUpperCase
    MaxLength = 2
    TabOrder = 3
  end
  object edtPeso: TEdit
    Left = 104
    Top = 158
    Width = 100
    Height = 23
    TabOrder = 4
  end
  object rgFrete: TRadioGroup
    Left = 16
    Top = 192
    Width = 200
    Height = 50
    Caption = 'Tipo de frete'
    Columns = 2
    ItemIndex = 0
    Items.Strings = (
      'Padr'#227'o'
      'Expresso')
    TabOrder = 5
  end
  object btnCalcular: TButton
    Left = 232
    Top = 210
    Width = 100
    Height = 25
    Caption = 'Calcular frete'
    TabOrder = 6
    OnClick = btnCalcularClick
  end
  object btnSalvar: TButton
    Left = 256
    Top = 288
    Width = 90
    Height = 28
    Caption = 'Salvar'
    Default = True
    TabOrder = 7
    OnClick = btnSalvarClick
  end
  object btnCancelar: TButton
    Left = 352
    Top = 288
    Width = 90
    Height = 28
    Cancel = True
    Caption = 'Cancelar'
    ModalResult = 2
    TabOrder = 8
  end
end
