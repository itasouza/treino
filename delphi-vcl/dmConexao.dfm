object DM: TDM
  OnCreate = DataModuleCreate
  Height = 250
  Width = 400
  object Conexao: TFDConnection
    Params.Strings = (
      'DriverID=MSSQL')
    LoginPrompt = False
    Left = 40
    Top = 24
  end
  object DriverMSSQL: TFDPhysMSSQLDriverLink
    Left = 144
    Top = 24
  end
  object WaitCursor: TFDGUIxWaitCursor
    Provider = 'Forms'
    Left = 256
    Top = 24
  end
  object qryEntregas: TFDQuery
    Connection = Conexao
    Left = 40
    Top = 104
  end
  object dsEntregas: TDataSource
    DataSet = qryEntregas
    Left = 144
    Top = 104
  end
end
