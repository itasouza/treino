# Treino para o teste da PGL (Delphi 10 Seattle + SQL Server)

**Entrevista:** 10/12, 15h · Av. Dr. Chucri Zaidan, 296, 8º andar, Torre Z · procurar por Marcos.

Este kit tem um exercício para cada tema provável do teste, dentro do domínio da PGL (logística: pedidos, entregas, frete e rastreio).

## Como treinar

1. Rode os scripts `sql/01` a `sql/04`, em ordem, no SQL Server (SSMS).
2. Faça os exercícios de SQL **sem olhar a solução** do `03_exercicios.sql`. Cronometre.
3. No Delphi, **reescreva cada unit do zero** e só depois compare com a do kit. Ler não treina; digitar treina.
4. Rode o `TreinoPGL.dpr`. O `ReportMemoryLeaksOnShutdown` mostra no fim se você esqueceu algum `Free`.

## Você vai treinar no RAD Studio 12, mas o teste é no 10 Seattle

O código do kit compila nos dois. Para não se trair no dia, **não use** estes recursos, que não existem no Seattle:

| Não use | Existe a partir de | Use no lugar |
|---|---|---|
| Variável inline (`var X := 10;` dentro do bloco) | 10.3 Rio | Declarar tudo na seção `var` |
| Inferência de tipo (`var Lista := TList<...>.Create`) | 10.3 Rio | Tipo explícito |
| String multilinha com `'''` | 12 Athens | Concatenar com `+` |
| `TJSONValue.GetValue<T>` com caminho | Use com cuidado | `GetValue('nome')` + `.Value` (como no `uViaCep`) |

**Conexão no RAD Studio 12:** o driver MSSQL do FireDAC usa o ODBC Driver da Microsoft. Se der erro de certificado ao conectar no SQL Server local, acrescente o parâmetro `Encrypt=No` (ou `TrustServerCertificate=Yes`) na conexão.

## Os exercícios

| # | Tema | Arquivo | Meta de tempo | O que avaliam |
|---|---|---|---|---|
| 1 | SQL: JOIN, LEFT JOIN, GROUP BY, subconsulta, último evento | `sql/03_exercicios.sql` | 30 min para os 7 | Se você monta a query que alimenta a tela |
| 2 | Procedure com transação | `sql/04_procedure.sql` | 15 min | Integridade: tudo ou nada, `TRY/CATCH`, `THROW` |
| 3 | Orientação a objetos | `delphi/uModelos.pas` | 20 min | Herança (`TEntrega` de `TSolicitacao`), interface, polimorfismo, validação nas propriedades |
| 4 | Conexão FireDAC | `delphi/uConexao.pas` | 5 min | Parâmetros, autenticação, não vazar objeto se falhar |
| 5 | CRUD com FireDAC | `delphi/uEntregaDAO.pas` | 25 min | `TFDQuery` com parâmetros, `StartTransaction`/`Commit`/`Rollback`, `TFDStoredProc` |
| 6 | Cliente REST | `delphi/uViaCep.pas` | 15 min | `TRESTClient`, timeout, status HTTP, parse de JSON |
| 7 | Importação em massa | `delphi/uImportacaoCSV.pas` | 20 min | Array DML (lotes), transação, tratamento de linha inválida |

## Perguntas rápidas que costumam cair

**Free x FreeAndNil?**
`Free` libera o objeto, mas a variável continua apontando para o endereço antigo. `FreeAndNil` libera e zera a variável. Use `FreeAndNil` quando a variável continua viva depois, por exemplo um campo da classe testado com `Assigned`.

**Por que `try..finally`?**
Garante o `Free` mesmo se der exceção no meio. Crie o objeto **antes** do `try`. Se o `Create` falhar, não há o que liberar.

**Interface libera sozinha?**
Sim. Objeto que herda de `TInterfacedObject`, usado por uma variável de interface, é liberado pela contagem de referência. Não chame `Free` nele.

**`CachedUpdates`?**
O dataset guarda as alterações em memória e só grava no banco com `ApplyUpdates`. É útil para editar uma grade inteira e gravar de uma vez, dentro de transação.

**DataSnap em uma frase?**
É o framework do Delphi para expor métodos de um servidor como serviço (REST/HTTP). Você cria uma classe *server method*, e os métodos públicos dela viram endpoints chamados pelo cliente.

**Por que parâmetros e não concatenar SQL?**
Evitam SQL injection, tratam aspas e datas sozinhos e deixam o banco reaproveitar o plano de execução.

