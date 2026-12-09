unit uTestesRegras;
{ Testes unitários (DUnitX) das regras de negócio: frete e status.
  Testam só a lógica: não precisam de banco, tela nem internet. }

interface

uses
  DUnitX.TestFramework;

type
  [TestFixture]
  TTestesFrete = class
  public
    [Test]
    procedure FretePadraoSP_5kg;
    [Test]
    procedure FreteExpressoCustaMaisQuePadrao;
    [Test]
    procedure PrazoExpressoNuncaMenorQueUmDia;
    [Test]
    procedure PesoZeroGeraErro;
  end;

  [TestFixture]
  TTestesStatus = class
  public
    [Test]
    procedure FluxoNormalPermitido;
    [Test]
    procedure NaoPodePularEtapa;
    [Test]
    procedure EntregueEhFinal;
    [Test]
    procedure OcorrenciaVoltaParaSaida;
    [Test]
    procedure TextoDesconhecidoGeraErro;
  end;

implementation

uses
  System.SysUtils, uModelos, uStatusEntrega;

{ TTestesFrete }

procedure TTestesFrete.FretePadraoSP_5kg;
var
  Calc: IFreteCalculadora;
begin
  Calc := TFretePadrao.Create;
  // SP: 12,00 + 5 kg x 1,50 = 19,50
  Assert.AreEqual(19.50, Double(Calc.Calcular(5, 'SP')), 0.001);
end;

procedure TTestesFrete.FreteExpressoCustaMaisQuePadrao;
var
  Padrao, Expresso: IFreteCalculadora;
begin
  Padrao := TFretePadrao.Create;
  Expresso := TFreteExpresso.Create;
  Assert.IsTrue(Expresso.Calcular(10, 'RJ') > Padrao.Calcular(10, 'RJ'));
end;

procedure TTestesFrete.PrazoExpressoNuncaMenorQueUmDia;
var
  Expresso: IFreteCalculadora;
begin
  Expresso := TFreteExpresso.Create;
  Assert.AreEqual(1, Expresso.PrazoDias('SP'));
end;

procedure TTestesFrete.PesoZeroGeraErro;
begin
  Assert.WillRaise(
    procedure
    begin
      TEntrega.Create(0, 'PG123456785BR', '01310-100', 'SP', 0).Free;
    end,
    EEntregaInvalida);
end;

{ TTestesStatus }

procedure TTestesStatus.FluxoNormalPermitido;
begin
  Assert.IsTrue(PodeMudar(sitPostado, sitEmTransito));
  Assert.IsTrue(PodeMudar(sitEmTransito, sitSaiuParaEntrega));
  Assert.IsTrue(PodeMudar(sitSaiuParaEntrega, sitEntregue));
end;

procedure TTestesStatus.NaoPodePularEtapa;
begin
  Assert.IsFalse(PodeMudar(sitPostado, sitEntregue));
  Assert.IsFalse(PodeMudar(sitPostado, sitSaiuParaEntrega));
end;

procedure TTestesStatus.EntregueEhFinal;
var
  Proxima: TSituacao;
begin
  Assert.IsFalse(PodeMudar(sitEntregue, sitEmTransito));
  Assert.IsFalse(ProximaSituacao(sitEntregue, Proxima));
end;

procedure TTestesStatus.OcorrenciaVoltaParaSaida;
var
  Proxima: TSituacao;
begin
  Assert.IsTrue(PodeMudar(sitSaiuParaEntrega, sitOcorrencia));
  Assert.IsTrue(ProximaSituacao(sitOcorrencia, Proxima));
  Assert.IsTrue(Proxima = sitSaiuParaEntrega);
end;

procedure TTestesStatus.TextoDesconhecidoGeraErro;
begin
  Assert.WillRaise(
    procedure
    begin
      TextoParaSituacao('EXTRAVIADO');
    end,
    ESituacaoInvalida);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestesFrete);
  TDUnitX.RegisterTestFixture(TTestesStatus);

end.
