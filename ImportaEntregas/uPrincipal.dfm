object frmPrincipal: TfrmPrincipal
  Left = 0
  Top = 0
  Caption = 'Importa'#231#227'o de Entregas'
  ClientHeight = 441
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  DesignSize = (
    624
    441)
  TextHeight = 15
  object lblArquivo: TLabel
    Left = 16
    Top = 16
    Width = 69
    Height = 15
    Caption = 'Arquivo CSV:'
  end
  object edtArquivo: TEdit
    Left = 16
    Top = 37
    Width = 465
    Height = 23
    Anchors = [akLeft, akTop, akRight]
    TabOrder = 0
  end
  object btnArquivo: TButton
    Left = 487
    Top = 36
    Width = 33
    Height = 25
    Anchors = [akTop, akRight]
    Caption = '...'
    TabOrder = 1
    OnClick = btnArquivoClick
  end
  object btnImportar: TButton
    Left = 526
    Top = 36
    Width = 82
    Height = 25
    Anchors = [akTop, akRight]
    Caption = 'Importar'
    TabOrder = 2
    OnClick = btnImportarClick
  end
  object ProgressBar1: TProgressBar
    Left = 16
    Top = 72
    Width = 592
    Height = 20
    Anchors = [akLeft, akTop, akRight]
    TabOrder = 3
  end
  object memLog: TMemo
    Left = 16
    Top = 104
    Width = 592
    Height = 321
    Anchors = [akLeft, akTop, akRight, akBottom]
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 4
  end
  object FDConnection1: TFDConnection
    Params.Strings = (
      'Database=TreinoPGL'
      'Server=VMI2547099\SQLEXPRESS'
      'OSAuthent=Yes'
      'User_Name=sa'
      'Password=Root#0123'
      'DriverID=MSSQL')
    Connected = True
    LoginPrompt = False
    Left = 64
    Top = 184
  end
  object qryInsert: TFDQuery
    Connection = FDConnection1
    SQL.Strings = (
      'INSERT INTO ENTREGA1'
      '  (PEDIDO_ID, CODIGO_RASTREIO, CEP, UF, PESO_KG)'
      'VALUES'
      '  (:PEDIDO_ID, :CODIGO_RASTREIO, :CEP, :UF, :PESO_KG)')
    Left = 64
    Top = 248
    ParamData = <
      item
        Name = 'PEDIDO_ID'
        DataType = ftInteger
        ParamType = ptInput
      end
      item
        Name = 'CODIGO_RASTREIO'
        DataType = ftString
        ParamType = ptInput
        Size = 30
      end
      item
        Name = 'CEP'
        DataType = ftString
        ParamType = ptInput
        Size = 8
      end
      item
        Name = 'UF'
        DataType = ftString
        ParamType = ptInput
        Size = 2
      end
      item
        Name = 'PESO_KG'
        DataType = ftBCD
        Precision = 10
        NumericScale = 3
        ParamType = ptInput
      end>
  end
  object FDPhysMSSQLDriverLink1: TFDPhysMSSQLDriverLink
    Left = 200
    Top = 184
  end
  object FDGUIxWaitCursor1: TFDGUIxWaitCursor
    Provider = 'Forms'
    Left = 200
    Top = 248
  end
  object OpenDialog1: TOpenDialog
    Filter = 'Arquivos CSV (*.csv)|*.csv|Todos os arquivos (*.*)|*.*'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 336
    Top = 184
  end
end