**Como deixar a tela responsiva numa operação longa?**
Rode a operação em thread (`TTask.Run` ou `TThread.CreateAnonymousThread`) e atualize a tela com `TThread.Synchronize` ou `TThread.Queue`.

## No dia

- Chegue de 15 a 20 minutos antes: o prédio tem recepção com cadastro.
- **Antes de codar, faça perguntas de negócio:** "O peso pode vir vazio?", "Quantos registros essa tabela tem?", "O código de rastreio é único?". Isso mostra maturidade.
- Leve dois ou três sistemas seus prontos para desenhar no papel. Bons candidatos: o ERP da Dialp, a integração Mercado Livre → pedido no Delphi e o Delphi + Protheus da Zaraplast.
- **ACBr:** se perguntarem sobre nota fiscal, cite a emissão de NF-e que você implementou na Protenorte. Se foi com ACBr, diga.

## Versão com tela (pasta `delphi-vcl`)

Usa as mesmas units da pasta `delphi` (modelo, DAO, REST e importação). Só muda quem chama.

| Arquivo | O que é |
|---|---|
| `TreinoPGLVCL.dpr` | Projeto. Cria o DataModule antes da tela principal. |
| `dmConexao` | DataModule com a conexão FireDAC e a consulta da grade. Lê o banco do `config.ini`. |
| `frmPrincipal` | Filtros (cliente, situação, só atrasadas), grade de entregas e os botões Incluir, Alterar peso, Excluir, Avançar status e Importar CSV. |
| `frmEntrega` | Cadastro: busca o endereço pelo CEP, calcula frete padrão ou expresso e grava em transação. |
| `config.ini` | Servidor, banco e login. Copie para a pasta do executável (`Win32\Debug`). |

**Para rodar:**
1. Rode os scripts SQL no SSMS.
2. Abra o `TreinoPGLVCL.dpr` em **File → Open Project**. O Delphi cria o `.dproj` e o `.res`.
3. Compile uma vez (Ctrl+F9) e copie o `config.ini` para `delphi-vcl\Win32\Debug`. Ajuste o `Servidor`.
4. F9. Para testar a importação, use o `delphi\entregas.csv`.

**Treino sugerido:** apague o `frmEntrega` e refaça a tela do zero no designer, só olhando o comportamento: CEP → endereço, cálculo de frete, salvar. É o formato mais comum de teste prático.

## Parte 2 do kit: outros tipos de teste (pasta `extras`)

Cada pasta tem um **enunciado** separado da **solução**. Leia só o enunciado, faça, e depois compare.

| Pasta | Tipo de teste | Enunciado | Solução | Meta |
|---|---|---|---|---|
| `01-logica` | Lógica: CPF, CNPJ (inclusive o alfanumérico), código de rastreio, palíndromo, ordenação, contagem | `ENUNCIADOS.md` | `uLogica.pas` + `TesteLogica.dpr` | 10–15 min cada |
| `02-ache-os-erros` | Code review: unit que compila mas tem 8 problemas | o próprio `uCodigoComErros.pas` | `GABARITO.md` | 15 min |
| `03-layout-fixo` | Importar TXT de layout fixo (estilo EDI), com validação | `ENUNCIADO.md` | `uLayoutFixo.pas` + `TesteLayout.dpr` | 30 min |
| `04-thread` | Thread com barra de progresso e cancelamento | `ENUNCIADO.md` | `frmThreadCEP.pas` + `TesteThread.dpr` | 30 min |
| `05-status-filtros-testes` | Regra de status, filtros na tela e testes unitários (DUnitX) | `ENUNCIADO.md` | `delphi\uStatusEntrega.pas`, `delphi-vcl` e `TestesRegras.dpr` | 45 min |

**Para rodar os testes:**
- `TesteLogica.dpr` mostra "ok" ou "FALHOU" para cada caso. Troque a `uLogica.pas` pela sua versão e veja se passa.
- `TesteLayout.dpr` lê o `ocorrencias.txt` da pasta atual: copie o arquivo para a pasta do `.exe` (`Win32\Debug`) ou mude o Output directory para `.\`. O arquivo tem uma linha com erro de propósito.
- `TesteThread.dpr` precisa de internet (consulta o ViaCEP). A lista já tem um CEP inválido (`00000-000`) para você ver o tratamento de erro.

## Prioridade se o tempo for curto

1. **`delphi-vcl`** refeito do zero: é o que mais se parece com um teste prático.
2. **SQL** (`sql/03_exercicios.sql`).
3. Explicar em voz alta dois projetos seus.
4. O resto da pasta `extras` só se sobrar tempo: o conceito você já conhece e consegue explicar.
