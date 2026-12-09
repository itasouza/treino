# Treino Oracle no FreeSQL

Mesmo cenário do kit (cliente, pedido, entrega, rastreio), agora em **Oracle**, que é o banco da PGL.
Cada script é comentado: o próprio script é a documentação.

## Como usar no freesql.com
1. Entre com a sua conta. Assim as tabelas ficam no **seu schema** e não somem.
2. Abra o editor, cole o **01_estrutura.sql** inteiro e clique em **Run Script**.
3. Faça o mesmo com o **02_dados.sql**.
4. No **03_consultas.sql**, rode **uma consulta por vez** (selecione o trecho e execute) e leia o comentário de cada uma.
5. Rode o **04_plsql.sql** e o **05_dml_transacoes.sql** inteiros e veja a saída.
6. Salve cada script no FreeSQL (Save) com o mesmo nome: vira a sua pasta de consulta.

O 01 apaga e recria tudo. Se bagunçar os dados, rode o 01 e o 02 de novo.

**Linhas com apenas `/`:** marcam o fim de um bloco PL/SQL (procedure, trigger, BEGIN...END). Não apague.

## O que tem em cada script

| Script | Assuntos |
|---|---|
| `01_estrutura.sql` | CREATE TABLE, PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, DEFAULT, **IDENTITY** (12c+) e **SEQUENCE + TRIGGER** (jeito antigo), COMMENT, índices |
| `02_dados.sql` | INSERT, datas relativas a hoje (`TRUNC(SYSDATE) - n`), ajuste de IDENTITY, COMMIT |
| `03_consultas.sql` | WHERE/LIKE/IN/BETWEEN · texto (`\|\|`, SUBSTR, INSTR, LPAD) · datas (SYSDATE, TRUNC, ADD_MONTHS, TO_CHAR, TO_DATE) · NVL, NVL2, COALESCE, CASE, DECODE · INNER/LEFT/FULL/SELF JOIN e o `(+)` antigo · GROUP BY, HAVING, ROLLUP, LISTAGG · IN, EXISTS, NOT EXISTS, correlacionada · CTE (WITH) · ROW_NUMBER, RANK, SUM OVER, LAG · FETCH FIRST, OFFSET, ROWNUM · último evento de 3 jeitos · PIVOT · MINUS/INTERSECT · atrasadas e KPI de entrega no prazo · VIEW · plano de execução |
| `04_plsql.sql` | FUNCTION, PROCEDURE com RAISE_APPLICATION_ERROR, TRIGGER de auditoria (:OLD/:NEW), PACKAGE, cursor FOR LOOP, tratamento de erro (NO_DATA_FOUND, OTHERS, SQLERRM), BULK COLLECT + FORALL |
| `05_dml_transacoes.sql` | INSERT com IDENTITY e SEQUENCE, CURRVAL, INSERT...SELECT, RETURNING INTO, UPDATE com subconsulta, **MERGE**, SAVEPOINT/ROLLBACK TO, DELETE respeitando FK, erros de constraint (ORA-00001, ORA-02291, ORA-02290) |

## Cola rápida: SQL Server × Oracle

| | SQL Server | Oracle |
|---|---|---|
| Primeiras linhas | `TOP 10` | `FETCH FIRST 10 ROWS ONLY` |
| Agora | `GETDATE()` | `SYSDATE` |
| Nulo | `ISNULL` | `NVL` |
| Concatenar | `+` | `\|\|` |
| Subtrair conjuntos | `EXCEPT` | `MINUS` |
| Juntar textos | `STRING_AGG` | `LISTAGG` |
| Erro de negócio | `THROW` | `RAISE_APPLICATION_ERROR` |
| SELECT sem tabela | `SELECT GETDATE()` | `SELECT SYSDATE FROM dual` |
| Autocommit | Sim, por padrão | **Não**: precisa de COMMIT |
| FireDAC | `DriverID=MSSQL` | `DriverID=Ora` |
