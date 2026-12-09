# Parte 3 — Importar arquivo TXT de layout fixo

Transportadoras e clientes ainda trocam muito arquivo de **layout fixo**: cada campo ocupa sempre as mesmas posições da linha (como o EDI de frete e o CNAB dos bancos).

## Layout do arquivo `ocorrencias.txt`

| Tipo de linha | Posições | Campo | Formato |
|---|---|---|---|
| **000 – cabeçalho** | 1–3 | Tipo | `000` |
| | 4–17 | CNPJ da transportadora | 14 dígitos |
| | 18–25 | Data do arquivo | `AAAAMMDD` |
| **100 – ocorrência** | 1–3 | Tipo | `100` |
| | 4–16 | Código de rastreio | 13 caracteres |
| | 17–18 | Código da ocorrência | `01` entregue · `02` em trânsito · `03` ausente · `04` endereço não localizado |
| | 19–26 | Data | `AAAAMMDD` |
| | 27–30 | Hora | `HHMM` |
| | 31–60 | Observação | 30 caracteres, completado com espaços |
| **999 – rodapé** | 1–3 | Tipo | `999` |
| | 4–9 | Quantidade de linhas 100 | 6 dígitos, com zeros à esquerda |

## O que fazer

1. Ler o arquivo linha a linha e montar uma lista de ocorrências (use um `record` ou uma classe).
2. Validar:
   - o arquivo começa com 000 e termina com 999;
   - a quantidade do rodapé bate com o número de linhas 100;
   - o código de rastreio é válido (use o `RastreioValido` da Parte 1);
   - a data e a hora são válidas.
3. Linhas com erro **não** param a importação: guarde o número da linha e o motivo, e mostre um resumo no final.
4. Extra: gravar as ocorrências válidas na tabela `EventoRastreio`.

**Dica:** `Copy(Linha, Posicao, Tamanho)` — atenção, a posição em Delphi começa em 1.

Solução em `uLayoutFixo.pas`. O arquivo de exemplo tem **uma linha com erro proposital**. Ache qual é.
