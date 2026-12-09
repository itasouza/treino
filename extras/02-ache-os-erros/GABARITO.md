# Gabarito — Ache os erros

| # | Onde | Problema | Correção |
|---|---|---|---|
| 1 | Classe toda | Falta **destrutor**: o `FLinhas` criado no `Create` nunca é liberado (vazamento de memória). | `destructor Destroy; override;` com `FLinhas.Free; inherited;` |
| 2 | `Create` | Não chama `inherited Create`. | `inherited Create;` na primeira linha. |
| 3 | `BuscarPorCliente` | **SQL injection**: o nome do cliente é concatenado no SQL. Um nome como `x' OR '1'='1` traz tudo; um `'` sozinho quebra a consulta. | Parâmetro: `WHERE c.Nome = :Nome` e `Q.ParamByName('Nome').AsString := ANomeCliente;` |
| 4 | `BuscarPorCliente` | **Loop infinito**: falta `Q.Next` dentro do `while`. | `Q.Next;` no fim do laço. |
| 5 | `BuscarPorCliente` | **Vazamento se der erro**: se o `Open` falhar, o `Q.Free` nunca roda. | `try ... finally Q.Free; end;` logo após o `Create`. |
| 6 | `PesoMedio` | **Divisão por zero** se `AEntregas = 0`. E peso em `Integer` perde as casas decimais (0,750 kg vira 0). | Testar `if AEntregas = 0 then Exit(0);` e usar `Double` para peso. |
| 7 | `MarcarComoEntregue` | **Transação sem `Rollback`**: se o segundo `UPDATE` falhar, a transação fica aberta e a entrega fica marcada sem o pedido. | `try ... Commit; except Rollback; raise; end;` |
| 8 | `Exportar` | **Exceção engolida**: `except end;` vazio esconde o erro. O usuário acha que exportou e o arquivo não existe. | Remover o `try/except`, ou tratar e informar (`raise`, log, mensagem). |

**Extras que contam ponto se você citar:**
- `RecordCount` no FireDAC só é confiável depois de buscar todos os registros (`FetchAll`); aqui funciona porque o laço percorre tudo, mas é melhor contar no próprio laço.
- `FLinhas` nunca é limpo: chamar `BuscarPorCliente` duas vezes acumula os resultados. Um `FLinhas.Clear` no início resolve.
- `GETDATE()` grava data **e hora** numa coluna `DATE`; tudo bem aqui, mas vale comentar que `CAST(GETDATE() AS DATE)` deixa a intenção clara.

**Como apresentar no teste:** comece pelos mais graves — segurança (3), loop infinito (4) e integridade de dados (7) — e depois os de memória e boas práticas.
