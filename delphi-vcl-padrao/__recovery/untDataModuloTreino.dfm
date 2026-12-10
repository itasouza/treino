object dtmTreino: TdtmTreino
  OnCreate = DataModuleCreate
  Height = 400
  Width = 560
  object cnx: TFDConnection
    Params.Strings = (
      'Database=TreinoPGL'
      'User_Name=sa'
      'Password=Root#0123'
      'Server=VMI2547099\SQLEXPRESS'
      'DriverID=MSSQL')
    Connected = True
    LoginPrompt = False
    Left = 40
    Top = 16
  end
  object FDPhysMSSQLDriverLink1: TFDPhysMSSQLDriverLink
    Left = 168
    Top = 16
  end
  object FDGUIxWaitCursor1: TFDGUIxWaitCursor
    Provider = 'Forms'
    Left = 304
    Top = 16
  end
  object QryEntregaListagem: TFDQuery
    Connection = cnx
    SQL.Strings = (
      
        'SELECT e.EntregaId, e.CodigoRastreio, c.Nome AS Cliente, e.UFDes' +
        'tino AS UF,'
      '       e.PesoKg, e.ValorFrete, e.PrazoPrevisto, e.DataEntrega,'
      '       u.Situacao'
      'FROM dbo.Entrega e'
      'JOIN dbo.Pedido p  ON p.PedidoId  = e.PedidoId'
      'JOIN dbo.Cliente c ON c.ClienteId = p.ClienteId'
      'OUTER APPLY (SELECT TOP 1 ev.Situacao FROM dbo.EventoRastreio ev'
      '             WHERE ev.EntregaId = e.EntregaId'
      '             ORDER BY ev.DataEvento DESC) u'
      'WHERE (:CLIENTE = '#39#39' OR c.Nome LIKE '#39'%'#39' + :CLIENTE + '#39'%'#39')'
      '  AND (:SITUACAO = '#39#39' OR u.Situacao = :SITUACAO)'
      '  AND (:ATRASADAS = 0 OR (e.DataEntrega IS NULL'
      '       AND e.PrazoPrevisto < CAST(GETDATE() AS DATE)))'
      'ORDER BY e.EntregaId DESC')
    Left = 40
    Top = 80
    ParamData = <
      item
        Name = 'CLIENTE'
        DataType = ftString
        ParamType = ptInput
      end
      item
        Name = 'SITUACAO'
        DataType = ftString
        ParamType = ptInput
      end
      item
        Name = 'ATRASADAS'
        DataType = ftInteger
        ParamType = ptInput
      end>
  end
  object dspEntregaListagem: TDataSetProvider
    DataSet = QryEntregaListagem
    Left = 168
    Top = 80
  end
  object cdsEntregaListagem: TClientDataSet
    Aggregates = <>
    Params = <
      item
        DataType = ftString
        Name = 'CLIENTE'
        ParamType = ptInput
      end
      item
        DataType = ftString
        Name = 'SITUACAO'
        ParamType = ptInput
      end
      item
        DataType = ftInteger
        Name = 'ATRASADAS'
        ParamType = ptInput
      end>
    ProviderName = 'dspEntregaListagem'
    Left = 304
    Top = 80
    object cdsEntregaListagemEntregaId: TAutoIncField
      FieldName = 'EntregaId'
      ReadOnly = True
      Visible = False
    end
    object cdsEntregaListagemCodigoRastreio: TStringField
      DisplayLabel = 'Rastreio'
      FieldName = 'CodigoRastreio'
    end
    object cdsEntregaListagemCliente: TStringField
      FieldName = 'Cliente'
      Size = 100
    end
    object cdsEntregaListagemUF: TStringField
      FieldName = 'UF'
      FixedChar = True
      Size = 2
    end
    object cdsEntregaListagemPesoKg: TBCDField
      DisplayLabel = 'Peso (kg)'
      FieldName = 'PesoKg'
      DisplayFormat = '0.000'
      Precision = 10
      Size = 3
    end
    object cdsEntregaListagemValorFrete: TBCDField
      DisplayLabel = 'Frete'
      FieldName = 'ValorFrete'
      DisplayFormat = ',0.00'
      Precision = 10
      Size = 2
    end
    object cdsEntregaListagemPrazoPrevisto: TDateField
      DisplayLabel = 'Prazo'
      FieldName = 'PrazoPrevisto'
    end
    object cdsEntregaListagemDataEntrega: TDateField
      DisplayLabel = 'Entregue em'
      FieldName = 'DataEntrega'
    end
    object cdsEntregaListagemSituacao: TStringField
      DisplayLabel = 'Situa'#231#227'o'
      FieldName = 'Situacao'
      Size = 30
    end
  end
  object QryEntrega: TFDQuery
    Connection = cnx
    SQL.Strings = (
      'SELECT * FROM dbo.Entrega WHERE EntregaId = :ENTREGAID')
    Left = 40
    Top = 144
    ParamData = <
      item
        Name = 'ENTREGAID'
        DataType = ftInteger
        ParamType = ptInput
      end>
  end
  object dspEntrega: TDataSetProvider
    DataSet = QryEntrega
    UpdateMode = upWhereKeyOnly
    Left = 168
    Top = 144
  end
  object cdsEntregaCadastro: TClientDataSet
    Aggregates = <>
    Params = <
      item
        DataType = ftInteger
        Name = 'ENTREGAID'
        ParamType = ptInput
      end>
    ProviderName = 'dspEntrega'
    OnReconcileError = cdsEntregaCadastroReconcileError
    Left = 304
    Top = 144
    object cdsEntregaCadastroEntregaId: TAutoIncField
      FieldName = 'EntregaId'
      ReadOnly = True
    end
    object cdsEntregaCadastroPedidoId: TIntegerField
      FieldName = 'PedidoId'
    end
    object cdsEntregaCadastroCodigoRastreio: TStringField
      FieldName = 'CodigoRastreio'
    end
    object cdsEntregaCadastroCEPDestino: TStringField
      FieldName = 'CEPDestino'
      FixedChar = True
      Size = 8
    end
    object cdsEntregaCadastroUFDestino: TStringField
      FieldName = 'UFDestino'
      FixedChar = True
      Size = 2
    end
    object cdsEntregaCadastroPesoKg: TBCDField
      FieldName = 'PesoKg'
      Precision = 10
      Size = 3
    end
    object cdsEntregaCadastroValorFrete: TBCDField
      FieldName = 'ValorFrete'
      DisplayFormat = ',0.00'
      Precision = 10
      Size = 2
    end
    object cdsEntregaCadastroPrazoPrevisto: TDateField
      FieldName = 'PrazoPrevisto'
    end
    object cdsEntregaCadastroDataEntrega: TDateField
      FieldName = 'DataEntrega'
    end
  end
  object QryPedidoAberto: TFDQuery
    Connection = cnx
    SQL.Strings = (
      'SELECT p.PedidoId,'
      
        '       CAST(CONCAT('#39'Pedido '#39', p.PedidoId, '#39' - '#39', c.Nome) AS VARC' +
        'HAR(120)) AS Descricao'
      'FROM dbo.Pedido p'
      'JOIN dbo.Cliente c ON c.ClienteId = p.ClienteId'
      'WHERE p.Status = '#39'ABERTO'#39' OR p.PedidoId = :PEDIDOID'
      'ORDER BY p.PedidoId')
    Left = 40
    Top = 208
    ParamData = <
      item
        Name = 'PEDIDOID'
        DataType = ftInteger
        ParamType = ptInput
      end>
  end
  object dspPedidoAberto: TDataSetProvider
    DataSet = QryPedidoAberto
    Left = 168
    Top = 208
  end
  object cdsPedidoAberto: TClientDataSet
    Aggregates = <>
    Params = <
      item
        DataType = ftInteger
        Name = 'PEDIDOID'
        ParamType = ptInput
      end>
    ProviderName = 'dspPedidoAberto'
    Left = 304
    Top = 208
    object cdsPedidoAbertoPedidoId: TAutoIncField
      FieldName = 'PedidoId'
      ReadOnly = True
    end
    object cdsPedidoAbertoDescricao: TStringField
      FieldName = 'Descricao'
      Size = 120
    end
  end
  object spRegistrarEvento: TFDStoredProc
    Connection = cnx
    StoredProcName = 'dbo.sp_RegistrarEvento'
    Left = 40
    Top = 280
  end
  object qryImportaEntrega: TFDQuery
    Connection = cnx
    SQL.Strings = (
      
        'INSERT INTO dbo.Entrega (PedidoId, CodigoRastreio, CEPDestino, U' +
        'FDestino, PesoKg)'
      'VALUES (:PedidoId, :Codigo, :CEP, :UF, :Peso)')
    Left = 168
    Top = 280
    ParamData = <
      item
        Name = 'PEDIDOID'
        DataType = ftInteger
        ParamType = ptInput
      end
      item
        Name = 'CODIGO'
        DataType = ftString
        ParamType = ptInput
      end
      item
        Name = 'CEP'
        DataType = ftString
        ParamType = ptInput
      end
      item
        Name = 'UF'
        DataType = ftString
        ParamType = ptInput
      end
      item
        Name = 'PESO'
        DataType = ftFloat
        ParamType = ptInput
      end>
  end
end
